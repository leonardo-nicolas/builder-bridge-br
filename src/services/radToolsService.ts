// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Builder Bridge BR contributors

import * as fs from 'node:fs';
import { execFile } from 'node:child_process';
import { promisify } from 'node:util';
import * as vscode from 'vscode';
import { RadProjectError, RadProjectInfo } from '../models/projectInfo';
import { PowerShellExecutable } from './powerShellService';

const execFileAsync = promisify(execFile);

interface ExecFileError extends Error {
	code?: number | string;
	stdout?: string;
	stderr?: string;
}

export interface RadToolsRunResult {
	stdout: string;
	stderr: string;
}

export class RadToolsService {
	public readonly scriptPath: string;

	public constructor(
		context: vscode.ExtensionContext,
		private readonly output: vscode.OutputChannel,
		public readonly powerShell: PowerShellExecutable
	) {
		this.scriptPath = vscode.Uri.joinPath(
			context.extensionUri,
			'resources',
			'rad-tools.ps1'
		).fsPath;
	}

	public isAvailable(): boolean {
		return fs.existsSync(this.scriptPath);
	}

	public showOutput(preserveFocus = true): void {
		this.output.show(preserveFocus);
	}

	public log(message: string): void {
		this.output.appendLine(message);
	}

	public async getProjectInfo(
		workspaceFolder: vscode.WorkspaceFolder,
		projectPath: string
	): Promise<RadProjectInfo> {
		return this.executeProjectInfoJson(
			workspaceFolder,
			[
				'--project-info',
				'--json',
				'--project',
				projectPath
			]
		);
	}

	public async run(
		workspaceFolder: vscode.WorkspaceFolder,
		args: string[]
	): Promise<RadToolsRunResult> {
		if (!this.isAvailable()) {
			throw new Error(
				`rad-tools.ps1 não encontrado em ${this.scriptPath}`
			);
		}

		this.output.appendLine('');
		this.output.appendLine(
			`[rad-tools] ${this.powerShell.path} ${args.map(argument => {
				return /\s/.test(argument)
					? `"${argument}"`
					: argument;
			}).join(' ')}`
		);

		let stdout = '';
		let stderr = '';

		try {
			const result = await this.execute(args, workspaceFolder);
			stdout = result.stdout;
			stderr = result.stderr;
		} catch (error) {
			const execError = error as ExecFileError;

			stdout = typeof execError.stdout === 'string' ? execError.stdout : '';
			stderr = typeof execError.stderr === 'string' ? execError.stderr : '';

			this.appendProcessOutput(stdout, stderr);

			const structuredError = this.tryReadStructuredError(stdout);

			if (structuredError) {
				throw new Error(structuredError);
			}

			const details = [stderr.trim(), stdout.trim()]
				.filter(value => value.length > 0);

			throw new Error(
				details.length > 0
					? details.join('\n\n')
					: execError.message
			);
		}

		this.appendProcessOutput(stdout, stderr);

		return { stdout, stderr };
	}

	private async executeProjectInfoJson(
		workspaceFolder: vscode.WorkspaceFolder,
		args: string[]
	): Promise<RadProjectInfo> {
		if (!this.isAvailable()) {
			throw new Error(
				`rad-tools.ps1 não encontrado em ${this.scriptPath}`
			);
		}

		this.output.appendLine(
			`[rad-tools] ${this.powerShell.path} ${args.join(' ')}`
		);

		let stdout = '';
		let stderr = '';

		try {
			const result = await this.execute(args, workspaceFolder);
			stdout = result.stdout;
			stderr = result.stderr;
		} catch (error) {
			const execError = error as ExecFileError;
			stdout = typeof execError.stdout === 'string' ? execError.stdout : '';
			stderr = typeof execError.stderr === 'string' ? execError.stderr : '';

			const structuredError = this.tryReadStructuredError(stdout);

			if (structuredError) {
				throw new Error(structuredError);
			}

			const details = [stderr.trim(), stdout.trim()]
				.filter(value => value.length > 0);

			throw new Error(
				details.length > 0
					? details.join('\n\n')
					: execError.message
			);
		}

		if (stderr.trim().length > 0) {
			this.output.appendLine(`[rad-tools stderr]\n${stderr.trim()}`);
		}

		const text = stdout.trim();

		if (text.length === 0) {
			throw new Error(
				'O rad-tools.ps1 não retornou nenhuma informação.'
			);
		}

		let response: RadProjectInfo | RadProjectError;

		try {
			response = JSON.parse(text) as RadProjectInfo | RadProjectError;
		} catch {
			this.output.appendLine(`[rad-tools stdout]\n${text}`);
			throw new Error(
				'O rad-tools.ps1 retornou conteúdo que não é JSON.'
			);
		}

		if (!response.ok) {
			throw new Error(response.error.message);
		}

		if (response.schemaVersion !== 1) {
			throw new Error(
				`Versão do contrato rad-tools não suportada: ` +
				`${response.schemaVersion}. Esperado: 1.`
			);
		}

		return response;
	}

	private async execute(
		args: string[],
		workspaceFolder: vscode.WorkspaceFolder
	): Promise<{ stdout: string; stderr: string }> {
		return execFileAsync(
			this.powerShell.path,
			[
				'-NoLogo',
				'-NoProfile',
				'-NonInteractive',
				'-ExecutionPolicy',
				'Bypass',
				'-File',
				this.scriptPath,
				...args
			],
			{
				cwd: workspaceFolder.uri.fsPath,
				encoding: 'utf8',
				maxBuffer: 20 * 1024 * 1024,
				windowsHide: true,
				env: {
					...process.env,
					LANG: 'pt_BR.UTF-8'
				}
			}
		);
	}

	private appendProcessOutput(stdout: string, stderr: string): void {
		if (stdout.trim()) {
			this.output.append(stdout);
			if (!stdout.endsWith('\n')) {
				this.output.appendLine('');
			}
		}

		if (stderr.trim()) {
			this.output.appendLine('');
			this.output.appendLine('[stderr]');
			this.output.append(stderr);
			if (!stderr.endsWith('\n')) {
				this.output.appendLine('');
			}
		}
	}

	private tryReadStructuredError(stdout: string): string | undefined {
		const text = stdout.trim();

		if (text.length === 0) {
			return undefined;
		}

		try {
			const response = JSON.parse(text) as RadProjectInfo | RadProjectError;

			if (!response.ok) {
				return response.error.message;
			}
		} catch {
			return undefined;
		}

		return undefined;
	}
}
