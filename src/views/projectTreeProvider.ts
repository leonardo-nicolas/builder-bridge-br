// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Builder Bridge BR contributors

import * as fs from 'node:fs';
import * as path from 'node:path';
import * as vscode from 'vscode';
import { formatRadStudioDisplayName } from '../models/CppBuilderVersion';
import { RadProjectFileInfo, RadProjectInfo, RadTargetInfo, RadVirtualFolderInfo } from '../models/projectInfo';
import { ProjectService } from '../services/projectService';
import { ProjectTreeItem } from './projectTreeItem';

export class ProjectTreeProvider implements vscode.TreeDataProvider<ProjectTreeItem>, vscode.Disposable {
	private readonly changeEmitter = new vscode.EventEmitter<ProjectTreeItem | undefined | void>();
	private readonly serviceSubscription: vscode.Disposable;
	private root?: ProjectTreeItem;
	private readonly itemsById = new Map<string, ProjectTreeItem>();

	public readonly onDidChangeTreeData = this.changeEmitter.event;

	public constructor(private readonly projectService: ProjectService) {
		this.serviceSubscription = this.projectService.onDidChange(() => {
			this.rebuild();
		});
		this.rebuild();
	}

	public dispose(): void {
		this.serviceSubscription.dispose();
		this.changeEmitter.dispose();
	}

	public getTreeItem(element: ProjectTreeItem): vscode.TreeItem {
		return element;
	}

	public getParent(element: ProjectTreeItem): ProjectTreeItem | undefined {
		return element.parent;
	}

	public getItemByStableId(id: string): ProjectTreeItem | undefined {
		return this.itemsById.get(id);
	}

	public getChildren(element?: ProjectTreeItem): ProjectTreeItem[] {
		if (!this.root) {
			return [];
		}

		if (!element) {
			return [this.root];
		}

		return element.children;
	}

	public refresh(): void {
		this.rebuild();
	}

	private rebuild(): void {
		const info = this.projectService.current.info;
		this.itemsById.clear();
		this.root = info ? this.buildProjectRoot(info) : undefined;

		if (this.root && info) {
			this.finalizeTree(this.root, undefined, info.project.path);
		}

		this.changeEmitter.fire();
	}

	private buildProjectRoot(info: RadProjectInfo): ProjectTreeItem {
		const root = new ProjectTreeItem(
			'project',
			info.project.name,
			vscode.TreeItemCollapsibleState.Expanded,
			info.project.path
		);

		root.description = `${info.project.active.platform}/${info.project.active.config}`;
		const rad = info.environment?.rad;
		const installations = rad?.installations ?? [];
		const defaultRad = rad?.selected ?? (
			installations.length === 1
				? {
					version: installations[0].version,
					rootDir: installations[0].rootDir,
					cppBuilderVersion: installations[0].cppBuilderVersion
				}
				: undefined
		);
		const defaultRadName = defaultRad
			? formatRadStudioDisplayName(
				defaultRad.version,
				defaultRad.cppBuilderVersion
			)
			: undefined;

		root.tooltip = new vscode.MarkdownString(
			`**${info.project.name}**\n\n` +
			`Projeto: \`${info.project.path}\`\n\n` +
			`Target padrão: **${info.project.active.platform}/${info.project.active.config}**` +
			(defaultRad && defaultRadName
				? `\n\nRAD Studio padrão: **${defaultRadName}** (RAD Studio ${defaultRad.version})\n\n\`${defaultRad.rootDir}\``
				: installations.length > 1
					? '\n\nRAD Studio padrão: **não definido**'
					: '')
		);
		root.iconPath = new vscode.ThemeIcon('project');
		root.command = {
			command: 'builder-bridge-br.openFile',
			title: 'Abrir .cbproj',
			arguments: [root]
		};

		root.children.push(this.buildTargetsRoot(info));

		const leaves = this.buildLeafItems(info);
		const folderMap = new Map<string, ProjectTreeItem>();
		const virtualFolderInfo = new Map<string, RadVirtualFolderInfo>();

		for (const folderInfo of info.files.virtualFolderItems ?? []) {
			virtualFolderInfo.set(folderInfo.path.toLowerCase(), folderInfo);
		}

		const ensureVirtualFolder = (virtualFolder: string): ProjectTreeItem => {
			const segments = virtualFolder
				.split(/[\\/]+/)
				.map(segment => segment.trim())
				.filter(segment => segment.length > 0);

			let parent = root;
			let currentPath = '';

			for (const segment of segments) {
				currentPath = currentPath.length === 0
					? segment
					: `${currentPath}\\${segment}`;

				let folder = folderMap.get(currentPath.toLowerCase());

				if (!folder) {
					const metadata = virtualFolderInfo.get(currentPath.toLowerCase());
					folder = new ProjectTreeItem(
						'folder',
						segment,
						vscode.TreeItemCollapsibleState.Expanded,
						undefined,
						undefined,
						undefined,
						undefined,
						undefined,
						currentPath,
						metadata?.physicalExists ? metadata.physicalPath ?? undefined : undefined,
						metadata?.id
					);
					folder.iconPath = new vscode.ThemeIcon('folder');
					if (metadata?.physicalExists && metadata.physicalPath) {
						folder.resourceUri = vscode.Uri.file(metadata.physicalPath);
					}
					folder.tooltip = new vscode.MarkdownString(
						`**Virtual Folder:** \`${currentPath}\`` +
						(metadata?.physicalExists && metadata.physicalPath
							? `\n\nPasta física: \`${metadata.physicalPath}\``
							: '\n\n*Sem pasta física correspondente.*')
					);
					folderMap.set(currentPath.toLowerCase(), folder);
					parent.children.push(folder);
				}

				parent = folder;
			}

			return parent;
		};

		for (const folderInfo of [...(info.files.virtualFolderItems ?? [])].sort((a, b) => {
			const depthA = a.path.split(/[\\/]+/).length;
			const depthB = b.path.split(/[\\/]+/).length;
			return depthA - depthB || a.path.localeCompare(b.path, 'pt-BR', { sensitivity: 'base' });
		})) {
			ensureVirtualFolder(folderInfo.path);
		}

		for (const leaf of leaves) {
			if (!leaf.virtualFolder) {
				root.children.push(leaf.item);
				continue;
			}

			ensureVirtualFolder(leaf.virtualFolder).children.push(leaf.item);
		}

		this.sortRecursively(root);
		return root;
	}

