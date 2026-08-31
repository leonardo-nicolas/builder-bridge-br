// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Builder Bridge BR contributors

import * as vscode from 'vscode';
import { ProjectService } from '../services/projectService';
import { RadToolsService } from '../services/radToolsService';
import { ProjectTreeItem, ProjectTreeItemKind } from './projectTreeItem';
import { ProjectTreeProvider } from './projectTreeProvider';

const viewId = 'builderBridge.projectManager';
const treeMime = `application/vnd.code.tree.${viewId.toLowerCase()}`;
const payloadMime = 'application/vnd.builder-bridge-br.project-items+json';
const uriListMime = 'text/uri-list';

const movableKinds = new Set<ProjectTreeItemKind>([
	'folder',
	'unit',
	'cpp',
	'header',
	'hpp',
	'pascal'
]);

interface DraggedProjectItem {
	id?: string;
	kind: ProjectTreeItemKind;
	ownerProjectPath?: string;
	filePath?: string;
	cppPath?: string;
	virtualFolderPath?: string;
	virtualFolderId?: string;
}

export class ProjectTreeDragAndDropController
	implements vscode.TreeDragAndDropController<ProjectTreeItem> {

	/**
	 * O MIME da própria Tree View é adicionado automaticamente pelo VS Code,
	 * mas também precisa constar em dropMimeTypes para que drops internos sejam
	 * aceitos. O payloadMime é nosso canal estável: nele trafegam somente dados
	 * serializáveis, sem depender da identidade/prototype do objeto TreeItem.
	 */
	public readonly dropMimeTypes = [treeMime, payloadMime, uriListMime];
	public readonly dragMimeTypes = [payloadMime, uriListMime];

	public constructor(
		private readonly projectService: ProjectService,
		private readonly radTools: RadToolsService,
		private readonly treeProvider: ProjectTreeProvider
	) {}

	public async handleDrag(
		source: readonly ProjectTreeItem[],
		dataTransfer: vscode.DataTransfer,
		token: vscode.CancellationToken
	): Promise<void> {
		if (token.isCancellationRequested) {
			return;
		}

		const movable = source.filter(item => movableKinds.has(item.kind));

		this.radTools.log(
			`[DnD] handleDrag: ${source.length} item(ns), ${movable.length} movível(is).`
		);

		if (movable.length === 0) {
			return;
		}

		const payload: DraggedProjectItem[] = movable.map(item => ({
			id: item.id,
			kind: item.kind,
			ownerProjectPath: item.ownerProjectPath,
			filePath: item.filePath,
			cppPath: item.cppPath,
			virtualFolderPath: item.virtualFolderPath,
			virtualFolderId: item.virtualFolderId
		}));

		dataTransfer.set(
			payloadMime,
			new vscode.DataTransferItem(JSON.stringify(payload))
		);

		const uris = movable
			.map(item => item.cppPath ?? item.filePath ?? item.physicalDirectory)
			.filter((value): value is string => Boolean(value))
			.map(value => vscode.Uri.file(value).toString());

		if (uris.length > 0) {
			dataTransfer.set(
				uriListMime,
				new vscode.DataTransferItem(uris.join('\r\n'))
			);
		}
	}

	public async handleDrop(
		target: ProjectTreeItem | undefined,
		dataTransfer: vscode.DataTransfer,
		token: vscode.CancellationToken
	): Promise<void> {
		if (token.isCancellationRequested) {
			return;
		}

		const mimeTypes: string[] = [];
		dataTransfer.forEach((_item, mimeType) => mimeTypes.push(mimeType));
		this.radTools.log(
			`[DnD] handleDrop: destino=${target?.kind ?? 'raiz da View'}; MIME=[${mimeTypes.join(', ')}]`
		);

		if (target && target.kind !== 'project' && target.kind !== 'folder') {
			vscode.window.showInformationMessage(
				'Builder Bridge BR: solte o item sobre uma pasta virtual ou sobre a raiz do .cbproj.'
			);
			return;
		}

		const sourceItems = this.filterIndependentSources(
			await this.readDraggedItems(dataTransfer)
		);

		this.radTools.log(
			`[DnD] Drop interno reconhecido: ${sourceItems.length} item(ns).`
		);

		if (sourceItems.length === 0) {
			return;
		}

		const state = this.projectService.current;
		if (!state.workspaceFolder) {
			vscode.window.showErrorMessage(
				'Builder Bridge BR: nenhum Workspace está disponível.'
			);
			return;
		}

		/*
		 * Escopo do .cbproj:
		 * - em projeto simples, todos os itens pertencem ao cbproj aberto;
		 * - quando houver groupproj, cada nó carrega ownerProjectPath e o DnD
		 *   altera SOMENTE o cbproj proprietário daquela pasta/item.
		 *
		 * Mover virtualmente entre cbproj diferentes não é permitido: GUID de
		 * VFOLDER e membership de item pertencem a documentos XML distintos.
		 */
		const sourceProjects = new Set(
			sourceItems
				.map(item => item.ownerProjectPath ?? state.projectPath)
				.filter((value): value is string => Boolean(value))
				.map(value => value.toLowerCase())
		);

		if (sourceProjects.size !== 1) {
			vscode.window.showErrorMessage(
				'Builder Bridge BR: mova itens de apenas um .cbproj por operação.'
			);
			return;
		}

		const sourceProjectPath =
			sourceItems[0].ownerProjectPath ?? state.projectPath;

		const destinationProjectPath =
			target?.ownerProjectPath ?? sourceProjectPath ?? state.projectPath;

		if (!sourceProjectPath || !destinationProjectPath) {
			vscode.window.showErrorMessage(
				'Builder Bridge BR: não foi possível determinar o .cbproj proprietário do item.'
			);
			return;
		}

		if (
			sourceProjectPath.localeCompare(
				destinationProjectPath,
				undefined,
				{ sensitivity: 'base' }
			) !== 0
		) {
			vscode.window.showErrorMessage(
				'Builder Bridge BR: o Drag & Drop virtual só pode ocorrer dentro do mesmo .cbproj.'
			);
			return;
		}

		const destinationPath = target?.kind === 'folder'
			? target.virtualFolderPath
			: undefined;

		for (const source of sourceItems.filter(item => item.kind === 'folder')) {
			if (
				destinationPath &&
				source.virtualFolderPath &&
				(
					destinationPath.localeCompare(
						source.virtualFolderPath,
						undefined,
						{ sensitivity: 'base' }
					) === 0 ||
					destinationPath.toLowerCase().startsWith(
						source.virtualFolderPath.toLowerCase() + '\\'
					)
				)
			) {
				vscode.window.showErrorMessage(
					`Builder Bridge BR: não é possível mover '${source.virtualFolderPath}' para dentro dela mesma ou de uma subpasta.`
				);
				return;
			}
		}

		const args: string[] = [
			'--project',
			destinationProjectPath
		];

		for (const source of sourceItems) {
			if (source.kind === 'folder') {
				const folderReference =
					source.virtualFolderId ?? source.virtualFolderPath;

				if (folderReference) {
					args.push('--move-virtual-folder', folderReference);
				}
				continue;
			}

			const itemReference = source.cppPath ?? source.filePath;
			if (itemReference) {
				args.push('--move-project-item', itemReference);
			}
		}

		if (target?.kind === 'folder') {
			const destinationReference =
				target.virtualFolderId ?? target.virtualFolderPath;

			if (!destinationReference) {
				return;
			}

			args.push('--to-virtual-folder', destinationReference);
		} else {
			args.push('--to-project-root');
		}

		this.radTools.log(
			`[DnD] cbproj afetado: ${destinationProjectPath}`
		);

		try {
			const moveResult = await vscode.window.withProgress(
				{
					location: vscode.ProgressLocation.Notification,
					title: 'Builder Bridge BR',
					cancellable: false
				},
				async progress => {
					progress.report({
						message: target?.kind === 'folder'
							? `Movendo para ${target.virtualFolderPath}...`
							: 'Movendo para a raiz do projeto...'
					});

					return this.radTools.run(
						state.workspaceFolder!,
						args
					);
				}
			);

			/*
			 * Hoje ProjectService representa um cbproj. Quando a árvore de
			 * groupproj estiver ativa, o refresh deverá reler apenas o child
			 * correspondente. O backend acima já está corretamente escopado ao
			 * destinationProjectPath.
			 */
			await this.projectService.refresh();

			if (
				moveResult.stdout.includes(
					'Movimentação virtual concluída com sucesso no cbproj.'
				)
			) {
				vscode.window.showInformationMessage(
					'Builder Bridge BR: movimentação concluída com sucesso. Se este mesmo projeto estiver aberto no RAD Studio, feche-o e abra-o novamente para o Project Manager refletir a alteração.'
				);
			}
		} catch (error) {
			const message = error instanceof Error ? error.message : String(error);
			const firstLine = message.split(/\r?\n/, 1)[0].trim();

			const action = await vscode.window.showErrorMessage(
				`Builder Bridge BR: ${firstLine}`,
				'Abrir Saída'
			);

			if (action === 'Abrir Saída') {
				this.radTools.showOutput(false);
			}
		}
	}

	private async readDraggedItems(
		dataTransfer: vscode.DataTransfer
	): Promise<DraggedProjectItem[]> {
		/*
		 * 1) Nosso MIME próprio é o caminho preferencial. Ele é serializado em
		 * JSON e não depende de instanceof/prototype do TreeItem.
		 */
		const custom = dataTransfer.get(payloadMime);
		if (custom) {
			try {
				const raw = await custom.asString();
				const parsed = JSON.parse(raw) as DraggedProjectItem[];

				if (Array.isArray(parsed)) {
					return parsed.filter(item => movableKinds.has(item.kind));
				}
			} catch (error) {
				this.radTools.log(
					`[DnD] Falha ao ler payload próprio: ${error instanceof Error ? error.message : String(error)}`
				);
			}
		}

		/*
		 * 2) Fallback para o MIME automático da Tree View. VS Code representa
		 * os itens com handles. Como nossos TreeItems possuem IDs estáveis,
		 * handles do tipo "1/<id>" podem ser resolvidos novamente no provider.
		 */
		const builtIn = dataTransfer.get(treeMime);
		if (!builtIn) {
			return [];
		}

		try {
			const raw = await builtIn.asString();
			const parsed = JSON.parse(raw) as {
				id?: string;
				itemHandles?: string[];
			};

			const resolved: DraggedProjectItem[] = [];

			for (const handle of parsed.itemHandles ?? []) {
				const stableId = handle.startsWith('1/')
					? handle.slice(2)
					: undefined;

				if (!stableId) {
					continue;
				}

				const item = this.treeProvider.getItemByStableId(stableId);
				if (!item || !movableKinds.has(item.kind)) {
					continue;
				}

				resolved.push({
					id: item.id,
					kind: item.kind,
					ownerProjectPath: item.ownerProjectPath,
					filePath: item.filePath,
					cppPath: item.cppPath,
					virtualFolderPath: item.virtualFolderPath,
					virtualFolderId: item.virtualFolderId
				});
			}

			return resolved;
		} catch (error) {
			this.radTools.log(
				`[DnD] Falha ao ler MIME automático da árvore: ${error instanceof Error ? error.message : String(error)}`
			);
			return [];
		}
	}

	private filterIndependentSources(
		sources: DraggedProjectItem[]
	): DraggedProjectItem[] {
		const folderSources = sources.filter(
			item => item.kind === 'folder' && item.virtualFolderPath
		);

		const topFolders = folderSources.filter(folder => {
			const folderPath = folder.virtualFolderPath!.toLowerCase();

			return !folderSources.some(other => {
				if (other === folder || !other.virtualFolderPath) {
					return false;
				}

				return folderPath.startsWith(
					other.virtualFolderPath.toLowerCase() + '\\'
				);
			});
		});

		const topFolderPaths = topFolders.map(
			folder => folder.virtualFolderPath!.toLowerCase()
		);

		const otherItems = sources.filter(item => {
			if (item.kind === 'folder') {
				return false;
			}

			if (!item.virtualFolderPath) {
				return true;
			}

			const currentPath = item.virtualFolderPath.toLowerCase();

			return !topFolderPaths.some(folderPath =>
				currentPath === folderPath ||
				currentPath.startsWith(folderPath + '\\')
			);
		});

		return [...topFolders, ...otherItems];
	}
}
