// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Builder Bridge BR contributors

import * as fs from 'node:fs/promises';
import * as os from 'node:os';
import * as path from 'node:path';
import * as vscode from 'vscode';
import { RadProjectInfo } from '../models/projectInfo';
import { RadToolsService } from './radToolsService';

export interface BuilderBridgeProjectState {
	workspaceFolder?: vscode.WorkspaceFolder;
	projectPath?: string;
	info?: RadProjectInfo;
}

export class ProjectService implements vscode.Disposable {
	private readonly changeEmitter = new vscode.EventEmitter<void>();
	private state: BuilderBridgeProjectState = {};

	public readonly onDidChange = this.changeEmitter.event;

	public constructor(
		private readonly radTools: RadToolsService,
		private readonly output: vscode.OutputChannel
	) {}

	public dispose(): void {
		this.changeEmitter.dispose();
	}

	public get current(): Readonly<BuilderBridgeProjectState> {
		return this.state;
	}

	public get hasProject(): boolean {
		return Boolean(this.state.projectPath);
	}

	public async initialize(): Promise<void> {
		const selection = await this.findProjectFromWorkspaceEnvironment();

		if (!selection) {
			this.state = {};
			this.changeEmitter.fire();
			return;
		}

		this.state = {
			workspaceFolder: selection.workspaceFolder,
			projectPath: selection.projectPath
		};
		this.changeEmitter.fire();

		try {
			await this.refresh();
		} catch (error) {
			this.output.appendLine(
				`[Projeto] Falha ao carregar RAD_CBPROJ do .env: ${this.errorMessage(error)}`
			);
		}
	}

	public async selectMainProject(): Promise<RadProjectInfo | undefined> {
		const workspaceFolder = await this.chooseWorkspaceFolder();

		if (!workspaceFolder) {
			return undefined;
		}

		const projects = await this.findCbprojFiles(workspaceFolder);

		if (projects.length === 0) {
			vscode.window.showErrorMessage(
				'Builder Bridge BR: nenhum projeto .cbproj foi encontrado no Workspace.'
			);
			return undefined;
		}

		let projectPath: string;

		if (projects.length === 1) {
			projectPath = projects[0].fsPath;
		} else {
			const selected = await vscode.window.showQuickPick(
				projects
					.map(uri => ({
						label: path.basename(uri.fsPath),
						description: path.relative(
							workspaceFolder.uri.fsPath,
							uri.fsPath
						),
						projectPath: uri.fsPath
					}))
					.sort((a, b) => a.label.localeCompare(
						b.label,
						'pt-BR',
						{ sensitivity: 'base' }
					)),
				{
					title: 'Builder Bridge BR — Projeto principal do Workspace',
					placeHolder: 'Selecione o projeto C++Builder'
				}
			);

			if (!selected) {
				return undefined;
			}

			projectPath = selected.projectPath;
		}

		await this.writeRadCbprojToDotEnv(workspaceFolder, projectPath);

		this.state = {
			workspaceFolder,
			projectPath
		};
		this.changeEmitter.fire();

		const info = await this.refresh();

		vscode.window.showInformationMessage(
			`Builder Bridge BR: projeto principal definido como ${path.basename(projectPath)}.`
		);

		return info;
	}

	public async refresh(): Promise<RadProjectInfo | undefined> {
		const workspaceFolder = this.state.workspaceFolder;
		const projectPath = this.state.projectPath;

		if (!workspaceFolder || !projectPath) {
			this.state = {};
			this.changeEmitter.fire();
			return undefined;
		}

		try {
			await fs.access(projectPath);
		} catch {
			this.state = {};
			this.changeEmitter.fire();
			throw new Error(
				`O projeto selecionado não existe mais: ${projectPath}`
			);
		}

		const info = await this.radTools.getProjectInfo(
			workspaceFolder,
			projectPath
		);

		this.state = {
			workspaceFolder,
			projectPath,
			info
		};
		this.changeEmitter.fire();

		return info;
	}

	public async ensureProjectSelected(): Promise<RadProjectInfo | undefined> {
		if (this.state.info) {
			return this.state.info;
		}

		if (this.state.projectPath) {
			return this.refresh();
		}

		return this.selectMainProject();
	}

	public closeCurrentProject(): void {
		const projectPath = this.state.projectPath;
		this.state = {};
		this.changeEmitter.fire();

		if (projectPath) {
			this.output.appendLine(
				`[Projeto] Fechado nesta sessão: ${projectPath}`
			);
		}
	}

	public async setDefaultRadStudio(rootDir: string): Promise<void> {
		const workspaceFolder = this.state.workspaceFolder ?? await this.chooseWorkspaceFolder();

		if (!workspaceFolder) {
			throw new Error('Não há Workspace disponível para salvar RAD_BDS.');
		}

		await this.writeDotEnvVariable(
			workspaceFolder,
			'RAD_BDS',
			rootDir,
			false
		);

		this.output.appendLine(
			`[RAD Studio] RAD_BDS padrão salvo: ${rootDir}`
		);

		if (this.state.projectPath) {
			await this.refresh();
		}
	}

	private async chooseWorkspaceFolder(): Promise<vscode.WorkspaceFolder | undefined> {
		const folders = vscode.workspace.workspaceFolders;

		if (!folders || folders.length === 0) {
			vscode.window.showErrorMessage(
				'Builder Bridge BR: abra uma pasta ou Workspace contendo o projeto.'
			);
			return undefined;
		}

		if (folders.length === 1) {
			return folders[0];
		}

		const selected = await vscode.window.showQuickPick(
			folders.map(folder => ({
				label: folder.name,
				description: folder.uri.fsPath,
				folder
			})),
			{
				title: 'Builder Bridge BR — Workspace',
				placeHolder: 'Selecione a pasta do Workspace'
			}
		);

		return selected?.folder;
	}