	private buildTargetsRoot(info: RadProjectInfo): ProjectTreeItem {
		const targetsRoot = new ProjectTreeItem(
			'targetsRoot',
			'Configurações de Build',
			vscode.TreeItemCollapsibleState.Expanded
		);
		targetsRoot.iconPath = new vscode.ThemeIcon('tools');
		targetsRoot.tooltip =
			'Platforms e Configs cadastradas no .cbproj. O marcador “padrão” representa a combinação ativa gravada no projeto.';

		const grouped = new Map<string, RadTargetInfo[]>();

		for (const target of info.targets) {
			const key = target.platform.toLowerCase();
			const current = grouped.get(key) ?? [];
			current.push(target);
			grouped.set(key, current);
		}

		for (const targets of [...grouped.values()].sort((a, b) =>
			a[0].platform.localeCompare(b[0].platform, 'pt-BR', { sensitivity: 'base' })
		)) {
			const platformName = targets[0].platform;
			const platformIsActive = platformName.toLowerCase() === info.project.active.platform.toLowerCase();
			const platformItem = new ProjectTreeItem(
				'platform',
				platformName,
				platformIsActive
					? vscode.TreeItemCollapsibleState.Expanded
					: vscode.TreeItemCollapsibleState.Collapsed,
				undefined,
				undefined,
				undefined,
				platformName
			);

			platformItem.iconPath = new vscode.ThemeIcon('device-desktop');
			platformItem.description = platformIsActive ? 'padrão' : undefined;
			platformItem.tooltip = platformIsActive
				? `${platformName} é a Platform padrão atual do .cbproj.`
				: `Platform ${platformName}`;

			for (const target of targets.sort((a, b) =>
				a.config.localeCompare(b.config, 'pt-BR', { sensitivity: 'base' })
			)) {
				const isDefault = target.active;
				const configItem = new ProjectTreeItem(
					'config',
					target.config,
					vscode.TreeItemCollapsibleState.None,
					undefined,
					undefined,
					undefined,
					target.platform,
					target.config
				);

				configItem.description = [
					isDefault ? 'padrão' : '',
					target.compiler.name,
					target.debug.debuggable ? target.debug.symbolFormat : ''
				].filter(Boolean).join(' · ');

				configItem.iconPath = isDefault
					? new vscode.ThemeIcon('check', new vscode.ThemeColor('testing.iconPassed'))
					: target.debug.debuggable
						? new vscode.ThemeIcon('debug-alt')
						: new vscode.ThemeIcon('symbol-configuration');

				configItem.tooltip = new vscode.MarkdownString(
					`**${target.platform}/${target.config}**\n\n` +
					`Compilador: **${target.compiler.name}**\n\n` +
					`Depurável: **${target.debug.debuggable ? 'Sim' : 'Não'}**\n\n` +
					`Símbolos: **${target.debug.symbolFormat}**` +
					(target.output.directory ? `\n\nOutput: \`${target.output.directory}\`` : '') +
					(isDefault ? '\n\n✅ **Target padrão atual**' : '')
				);

				platformItem.children.push(configItem);
			}

			targetsRoot.children.push(platformItem);
		}

		return targetsRoot;
	}

