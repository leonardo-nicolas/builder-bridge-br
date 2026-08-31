// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Builder Bridge BR contributors

import * as vscode from 'vscode';
import { ProjectService } from '../services/projectService';
import { RadToolsService } from '../services/radToolsService';
import { ProjectTreeItem } from '../views/projectTreeItem';

async function requireTarget(
	item: ProjectTreeItem | undefined,
	projectService: ProjectService
): Promise<{
	workspaceFolder: vscode.WorkspaceFolder;
	projectPath: string;
	platform: string;
	config: string;
} | undefined> {
	if (!item || item.kind !== 'config' || !item.platform || !item.config) {
		return undefined;
	}

	await projectService.ensureProjectSelected();
	const state = projectService.current;

	if (!state.workspaceFolder || !state.projectPath) {
		return undefined;
	}

	return {
		workspaceFolder: state.workspaceFolder,
		projectPath: state.projectPath,
		platform: item.platform,
		config: item.config
	};
}

async function runTargetAction(
	item: ProjectTreeItem | undefined,
	projectService: ProjectService,
	radTools: RadToolsService,
	action: '--clean-all' | '--make' | '--build',
	label: string
): Promise<void> {
	const target = await requireTarget(item, projectService);

	if (!target) {
		return;
	}

	try {
		await vscode.window.withProgress(
			{
				location: vscode.ProgressLocation.Notification,
				title: 'Builder Bridge BR',
				cancellable: false
			},
			async progress => {
				progress.report({
					message: `${label} ${target.platform}/${target.config}...`
				});

				await radTools.run(
					target.workspaceFolder,
					[
						'--project',
						target.projectPath,
						'--target',
						target.platform,
						target.config,
						action
					]
				);
			}
		);

		vscode.window.showInformationMessage(
			`Builder Bridge BR: ${label} concluído para ${target.platform}/${target.config}.`
		);
	} catch (error) {
		await showError(error, radTools);
	}
}

async function setDefaultTarget(
	item: ProjectTreeItem | undefined,
	projectService: ProjectService,
	radTools: RadToolsService
): Promise<void> {
	const target = await requireTarget(item, projectService);

	if (!target) {
		return;
	}

	try {
		await radTools.run(
			target.workspaceFolder,
			[
				'--project',
				target.projectPath,
				'--set-target',
				target.platform,
				target.config
			]
		);

		await projectService.refresh();

		vscode.window.showInformationMessage(
			`Builder Bridge BR: ${target.platform}/${target.config} definido como target padrão.`
		);
	} catch (error) {
		await showError(error, radTools);
	}
}

async function showError(
	error: unknown,
	radTools: RadToolsService
): Promise<void> {
	const message = error instanceof Error ? error.message : String(error);
	const firstLine = message.split(/\r?\n/, 1)[0].trim();

	const action = await vscode.window.showErrorMessage(
		`Builder Bridge BR: ${firstLine}`,
		'Abrir Saída'
	);

	if (action === 'Abrir Saída') {
		radTools.showOutput(false);
	}

	console.error(error);
}

export function registerTargetCommands(
	context: vscode.ExtensionContext,
	projectService: ProjectService,
	radTools: RadToolsService
): void {
	context.subscriptions.push(
		vscode.commands.registerCommand(
			'builder-bridge-br.targetClean',
			async (item: ProjectTreeItem | undefined) =>
				runTargetAction(item, projectService, radTools, '--clean-all', 'Limpeza')
		),
		vscode.commands.registerCommand(
			'builder-bridge-br.targetMake',
			async (item: ProjectTreeItem | undefined) =>
				runTargetAction(item, projectService, radTools, '--make', 'Make')
		),
		vscode.commands.registerCommand(
			'builder-bridge-br.targetBuild',
			async (item: ProjectTreeItem | undefined) =>
				runTargetAction(item, projectService, radTools, '--build', 'Build')
		),
		vscode.commands.registerCommand(
			'builder-bridge-br.setDefaultTarget',
			async (item: ProjectTreeItem | undefined) =>
				setDefaultTarget(item, projectService, radTools)
		)
	);
}
