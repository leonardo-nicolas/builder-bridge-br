// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Builder Bridge BR contributors

import * as fs from 'node:fs/promises';
import * as path from 'node:path';
import { spawn } from 'node:child_process';
import * as vscode from 'vscode';
import { formatRadStudioDisplayName, formatRadStudioVersionDescription } from '../models/CppBuilderVersion';
import { RadInstallationInfo, RadProjectInfo } from '../models/projectInfo';
import { ProjectService } from './projectService';

export class RadStudioService {
	public constructor(
		private readonly projectService: ProjectService,
		private readonly output: vscode.OutputChannel
	) {}

	public getDisplayName(installation: RadInstallationInfo): string {
		return formatRadStudioDisplayName(
			installation.version,
			installation.cppBuilderVersion
		);
	}

	public getInstallations(info: RadProjectInfo): RadInstallationInfo[] {
		return (info.environment?.rad?.installations ?? [])
			.filter(installation => installation.hasIde !== false);
	}

	public obterInstalacaoPadraoDetectada(info: RadProjectInfo): RadInstallationInfo | undefined {
		const rad = info.environment?.rad;
		const installations = rad?.installations ?? [];

		if (rad?.selected?.rootDir) {
			const selectedRoot = path.normalize(rad.selected.rootDir).toLowerCase();
			const selected = installations.find(installation =>
				path.normalize(installation.rootDir).toLowerCase() === selectedRoot
			);

			if (selected) {
				return selected;
			}

			return {
				version: rad.selected.version,
				rootDir: rad.selected.rootDir,
				hasIde: Boolean(rad.selected.bdsExe),
				selected: true,
				cppBuilderVersion: rad.selected.cppBuilderVersion
			};
		}

		const marked = installations.find(installation => installation.selected);
		if (marked) {
			return marked;
		}

		return installations.length === 1 ? installations[0] : undefined;
	}

	public async openSingle(
		info: RadProjectInfo,
		documentPath: string
	): Promise<void> {
		const installations = this.getInstallations(info);

		if (installations.length !== 1) {
			throw new Error(
				`Era esperada exatamente uma instalação do RAD Studio, mas foram encontradas ${installations.length}.`
			);
		}

		await this.openWithInstallation(installations[0], documentPath);
	}

	public async openDefault(
		info: RadProjectInfo,
		documentPath: string
	): Promise<void> {
		let installation = this.obterInstalacaoPadraoDetectada(info);

		if (!installation) {
			const installations = this.getInstallations(info);

			if (installations.length === 0) {
				throw new Error('Nenhuma instalação do RAD Studio foi encontrada.');
			}

			const selected = await this.pickInstallation(
				installations,
				'Builder Bridge BR — RAD Studio padrão',
				'Selecione a versão que será o RAD Studio padrão deste Workspace'
			);

			if (!selected) {
				return;
			}

			const action = await vscode.window.showInformationMessage(
				`Definir ${this.getDisplayName(selected)} como padrão deste Workspace e abrir o projeto?`,
				{ modal: true },
				'Definir e abrir'
			);

			if (action !== 'Definir e abrir') {
				return;
			}

			await this.projectService.setDefaultRadStudio(selected.rootDir);
			installation = selected;
		}

		await this.openWithInstallation(installation, documentPath);
	}

	public async openOther(
		info: RadProjectInfo,
		documentPath: string
	): Promise<void> {
		const installations = this.getInstallations(info);

		if (installations.length < 2) {
			throw new Error(
				'É necessário ter mais de uma versão do RAD Studio instalada para usar esta opção.'
			);
		}

		const defaultInstallation = this.obterInstalacaoPadraoDetectada(info);
		const defaultRoot = defaultInstallation
			? path.normalize(defaultInstallation.rootDir).toLowerCase()
			: undefined;

		const alternatives = defaultRoot
			? installations.filter(installation =>
				path.normalize(installation.rootDir).toLowerCase() !== defaultRoot
			)
			: installations;

		const selected = await this.pickInstallation(
			alternatives,
			'Builder Bridge BR — Abrir com outra versão do RAD Studio',
			'Selecione a versão do RAD Studio para esta abertura'
		);

		if (!selected) {
			return;
		}

		await this.openWithInstallation(selected, documentPath);
	}

	private async pickInstallation(
		installations: RadInstallationInfo[],
		title: string,
		placeHolder: string
	): Promise<RadInstallationInfo | undefined> {
		const selected = await vscode.window.showQuickPick(
			installations.map(installation => ({
				label: this.getDisplayName(installation),
				description: formatRadStudioVersionDescription(
					installation.version,
					installation.cppBuilderVersion,
					Boolean(installation.selected)
				),
				detail: installation.rootDir,
				installation
			})),
			{
				title,
				placeHolder
			}
		);

		return selected?.installation;
	}

	private async openWithInstallation(
		installation: RadInstallationInfo,
		documentPath: string
	): Promise<void> {
		const bdsPath = path.join(
			installation.rootDir,
			'bin',
			'bds.exe'
		);

		try {
			const stat = await fs.stat(bdsPath);
			if (!stat.isFile()) {
				throw new Error();
			}
		} catch {
			throw new Error(
				`bds.exe não foi encontrado para ${this.getDisplayName(installation)}: ${bdsPath}`
			);
		}

		try {
			const stat = await fs.stat(documentPath);
			if (!stat.isFile()) {
				throw new Error();
			}
		} catch {
			throw new Error(`O arquivo a abrir não existe: ${documentPath}`);
		}

		const displayName = this.getDisplayName(installation);

		this.output.appendLine(
			`[RAD Studio] Abrindo ${documentPath} com ${displayName} (RAD Studio ${installation.version}): ${bdsPath}`
		);

		const child = spawn(
			bdsPath,
			['-pCBuilder', documentPath],
			{
				cwd: path.dirname(documentPath),
				detached: true,
				stdio: 'ignore',
				windowsHide: false
			}
		);

		child.unref();

		vscode.window.showInformationMessage(
			`Builder Bridge BR: abrindo ${path.basename(documentPath)} com ${displayName}.`
		);
	}
}