	private buildLeafItems(info: RadProjectInfo): Array<{
		item: ProjectTreeItem;
		virtualFolder?: string;
	}> {
		const items = this.deduplicateItems(info.files.items);
		const result: Array<{ item: ProjectTreeItem; virtualFolder?: string }> = [];
		const pairedHeaders = new Set<string>();
		const virtualFolderIds = new Map<string, string>();

		for (const folder of info.files.virtualFolderItems ?? []) {
			virtualFolderIds.set(folder.path.toLowerCase(), folder.id);
		}

		for (const item of items) {
			if (item.extension.toLowerCase() !== '.cpp') {
				continue;
			}

			const header = this.findHeaderForCpp(item, items, info.project.directory);

			if (!header) {
				continue;
			}

			pairedHeaders.add(this.normalizePath(header.path));

			const unitName = path.basename(item.include, path.extname(item.include));
			const unitVirtualFolder = item.virtualFolder ?? header.item?.virtualFolder ?? undefined;
			const unit = new ProjectTreeItem(
				'unit',
				unitName,
				vscode.TreeItemCollapsibleState.None,
				item.physicalPath ?? undefined,
				item.physicalPath ?? undefined,
				header.path,
				undefined,
				undefined,
				unitVirtualFolder,
				undefined,
				unitVirtualFolder ? virtualFolderIds.get(unitVirtualFolder.toLowerCase()) : undefined
			);

			unit.description = item.inBuild ? 'Unit C++' : 'Unit C++ · fora do build';
			unit.iconPath = new vscode.ThemeIcon('files');
			if (item.physicalPath) {
				unit.resourceUri = vscode.Uri.file(item.physicalPath);
			}
			unit.tooltip = new vscode.MarkdownString(
				`**Unit C++**\n\n` +
				`CPP: \`${item.physicalPath ?? item.include}\`\n\n` +
				`Header: \`${header.path}\`` +
				(item.inBuild ? '' : '\n\n**Fora do build**')
			);
			unit.command = {
				command: 'builder-bridge-br.openUnitCpp',
				title: 'Abrir CPP',
				arguments: [unit]
			};

			result.push({
				item: unit,
				virtualFolder: unitVirtualFolder
			});
		}

		for (const item of items) {
			const extension = item.extension.toLowerCase();
			const physicalPath = item.physicalPath ?? undefined;

			if (!physicalPath || extension === '.dfm') {
				continue;
			}

			if (
				(extension === '.h' || extension === '.hpp') &&
				pairedHeaders.has(this.normalizePath(physicalPath))
			) {
				continue;
			}

			if (extension === '.cpp' && this.cppAlreadyRepresentedByUnit(physicalPath, result)) {
				continue;
			}

			let kind: 'cpp' | 'header' | 'hpp' | 'pascal' | undefined;

			switch (extension) {
				case '.cpp': kind = 'cpp'; break;
				case '.h': kind = 'header'; break;
				case '.hpp': kind = 'hpp'; break;
				case '.pas': kind = 'pascal'; break;
				default: continue;
			}

			const itemVirtualFolder = item.virtualFolder ?? undefined;
			const treeItem = new ProjectTreeItem(
				kind,
				path.basename(item.include),
				vscode.TreeItemCollapsibleState.None,
				physicalPath,
				undefined,
				undefined,
				undefined,
				undefined,
				itemVirtualFolder,
				undefined,
				itemVirtualFolder ? virtualFolderIds.get(itemVirtualFolder.toLowerCase()) : undefined
			);

			treeItem.resourceUri = vscode.Uri.file(physicalPath);
			treeItem.description = item.inBuild ? undefined : 'fora do build';
			treeItem.tooltip = new vscode.MarkdownString(
				`\`${physicalPath}\`` +
				(item.inBuild ? '' : '\n\n**Fora do build**')
			);
			treeItem.command = {
				command: 'builder-bridge-br.openFile',
				title: 'Abrir arquivo',
				arguments: [treeItem]
			};

			result.push({
				item: treeItem,
				virtualFolder: itemVirtualFolder
			});
		}

		return result;
	}

