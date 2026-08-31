// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Builder Bridge BR contributors

import * as vscode from 'vscode';

export type ProjectTreeItemKind =
	| 'project'
	| 'groupProject'
	| 'targetsRoot'
	| 'platform'
	| 'config'
	| 'folder'
	| 'unit'
	| 'cpp'
	| 'header'
	| 'hpp'
	| 'pascal'
	| 'dfm';

export class ProjectTreeItem extends vscode.TreeItem {
	public readonly children: ProjectTreeItem[] = [];

	/**
	 * Pai lógico dentro da Tree View. Mantido pelo ProjectTreeProvider para
	 * permitir operações como drag/drop e reveal sem depender de inferência.
	 */
	public parent?: ProjectTreeItem;

	/**
	 * .cbproj proprietário deste nó. Hoje a árvore principal contém um único
	 * projeto, mas este metadado permite que a mesma infraestrutura funcione
	 * corretamente quando um .groupproj possuir vários .cbproj filhos.
	 */
	public ownerProjectPath?: string;

	public constructor(
		public readonly kind: ProjectTreeItemKind,
		label: string,
		collapsibleState: vscode.TreeItemCollapsibleState,
		public readonly filePath?: string,
		public readonly cppPath?: string,
		public readonly headerPath?: string,
		public readonly platform?: string,
		public readonly config?: string,
		public readonly virtualFolderPath?: string,
		public readonly physicalDirectory?: string,
		public readonly virtualFolderId?: string
	) {
		super(label, collapsibleState);
		this.contextValue = `builderBridge.${kind}`;
	}
}
