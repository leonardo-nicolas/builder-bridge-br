// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Builder Bridge BR contributors

import * as path from 'node:path';
import * as vscode from 'vscode';
import { ProjectService } from '../services/projectService';
import { RadStudioService } from '../services/radStudioService';
import { RadToolsService } from '../services/radToolsService';
import { ProjectTreeItem } from '../views/projectTreeItem';

async function requireProjectContext(
	projectService: ProjectService,
	item?: ProjectTreeItem
): Promise<{
	workspaceFolder: vscode.WorkspaceFolder;
	projectPath: string;
	documentPath: string;
}> {
	await projectService.ensureProjectSelected();
	const state = projectService.current;

	if (!state.workspaceFolder || !state.projectPath) {
		throw new Error('Nenhum projeto .cbproj está selecionado.');
	}

	return {
		workspaceFolder: state.workspaceFolder,
		projectPath: state.projectPath,
		documentPath: item?.filePath ?? state.projectPath
	};
}

async function runProjectBuildAction(
	projectService: ProjectService,
	radTools: RadToolsService,
	item: ProjectTreeItem | undefined,
	action: '--make' | '--build',
	label: string
): Promise<void> {
	try {
		const project = await requireProjectContext(projectService, item);

		await vscode.window.withProgress(
			{
				location: vscode.ProgressLocation.Notification,
				title: 'Builder Bridge BR',
				cancellable: false
			},
			async progress => {
				progress.report({
					message: `${label} ${path.basename(project.projectPath)}...`
				});

				await radTools.run(
					project.workspaceFolder,
					[
						'--project',
						project.projectPath,
						action
					]
				);
			}
		);

		vscode.window.showInformationMessage(
			`Builder Bridge BR: ${label} concluído para ${path.basename(project.projectPath)}.`
		);
	} catch (error) {
		await showError(error, radTools);
	}
}


async function generateProjectIntelliSense(
	projectService: ProjectService,
	radTools: RadToolsService,
	item?: ProjectTreeItem
): Promise<void> {
	try {
		const project = await requireProjectContext(projectService, item);

		await vscode.window.withProgress(
			{
				location: vscode.ProgressLocation.Notification,
				title: 'Builder Bridge BR',
				cancellable: false
			},
			async progress => {
				progress.report({
					message: 'Lendo dependências do projeto e gerando IntelliSense...'
				});

				await radTools.run(
					project.workspaceFolder,
					[
						'--project',
						project.projectPath,
						'--generate-cpp-properties'
					]
				);

				progress.report({
					message: 'Reiniciando o índice C/C++ do VS Code...'
				});

				const cppTools = vscode.extensions.getExtension('ms-vscode.cpptools');
				if (!cppTools) {
					throw new Error(
						'O c_cpp_properties.json foi gerado, mas a extensão C/C++ da Microsoft (ms-vscode.cpptools) não está instalada.'
					);
				}

				if (!cppTools.isActive) {
					await cppTools.activate();
				}

				try {
					await vscode.commands.executeCommand('C_Cpp.ResetDatabase');
					radTools.log('[IntelliSense] Comando C_Cpp.ResetDatabase executado.');
				} catch (error) {
					const message = error instanceof Error ? error.message : String(error);
					radTools.log(
						`[IntelliSense] c_cpp_properties.json foi gerado, mas o reset automático do cpptools falhou: ${message}`
					);
					vscode.window.showWarningMessage(
						'Builder Bridge BR: IntelliSense gerado, mas não foi possível reiniciar automaticamente o índice C/C++. Execute “C/C++: Reset IntelliSense Database” manualmente.'
					);
					return;
				}
			}
		);

		vscode.window.showInformationMessage(
			`Builder Bridge BR: IntelliSense gerado pelas dependências de ${path.basename(project.projectPath)} e índice C/C++ reiniciado.`
		);
	} catch (error) {
		await showError(error, radTools);
	}
}

