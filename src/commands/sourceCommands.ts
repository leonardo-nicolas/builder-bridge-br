// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Builder Bridge BR contributors

import * as path from 'node:path';
import * as vscode from 'vscode';
import { RadProjectInfo } from '../models/projectInfo';
import { ProjectService } from '../services/projectService';
import { RadToolsService } from '../services/radToolsService';
import { ProjectTreeItem } from '../views/projectTreeItem';

const supportedExtensions = new Set(['.cpp', '.h', '.hpp', '.pas']);

type SourceArgument = vscode.Uri | ProjectTreeItem | undefined;

async function openPath(filePath: string | undefined): Promise<void> {
	if (!filePath) {
		vscode.window.showWarningMessage(
			'Builder Bridge BR: este item não possui arquivo associado.'
		);
		return;
	}

	try {
		const document = await vscode.workspace.openTextDocument(vscode.Uri.file(filePath));
		await vscode.window.showTextDocument(document, {
			preview: false,
			preserveFocus: false
		});
	} catch (error) {
		const message = error instanceof Error ? error.message : String(error);
		vscode.window.showErrorMessage(
			`Builder Bridge BR: não foi possível abrir ${filePath}. ${message}`
		);
	}
}

function isTreeItem(value: SourceArgument): value is ProjectTreeItem {
	return value instanceof ProjectTreeItem;
}

function sourcePaths(
	primary?: SourceArgument,
	selectedUris?: vscode.Uri[]
): string[] {
	if (isTreeItem(primary)) {
		const filePath = primary.kind === 'unit'
			? primary.cppPath
			: primary.filePath;
		return filePath ? [filePath] : [];
	}

	const uris = selectedUris && selectedUris.length > 0
		? selectedUris
		: primary instanceof vscode.Uri
			? [primary]
			: [];

	const result: string[] = [];
	const seen = new Set<string>();

	for (const uri of uris) {
		if (uri.scheme !== 'file') {
			continue;
		}

		const extension = path.extname(uri.fsPath).toLowerCase();
		if (!supportedExtensions.has(extension)) {
			continue;
		}

		const key = path.normalize(uri.fsPath).toLowerCase();
		if (!seen.has(key)) {
			seen.add(key);
			result.push(uri.fsPath);
		}
	}

	return result;
}

async function getProjectContext(
	projectService: ProjectService
): Promise<{
	info: RadProjectInfo;
	workspaceFolder: vscode.WorkspaceFolder;
	projectPath: string;
} | undefined> {
	const info = await projectService.ensureProjectSelected();
	if (!info) {
		return undefined;
	}

	const state = projectService.current;
	if (!state.workspaceFolder || !state.projectPath) {
		return undefined;
	}

	return {
		info,
		workspaceFolder: state.workspaceFolder,
		projectPath: state.projectPath
	};
}

function normalized(value: string): string {
	return path.normalize(value).toLowerCase();
}

function fileAlreadyInProject(info: RadProjectInfo, filePath: string): boolean {
	const expected = normalized(filePath);

	for (const item of info.files.items) {
		if (item.physicalPath && normalized(item.physicalPath) === expected) {
			return true;
		}

		if (!item.dependentOn) {
			continue;
		}

		const fromProject = path.resolve(info.project.directory, item.dependentOn);
		if (normalized(fromProject) === expected) {
			return true;
		}

		if (item.physicalPath) {
			const besideSource = path.resolve(path.dirname(item.physicalPath), item.dependentOn);
			if (normalized(besideSource) === expected) {
				return true;
			}
		}
	}

	return false;
}

async function addToProject(
	projectService: ProjectService,
	radTools: RadToolsService,
	primary?: SourceArgument,
	selectedUris?: vscode.Uri[]
): Promise<void> {
	const files = sourcePaths(primary, selectedUris);
	if (files.length === 0) {
		return;
	}

	const project = await getProjectContext(projectService);
	if (!project) {
		return;
	}

	const toAdd: string[] = [];
	const alreadyAdded: string[] = [];

	for (const file of files) {
		if (fileAlreadyInProject(project.info, file)) {
			alreadyAdded.push(path.basename(file));
		} else {
			toAdd.push(file);
		}
	}

	if (alreadyAdded.length > 0) {
		vscode.window.showInformationMessage(
			alreadyAdded.length === 1
				? `Builder Bridge BR: ${alreadyAdded[0]} já está adicionado ao projeto.`
				: `Builder Bridge BR: ${alreadyAdded.length} arquivos selecionados já pertencem ao projeto.`
		);
	}

	if (toAdd.length === 0) {
		return;
	}

	const args = ['--project', project.projectPath];
	for (const file of toAdd) {
		args.push('--add-code-file', file);
	}

	await radTools.run(project.workspaceFolder, args);
	await projectService.refresh();

	vscode.window.showInformationMessage(
		toAdd.length === 1
			? `Builder Bridge BR: ${path.basename(toAdd[0])} adicionado ao projeto.`
			: `Builder Bridge BR: ${toAdd.length} arquivos adicionados ao projeto.`
	);
}

