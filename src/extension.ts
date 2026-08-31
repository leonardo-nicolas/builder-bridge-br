// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Builder Bridge BR contributors

import * as vscode from 'vscode';
import { registerNewItemCommands as registrarComandosDeNovosItens } from './commands/newItemCommands';
import { registerProjectCommands as registrarComandosDoProjeto } from './commands/projectCommands';
import { registerSourceCommands as registrarComandosDaFonte } from './commands/sourceCommands';
import { registerTargetCommands as registrarComandosAlvos } from './commands/targetCommands';
import { EmbarcaderoLanguageService } from './language/embarcaderoLanguageService';
import { ProjectService } from './services/projectService';
import { resolvePowerShellExecutable as resolverExecutavelDoPowerShell } from './services/powerShellService';
import { RadStudioService } from './services/radStudioService';
import { RadToolsService } from './services/radToolsService';
import { WindowsDefenderService } from './services/windowsDefenderService';
import { ProjectTreeDragAndDropController } from './views/projectTreeDragAndDropController';
import { ProjectTreeProvider } from './views/projectTreeProvider';

export async function activate(context: vscode.ExtensionContext): Promise<void> {
	if (process.platform !== 'win32') {
		vscode.window.showErrorMessage(
			'Builder Bridge BR funciona somente no Windows.'
		);
		return;
	}

	const output = vscode.window.createOutputChannel('Builder Bridge BR');
	context.subscriptions.push(output);

	let powerShell;
	try {
		powerShell = await resolverExecutavelDoPowerShell(output);
	} catch (error) {
		const message = error instanceof Error ? error.message : String(error);
		output.appendLine(`[PowerShell] ${message}`);
		vscode.window.showErrorMessage(message);
		return;
	}

	const radTools = new RadToolsService(context, output, powerShell);
	const windowsDefenderValidacao = new WindowsDefenderService(output, powerShell, radTools.scriptPath);
	const projetoService = new ProjectService(radTools, output);
	const radStudio = new RadStudioService(projetoService, output);
	const fornecedorDeArvoreDeProjetos = new ProjectTreeProvider(projetoService);
	const arvoreDeProjetosDragAndDrop = new ProjectTreeDragAndDropController(
		projetoService,
		radTools,
		fornecedorDeArvoreDeProjetos
	);
	output.appendLine('[DnD] Controller do Project Manager registrado.');
	const languageService = new EmbarcaderoLanguageService(projetoService);
	const barraDeStatus = vscode.window.createStatusBarItem(
		vscode.StatusBarAlignment.Left,
		100
	);

	context.subscriptions.push(
		projetoService,
		fornecedorDeArvoreDeProjetos,
		languageService,
		barraDeStatus,
		vscode.window.createTreeView(
			'builderBridge.projectManager',
			{
				treeDataProvider: fornecedorDeArvoreDeProjetos,
				showCollapseAll: true,
				canSelectMany: true,
				dragAndDropController: arvoreDeProjetosDragAndDrop
			}
		)
	);

	registrarComandosDoProjeto(context, projetoService, radTools, radStudio);
	registrarComandosDeNovosItens(context, projetoService, radTools);
	registrarComandosDaFonte(context, projetoService, radTools);
	registrarComandosAlvos(context, projetoService, radTools);

	const atualizarUI = async (): Promise<void> => {
		const estado = projetoService.current;
		const informacoes = estado.info;
		const existeProjetoExistente = Boolean(estado.projectPath);

		await vscode.commands.executeCommand(
			'setContext',
			'builderBridge.hasProject',
			existeProjetoExistente
		);

		const instalacoesDoRadStudio = informacoes ? radStudio.getInstallations(informacoes) : [];

		await vscode.commands.executeCommand(
			'setContext',
			'builderBridge.hasSingleRadStudio',
			instalacoesDoRadStudio.length === 1
		);

		await vscode.commands.executeCommand(
			'setContext',
			'builderBridge.hasMultipleRadStudios',
			instalacoesDoRadStudio.length > 1
		);

		barraDeStatus.command = 'builder-bridge-br.selectMainProject';

		if (informacoes) {
			const radStudioPadraoDetectado = radStudio.obterInstalacaoPadraoDetectada(informacoes);
			const nomeDoRadStudioPadrao = radStudioPadraoDetectado
				? radStudio.getDisplayName(radStudioPadraoDetectado)
				: undefined;

			barraDeStatus.text =
				`$(project) ${informacoes.project.name} · ` +
				`${informacoes.project.active.platform}/${informacoes.project.active.config}`;
			barraDeStatus.tooltip = new vscode.MarkdownString(
				`**Builder Bridge BR**\n\n` +
				`Projeto principal: \`${informacoes.project.path}\`\n\n` +
				`Target padrão: **${informacoes.project.active.platform}/${informacoes.project.active.config}**\n\n` +
				(radStudioPadraoDetectado && nomeDoRadStudioPadrao
					? `RAD Studio padrão: **${nomeDoRadStudioPadrao}** (RAD Studio ${radStudioPadraoDetectado.version})\n\n`
					: instalacoesDoRadStudio.length > 1
						? 'RAD Studio padrão: **não definido**\n\n'
						: '') +
				`PowerShell: \`${radTools.powerShell.path}\`\n\n` +
				`Clique para trocar o projeto principal.`
			);
		} else if (estado.projectPath) {
			barraDeStatus.text = `$(project) ${estado.projectPath.split(/[\\/]/).pop() ?? 'Projeto'}`;
			barraDeStatus.tooltip =
				'Projeto selecionado, mas as informações ainda não foram carregadas. Clique para trocar.';
		} else {
			barraDeStatus.text = '$(project) Selecionar C++Builder';
			barraDeStatus.tooltip =
				'Nenhum projeto .cbproj principal selecionado. Clique para escolher.';
		}

		barraDeStatus.show();
	};

	context.subscriptions.push(
		projetoService.onDidChange(() => {
			void atualizarUI();
		})
	);

	await atualizarUI();

	// A verificação é deliberadamente assíncrona para não atrasar a abertura da árvore.
	// Nenhuma exclusão é adicionada sem confirmação explícita do usuário.
	void windowsDefenderValidacao.checkAndPrompt();

	try {
		await projetoService.initialize();
	} catch (error) {
		const message = error instanceof Error ? error.message : String(error);
		output.appendLine(`[Inicialização] ${message}`);
	}

	console.log('Builder Bridge BR ativado.');
	console.log(`PowerShell: ${radTools.powerShell.path}`);
	console.log(`rad-tools.ps1: ${radTools.scriptPath}`);
}

export function deactivate(): void {}