async function openWithRadStudio(
	mode: 'single' | 'default' | 'other',
	item: ProjectTreeItem | undefined,
	projectService: ProjectService,
	radStudio: RadStudioService,
	radTools: RadToolsService
): Promise<void> {
	try {
		const project = await requireProjectContext(projectService, item);
		const info = await projectService.ensureProjectSelected();

		if (!info) {
			return;
		}

		switch (mode) {
			case 'single':
				await radStudio.openSingle(info, project.documentPath);
				break;
			case 'default':
				await radStudio.openDefault(info, project.documentPath);
				break;
			case 'other':
				await radStudio.openOther(info, project.documentPath);
				break;
		}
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

export function registerProjectCommands(
	context: vscode.ExtensionContext,
	projectService: ProjectService,
	radTools: RadToolsService,
	radStudio: RadStudioService
): void {
	context.subscriptions.push(
		vscode.commands.registerCommand(
			'builder-bridge-br.selectMainProject',
			async () => {
				try {
					await vscode.window.withProgress(
						{
							location: vscode.ProgressLocation.Notification,
							title: 'Builder Bridge BR',
							cancellable: false
						},
						async progress => {
							progress.report({
								message: 'Selecionando e carregando projeto...'
							});
							return projectService.selectMainProject();
						}
					);
				} catch (error) {
					await showError(error, radTools);
				}
			}
		),
		vscode.commands.registerCommand(
			'builder-bridge-br.refreshProject',
			async () => {
				if (!projectService.hasProject) {
					await vscode.commands.executeCommand(
						'builder-bridge-br.selectMainProject'
					);
					return;
				}

				try {
					await vscode.window.withProgress(
						{
							location: vscode.ProgressLocation.Window,
							title: 'Builder Bridge BR: atualizando projeto...',
							cancellable: false
						},
						async () => projectService.refresh()
					);
				} catch (error) {
					await showError(error, radTools);
				}
			}
		),
		vscode.commands.registerCommand(
			'builder-bridge-br.projectInfo',
			async () => {
				try {
					const info = await projectService.ensureProjectSelected();

					if (!info) {
						return;
					}

					const selected = await vscode.window.showQuickPick(
						info.targets.map(target => ({
							label:
								`${target.active ? '$(check) ' : ''}` +
								`${target.platform} / ${target.config}`,
							description:
								`${target.compiler.name} • ` +
								`${target.debug.debuggable ? 'Depurável' : 'Sem debug'}`,
							detail:
								`Símbolos: ${target.debug.symbolFormat}` +
								(target.output.directory
									? ` • Output: ${target.output.directory}`
									: ''),
							target
						})),
						{
							title: `Builder Bridge BR — ${info.project.name}`,
							placeHolder:
								`Ativo: ${info.project.active.platform} / ${info.project.active.config}`
						}
					);

					if (!selected) {
						return;
					}

					const target = selected.target;
					vscode.window.showInformationMessage(
						`${info.project.name}: ${target.platform}/${target.config} • ` +
						`${target.compiler.name} • ${target.debug.symbolFormat}`
					);
				} catch (error) {
					await showError(error, radTools);
				}
			}
		),
		vscode.commands.registerCommand(
			'builder-bridge-br.closeProject',
			() => {
				projectService.closeCurrentProject();
				vscode.window.showInformationMessage(
					'Builder Bridge BR: projeto fechado nesta sessão.'
				);
			}
		),
		vscode.commands.registerCommand(
			'builder-bridge-br.closeGroupProject',
			() => {
				projectService.closeCurrentProject();
				vscode.window.showInformationMessage(
					'Builder Bridge BR: groupproj fechado nesta sessão.'
				);
			}
		),
		vscode.commands.registerCommand(
			'builder-bridge-br.projectMake',
			async (item: ProjectTreeItem | undefined) =>
				runProjectBuildAction(
					projectService,
					radTools,
					item,
					'--make',
					'Make'
				)
		),
		vscode.commands.registerCommand(
			'builder-bridge-br.projectBuild',
			async (item: ProjectTreeItem | undefined) =>
				runProjectBuildAction(
					projectService,
					radTools,
					item,
					'--build',
					'Build'
				)
		),
		vscode.commands.registerCommand(
			'builder-bridge-br.generateProjectIntelliSense',
			async (item: ProjectTreeItem | undefined) =>
				generateProjectIntelliSense(projectService, radTools, item)
		),
		vscode.commands.registerCommand(
			'builder-bridge-br.openRadStudioSingle',
			async (item: ProjectTreeItem | undefined) =>
				openWithRadStudio(
					'single',
					item,
					projectService,
					radStudio,
					radTools
				)
		),
		vscode.commands.registerCommand(
			'builder-bridge-br.openDefaultRadStudio',
			async (item: ProjectTreeItem | undefined) =>
				openWithRadStudio(
					'default',
					item,
					projectService,
					radStudio,
					radTools
				)
		),
		vscode.commands.registerCommand(
			'builder-bridge-br.openOtherRadStudio',
			async (item: ProjectTreeItem | undefined) =>
				openWithRadStudio(
					'other',
					item,
					projectService,
					radStudio,
					radTools
				)
		),
		vscode.commands.registerCommand(
			'builder-bridge-br.openGroupRadStudioSingle',
			async (item: ProjectTreeItem | undefined) =>
				openWithRadStudio('single', item, projectService, radStudio, radTools)
		),
		vscode.commands.registerCommand(
			'builder-bridge-br.openGroupDefaultRadStudio',
			async (item: ProjectTreeItem | undefined) =>
				openWithRadStudio('default', item, projectService, radStudio, radTools)
		),
		vscode.commands.registerCommand(
			'builder-bridge-br.openGroupOtherRadStudio',
			async (item: ProjectTreeItem | undefined) =>
				openWithRadStudio('other', item, projectService, radStudio, radTools)
		)
	);
}