async function compileFile(
	projectService: ProjectService,
	radTools: RadToolsService,
	primary?: SourceArgument,
	selectedUris?: vscode.Uri[]
): Promise<void> {
	const files = sourcePaths(primary, selectedUris);

	if (files.length !== 1) {
		if (files.length > 1) {
			vscode.window.showWarningMessage(
				'Builder Bridge BR: a compilação individual aceita somente um arquivo/Unit por vez.'
			);
		}
		return;
	}

	const file = files[0];
	const extension = path.extname(file).toLowerCase();

	if (extension === '.h' || extension === '.hpp') {
		vscode.window.showInformationMessage(
			'Builder Bridge BR: headers .h/.hpp não são unidades compiláveis independentes. Compile o .cpp/Unit que utiliza este header.'
		);
		return;
	}

	const project = await getProjectContext(projectService);
	if (!project) {
		return;
	}

	const args = extension === '.pas'
		? ['--project', project.projectPath, '--generate-delphi-hpp', file]
		: ['--project', project.projectPath, '--code-file', file];

	try {
		await vscode.window.withProgress(
			{
				location: vscode.ProgressLocation.Notification,
				title: 'Builder Bridge BR',
				cancellable: false
			},
			async progress => {
				progress.report({ message: `Compilando ${path.basename(file)}...` });
				await radTools.run(project.workspaceFolder, args);
			}
		);

		if (extension === '.pas') {
			await projectService.refresh();
		}

		vscode.window.showInformationMessage(
			`Builder Bridge BR: ${path.basename(file)} compilado com sucesso.`
		);
	} catch (error) {
		await showError(error, radTools, true);
	}
}

async function removeFromBuild(
	projectService: ProjectService,
	radTools: RadToolsService,
	primary?: SourceArgument,
	selectedUris?: vscode.Uri[]
): Promise<void> {
	const files = sourcePaths(primary, selectedUris);
	if (files.length === 0) {
		return;
	}

	const buildableFiles = files.filter(file => {
		const extension = path.extname(file).toLowerCase();
		return extension !== '.h' && extension !== '.hpp';
	});

	if (buildableFiles.length !== files.length) {
		vscode.window.showInformationMessage(
			'Builder Bridge BR: headers .h/.hpp não participam diretamente da compilação; não há o que remover do build para esses arquivos.'
		);
	}

	if (buildableFiles.length === 0) {
		return;
	}

	const project = await getProjectContext(projectService);
	if (!project) {
		return;
	}

	const args = ['--project', project.projectPath];
	for (const file of buildableFiles) {
		args.push('--remove-code-from-build', file);
	}

	await radTools.run(project.workspaceFolder, args);
	await projectService.refresh();

	vscode.window.showInformationMessage(
		buildableFiles.length === 1
			? `Builder Bridge BR: ${path.basename(buildableFiles[0])} removido do build.`
			: `Builder Bridge BR: ${buildableFiles.length} arquivos removidos do build.`
	);
}

async function removeFromProject(
	projectService: ProjectService,
	radTools: RadToolsService,
	primary?: SourceArgument,
	selectedUris?: vscode.Uri[]
): Promise<void> {
	const files = sourcePaths(primary, selectedUris);
	if (files.length === 0) {
		return;
	}

	const project = await getProjectContext(projectService);
	if (!project) {
		return;
	}

	const args = ['--project', project.projectPath];
	for (const file of files) {
		args.push('--remove-code-file', file);
	}

	await radTools.run(project.workspaceFolder, args);
	await projectService.refresh();

	vscode.window.showInformationMessage(
		files.length === 1
			? `Builder Bridge BR: ${path.basename(files[0])} removido do projeto. O arquivo físico foi preservado.`
			: `Builder Bridge BR: ${files.length} arquivos removidos do projeto. Os arquivos físicos foram preservados.`
	);
}

async function showError(
	error: unknown,
	radTools: RadToolsService,
	openOutputAutomatically = false
): Promise<void> {
	const message = error instanceof Error ? error.message : String(error);
	const firstLine = message.split(/\r?\n/, 1)[0].trim();
	console.error(error);

	if (openOutputAutomatically) {
		radTools.showOutput(false);
	}

	const action = await vscode.window.showErrorMessage(
		`Builder Bridge BR: ${firstLine}`,
		'Abrir Saída'
	);

	if (action === 'Abrir Saída') {
		radTools.showOutput(false);
	}
}

export function registerSourceCommands(
	context: vscode.ExtensionContext,
	projectService: ProjectService,
	radTools: RadToolsService
): void {
	context.subscriptions.push(
		vscode.commands.registerCommand(
			'builder-bridge-br.openFile',
			async (item: ProjectTreeItem) => openPath(item?.filePath)
		),
		vscode.commands.registerCommand(
			'builder-bridge-br.openUnitCpp',
			async (item: ProjectTreeItem) => openPath(item?.cppPath)
		),
		vscode.commands.registerCommand(
			'builder-bridge-br.openUnitHeader',
			async (item: ProjectTreeItem) => openPath(item?.headerPath)
		),
		vscode.commands.registerCommand(
			'builder-bridge-br.addToProject',
			async (primary?: SourceArgument, selectedUris?: vscode.Uri[]) => {
				try {
					await addToProject(projectService, radTools, primary, selectedUris);
				} catch (error) {
					await showError(error, radTools);
				}
			}
		),
		vscode.commands.registerCommand(
			'builder-bridge-br.compileFile',
			async (primary?: SourceArgument, selectedUris?: vscode.Uri[]) =>
				compileFile(projectService, radTools, primary, selectedUris)
		),
		vscode.commands.registerCommand(
			'builder-bridge-br.removeFromBuild',
			async (primary?: SourceArgument, selectedUris?: vscode.Uri[]) => {
				try {
					await removeFromBuild(projectService, radTools, primary, selectedUris);
				} catch (error) {
					await showError(error, radTools);
				}
			}
		),
		vscode.commands.registerCommand(
			'builder-bridge-br.removeFromProject',
			async (primary?: SourceArgument, selectedUris?: vscode.Uri[]) => {
				try {
					await removeFromProject(projectService, radTools, primary, selectedUris);
				} catch (error) {
					await showError(error, radTools);
				}
			}
		)
	);
}