	private findHeaderForCpp(
		cpp: RadProjectFileInfo,
		items: RadProjectFileInfo[],
		projectDirectory: string
	): { path: string; item?: RadProjectFileInfo } | undefined {
		const dependent = cpp.dependentOn?.trim();

		if (!dependent) {
			return undefined;
		}

		const extension = path.extname(dependent).toLowerCase();

		if (extension !== '.h' && extension !== '.hpp') {
			return undefined;
		}

		const dependentBase = path.basename(dependent).toLowerCase();
		const explicit = items.find(candidate => {
			if (candidate.extension !== '.h' && candidate.extension !== '.hpp') {
				return false;
			}

			return path.basename(candidate.include).toLowerCase() === dependentBase;
		});

		if (explicit?.physicalPath) {
			return { path: explicit.physicalPath, item: explicit };
		}

		if (path.isAbsolute(dependent)) {
			return { path: dependent };
		}

		if (cpp.physicalPath) {
			const besideCpp = path.resolve(path.dirname(cpp.physicalPath), dependent);

			if (fs.existsSync(besideCpp)) {
				return { path: besideCpp };
			}
		}

		return { path: path.resolve(projectDirectory, dependent) };
	}

	private deduplicateItems(items: RadProjectFileInfo[]): RadProjectFileInfo[] {
		const map = new Map<string, RadProjectFileInfo>();

		for (const item of items) {
			const key = item.physicalPath
				? this.normalizePath(item.physicalPath)
				: item.include.toLowerCase();
			const current = map.get(key);

			if (!current || (!current.inBuild && item.inBuild)) {
				map.set(key, item);
			}
		}

		return [...map.values()];
	}

	private cppAlreadyRepresentedByUnit(
		physicalPath: string,
		items: Array<{ item: ProjectTreeItem }>
	): boolean {
		const normalized = this.normalizePath(physicalPath);

		return items.some(entry =>
			entry.item.kind === 'unit' &&
			entry.item.cppPath !== undefined &&
			this.normalizePath(entry.item.cppPath) === normalized
		);
	}

	private normalizePath(value: string): string {
		return path.normalize(value).toLowerCase();
	}

	private finalizeTree(
		item: ProjectTreeItem,
		parent: ProjectTreeItem | undefined,
		ownerProjectPath: string
	): void {
		item.parent = parent;
		item.ownerProjectPath = ownerProjectPath;

		const stableId = this.getStableTreeItemId(item);
		item.id = stableId;
		this.itemsById.set(stableId, item);

		for (const child of item.children) {
			this.finalizeTree(child, item, ownerProjectPath);
		}
	}

	private getStableTreeItemId(item: ProjectTreeItem): string {
		const normalize = (value: string | undefined): string =>
			(value ?? '').replace(/\\/g, '/').toLowerCase();

		switch (item.kind) {
			case 'project':
			case 'groupProject':
				return `${item.kind}:${normalize(item.filePath)}`;
			case 'targetsRoot':
				return 'targets-root';
			case 'platform':
				return `platform:${normalize(item.platform)}`;
			case 'config':
				return `config:${normalize(item.platform)}:${normalize(item.config)}`;
			case 'folder':
				return `folder:${normalize(item.virtualFolderId ?? item.virtualFolderPath)}`;
			case 'unit':
				return `unit:${normalize(item.cppPath ?? item.filePath)}`;
			default:
				return `${item.kind}:${normalize(item.filePath ?? item.cppPath)}`;
		}
	}

	private sortRecursively(node: ProjectTreeItem): void {
		node.children.sort((a, b) => {
			const rank = (item: ProjectTreeItem): number => {
				switch (item.kind) {
					case 'targetsRoot': return 0;
					case 'platform': return 1;
					case 'config': return 2;
					case 'folder': return 3;
					default: return 4;
				}
			};

			const rankDiff = rank(a) - rank(b);
			if (rankDiff !== 0) {
				return rankDiff;
			}

			return String(a.label).localeCompare(
				String(b.label),
				'pt-BR',
				{ sensitivity: 'base' }
			);
		});

		for (const child of node.children) {
			this.sortRecursively(child);
		}
	}
}
