// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Builder Bridge BR contributors

import * as fs from 'node:fs/promises';
import * as path from 'node:path';
import * as vscode from 'vscode';
import { ProjectService } from '../services/projectService';
import { RadToolsService } from '../services/radToolsService';
import { ProjectTreeItem } from '../views/projectTreeItem';

type NewItemContext = vscode.Uri | ProjectTreeItem | undefined;
type NewItemKind = 'CppUnit' | 'CppFile' | 'HeaderFile' | 'DelphiUnit';

interface ResolvedNewItemContext {
	workspaceFolder: vscode.WorkspaceFolder;
	projectPath: string;
	projectDirectory: string;
	physicalDirectory?: string;
	virtualFolderPath?: string;
}

function isTreeItem(value: NewItemContext): value is ProjectTreeItem {
	return value instanceof ProjectTreeItem;
}

async function isDirectory(value: string): Promise<boolean> {
	try {
		return (await fs.stat(value)).isDirectory();
	} catch {
		return false;
	}
}

function isPathInside(child: string, parent: string): boolean {
	const relative = path.relative(parent, child);
	return relative === '' || (!relative.startsWith('..') && !path.isAbsolute(relative));
}

async function resolveContext(
	projectService: ProjectService,
	context?: NewItemContext
): Promise<ResolvedNewItemContext | undefined> {
	const info = await projectService.ensureProjectSelected();
	const state = projectService.current;

	if (!info || !state.workspaceFolder || !state.projectPath) {
		return undefined;
	}

	const projectDirectory = info.project.directory;

	if (context instanceof vscode.Uri) {
		if (context.scheme !== 'file' || !(await isDirectory(context.fsPath))) {
			vscode.window.showErrorMessage(
				'Builder Bridge BR: o menu Novo deve ser usado sobre uma pasta do Explorer.'
			);
			return undefined;
		}

		if (!isPathInside(context.fsPath, projectDirectory)) {
			vscode.window.showErrorMessage(
				`Builder Bridge BR: a pasta selecionada deve estar dentro da raiz do cbproj: ${projectDirectory}`
			);
			return undefined;
		}

		return {
			workspaceFolder: state.workspaceFolder,
			projectPath: state.projectPath,
			projectDirectory,
			physicalDirectory: context.fsPath
		};
	}

	if (isTreeItem(context) && context.kind === 'folder') {
		return {
			workspaceFolder: state.workspaceFolder,
			projectPath: state.projectPath,
			projectDirectory,
			virtualFolderPath: context.virtualFolderPath,
			physicalDirectory: context.physicalDirectory
		};
	}

	return {
		workspaceFolder: state.workspaceFolder,
		projectPath: state.projectPath,
		projectDirectory
	};
}

function validateIdentifier(value: string): string | undefined {
	if (!/^[A-Za-z_][A-Za-z0-9_]*$/.test(value)) {
		return 'Use um identificador válido: letras, números e underscore; o primeiro caractere não pode ser número.';
	}
	return undefined;
}

function validateDelphiIdentifier(value: string): string | undefined {
	if (!/^[A-Za-z_][A-Za-z0-9_]*$/.test(value)) {
		return 'Use um nome de Unit Delphi válido.';
	}
	return undefined;
}