	private async findCbprojFiles(
		workspaceFolder: vscode.WorkspaceFolder
	): Promise<vscode.Uri[]> {
		return vscode.workspace.findFiles(
			new vscode.RelativePattern(
				workspaceFolder,
				'**/*.cbproj'
			),
			'**/{node_modules,.git,dist,out}/**'
		);
	}

	private async findProjectFromWorkspaceEnvironment(): Promise<{
		workspaceFolder: vscode.WorkspaceFolder;
		projectPath: string;
	} | undefined> {
		const folders = vscode.workspace.workspaceFolders;

		if (!folders || folders.length === 0) {
			return undefined;
		}

		for (const folder of folders) {
			const envPath = path.join(folder.uri.fsPath, '.env');
			const fromDotEnv = await this.readRadCbprojFromDotEnv(envPath);

			if (fromDotEnv) {
				const resolved = path.isAbsolute(fromDotEnv)
					? path.normalize(fromDotEnv)
					: path.resolve(path.dirname(envPath), fromDotEnv);

				if (await this.isCbprojFile(resolved)) {
					this.output.appendLine(
						`[Projeto] RAD_CBPROJ carregado de ${envPath}: ${resolved}`
					);
					return {
						workspaceFolder: folder,
						projectPath: resolved
					};
				}
			}
		}

		const inherited = process.env.RAD_CBPROJ;

		if (inherited) {
			for (const folder of folders) {
				const resolved = path.isAbsolute(inherited)
					? path.normalize(inherited)
					: path.resolve(folder.uri.fsPath, inherited);

				if (await this.isCbprojFile(resolved)) {
					this.output.appendLine(
						`[Projeto] RAD_CBPROJ herdado do ambiente: ${resolved}`
					);
					return {
						workspaceFolder: folder,
						projectPath: resolved
					};
				}
			}
		}

		return undefined;
	}

	private async readRadCbprojFromDotEnv(envPath: string): Promise<string | undefined> {
		let content: string;

		try {
			content = await fs.readFile(envPath, 'utf8');
		} catch {
			return undefined;
		}

		for (const rawLine of content.split(/\r?\n/)) {
			const match = rawLine.match(
				/^\s*(?:export\s+)?RAD_CBPROJ\s*=\s*(.*)\s*$/i
			);

			if (!match) {
				continue;
			}

			return this.decodeDotEnvValue(match[1]);
		}

		return undefined;
	}

	private decodeDotEnvValue(raw: string): string {
		let value = raw.trim();

		if (
			(value.startsWith('"') && value.endsWith('"')) ||
			(value.startsWith("'") && value.endsWith("'"))
		) {
			const quote = value[0];
			value = value.slice(1, -1);

			if (quote === '"') {
				value = value
					.replace(/\\n/g, '\n')
					.replace(/\\r/g, '\r')
					.replace(/\\t/g, '\t')
					.replace(/\\"/g, '"')
					.replace(/\\\\/g, '\\');
			}
		} else {
			value = value.replace(/\s+#.*$/, '').trimEnd();
		}

		return value.replace(/\$\{([A-Za-z_][A-Za-z0-9_]*)\}/g, (_, name: string) => {
			return process.env[name] ?? '';
		});
	}

	private async writeRadCbprojToDotEnv(
		workspaceFolder: vscode.WorkspaceFolder,
		projectPath: string
	): Promise<void> {
		const relative = path.relative(
			workspaceFolder.uri.fsPath,
			projectPath
		);

		const portable = relative.length === 0
			? path.basename(projectPath)
			: `.\\${relative}`;

		await this.writeDotEnvVariable(
			workspaceFolder,
			'RAD_CBPROJ',
			portable,
			true
		);

		this.output.appendLine(
			`[Projeto] RAD_CBPROJ salvo em ${path.join(workspaceFolder.uri.fsPath, '.env')}`
		);
	}

	private async writeDotEnvVariable(
		workspaceFolder: vscode.WorkspaceFolder,
		name: string,
		value: string,
		preserveWindowsBackslashes: boolean
	): Promise<void> {
		const envPath = path.join(workspaceFolder.uri.fsPath, '.env');
		let content = '';

		try {
			content = await fs.readFile(envPath, 'utf8');
		} catch {
			content = '';
		}

		const serialized = preserveWindowsBackslashes
			? value
			: path.normalize(value);

		// Aspas simples preservam barras invertidas literalmente e evitam
		// que sequências como \n, \r ou \t sejam interpretadas pelo parser do .env.
		const assignment = serialized.includes("'")
			? `${name}=${serialized}`
			: `${name}='${serialized}'`;

		const lineRegex = new RegExp(
			`^\\s*(?:export\\s+)?${name}\\s*=.*$`,
			'im'
		);
		const lineEnding = content.includes('\r\n') ? '\r\n' : os.EOL;

		if (lineRegex.test(content)) {
			content = content.replace(lineRegex, assignment);
		} else {
			if (content.length > 0 && !content.endsWith('\n')) {
				content += lineEnding;
			}

			content += assignment + lineEnding;
		}

		await fs.writeFile(envPath, content, 'utf8');
	}

	private async isCbprojFile(candidate: string): Promise<boolean> {
		if (path.extname(candidate).toLowerCase() !== '.cbproj') {
			return false;
		}

		try {
			const stat = await fs.stat(candidate);
			return stat.isFile();
		} catch {
			return false;
		}
	}

	private errorMessage(error: unknown): string {
		return error instanceof Error ? error.message : String(error);
	}
}