function validateSimpleFileName(value: string): string | undefined {
	if (!value.trim()) {
		return 'Informe um nome.';
	}
	if (/[\\/:*?"<>|]/.test(value)) {
		return 'Informe somente o nome do arquivo, sem caminho e sem caracteres inválidos do Windows.';
	}
	return undefined;
}

async function askName(kind: NewItemKind): Promise<string | undefined> {
	if (kind === 'HeaderFile') {
		const extension = await vscode.window.showQuickPick(
			[
				{ label: '.h', description: 'Header C/C++ tradicional', value: '.h' },
				{ label: '.hpp', description: 'Header C++', value: '.hpp' }
			],
			{
				title: 'Builder Bridge BR — Novo Header',
				placeHolder: 'Escolha a extensão do header'
			}
		);

		if (!extension) {
			return undefined;
		}

		const base = await vscode.window.showInputBox({
			title: `Builder Bridge BR — Novo ${extension.label}`,
			prompt: 'Nome do arquivo sem extensão',
			placeHolder: 'MeuHeader',
			validateInput: value => {
				const trimmed = value.trim();
				const basic = validateSimpleFileName(trimmed);
				if (basic) {
					return basic;
				}
				return path.extname(trimmed)
					? 'Informe o nome do header sem extensão; a extensão já foi escolhida acima.'
					: undefined;
			}
		});

		return base ? `${base.trim()}${extension.value}` : undefined;
	}

	const title = kind === 'CppUnit'
		? 'Nova Unit C++'
		: kind === 'CppFile'
			? 'Novo código C++'
			: 'Nova Unit Delphi';

	const value = await vscode.window.showInputBox({
		title: `Builder Bridge BR — ${title}`,
		prompt: kind === 'CppFile'
			? 'Nome do arquivo; .cpp é opcional'
			: 'Nome case-sensitive da Unit, sem extensão',
		placeHolder: kind === 'CppUnit'
			? 'Unit1'
			: kind === 'CppFile'
				? 'MeuCodigo'
				: 'Unit2',
		validateInput: raw => {
			const input = raw.trim();
			if (kind === 'CppUnit') {
				return validateIdentifier(input);
			}
			if (kind === 'DelphiUnit') {
				return validateDelphiIdentifier(input);
			}
			const extension = path.extname(input);
			if (extension && extension.toLowerCase() !== '.cpp') {
				return 'Use um nome sem extensão ou terminado em .cpp.';
			}
			const withoutCpp = extension ? input.slice(0, -extension.length) : input;
			return validateSimpleFileName(withoutCpp);
		}
	});

	return value?.trim();
}

async function runNewItem(
	kind: NewItemKind,
	context: NewItemContext,
	projectService: ProjectService,
	radTools: RadToolsService
): Promise<void> {
	const target = await resolveContext(projectService, context);
	if (!target) {
		return;
	}

	const name = await askName(kind);
	if (!name) {
		return;
	}

	const option = kind === 'CppUnit'
		? '--new-cpp-unit'
		: kind === 'CppFile'
			? '--new-cpp-file'
			: kind === 'HeaderFile'
				? '--new-header-file'
				: '--new-delphi-unit';

	const args = ['--project', target.projectPath, option, name];

	if (target.physicalDirectory) {
		args.push('--new-item-directory', target.physicalDirectory);
	}

	if (target.virtualFolderPath) {
		args.push('--virtual-folder', target.virtualFolderPath);
	}

	await vscode.window.withProgress(
		{
			location: vscode.ProgressLocation.Notification,
			title: 'Builder Bridge BR',
			cancellable: false
		},
		async progress => {
			progress.report({ message: `Criando ${name}...` });
			await radTools.run(target.workspaceFolder, args);
		}
	);

	await projectService.refresh();
	vscode.window.showInformationMessage(
		`Builder Bridge BR: ${name} criado e adicionado ao projeto.`
	);
}

async function newVirtualFolder(
	context: NewItemContext,
	projectService: ProjectService,
	radTools: RadToolsService
): Promise<void> {
	const target = await resolveContext(projectService, context);
	if (!target) {
		return;
	}

	const name = await vscode.window.showInputBox({
		title: 'Builder Bridge BR — Nova pasta virtual',
		prompt: 'Nome da nova pasta virtual',
		placeHolder: 'MinhaPasta',
		validateInput: value => validateSimpleFileName(value.trim())
	});

	if (!name) {
		return;
	}

	let parentVirtual = target.virtualFolderPath;

	if (!parentVirtual && target.physicalDirectory) {
		const relative = path.relative(target.projectDirectory, target.physicalDirectory);
		if (relative && relative !== '.') {
			parentVirtual = relative.replace(/[\\/]+/g, '\\');
		}
	}

	const virtualPath = parentVirtual
		? `${parentVirtual}\\${name.trim()}`
		: name.trim();

	await radTools.run(
		target.workspaceFolder,
		[
			'--project',
			target.projectPath,
			'--new-virtual-folder',
			virtualPath
		]
	);

	await projectService.refresh();
	vscode.window.showInformationMessage(
		`Builder Bridge BR: pasta virtual ${virtualPath} criada.`
	);
}

async function showError(error: unknown, radTools: RadToolsService): Promise<void> {
	const message = error instanceof Error ? error.message : String(error);
	const firstLine = message.split(/\r?\n/, 1)[0].trim();
	const action = await vscode.window.showErrorMessage(
		`Builder Bridge BR: ${firstLine}`,
		'Abrir Saída'
	);
	if (action === 'Abrir Saída') {
		radTools.showOutput(false);
	}
}

export function registerNewItemCommands(
	context: vscode.ExtensionContext,
	projectService: ProjectService,
	radTools: RadToolsService
): void {
	const register = (
		command: string,
		kind: NewItemKind
	): vscode.Disposable => vscode.commands.registerCommand(
		command,
		async (source?: NewItemContext) => {
			try {
				await runNewItem(kind, source, projectService, radTools);
			} catch (error) {
				await showError(error, radTools);
			}
		}
	);

	context.subscriptions.push(
		register('builder-bridge-br.newCppUnit', 'CppUnit'),
		register('builder-bridge-br.newCppFile', 'CppFile'),
		register('builder-bridge-br.newHeaderFile', 'HeaderFile'),
		register('builder-bridge-br.newDelphiUnit', 'DelphiUnit'),
		vscode.commands.registerCommand(
			'builder-bridge-br.newVirtualFolder',
			async (source?: NewItemContext) => {
				try {
					await newVirtualFolder(source, projectService, radTools);
				} catch (error) {
					await showError(error, radTools);
				}
			}
		)
	);
}
