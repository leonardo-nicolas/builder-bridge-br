// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Builder Bridge BR contributors

import { VersaoCppBuilder } from './CppBuilderVersion';

export interface RadCompilerInfo {
	name: string;
	executable?: string | null;
	source?: string | null;
}

export interface RadDebugInfo {
	debuggable: boolean;
	symbolFormat: string;
	backendHint?: string | null;
	properties?: Record<string, string | null>;
}

export interface RadSymbolInfo {
	path?: string | null;
	exists?: boolean;
	embeddedOrToolchainManaged?: boolean;
}

export interface RadOutputInfo {
	finalOutputDirRaw?: string | null;
	directory?: string | null;
	directoryExists?: boolean;
	executable?: string | null;
	executableExists?: boolean;
	symbols?: RadSymbolInfo;
}

export interface RadTargetInfo {
	platform: string;
	config: string;
	active: boolean;
	compiler: RadCompilerInfo;
	debug: RadDebugInfo;
	output: RadOutputInfo;
}

export interface RadProjectFileInfo {
	itemType: string;
	include: string;
	physicalPath?: string | null;
	exists: boolean;
	extension: string;
	inBuild: boolean;
	dependentOn?: string | null;
	virtualFolder?: string | null;
}

export interface RadVirtualFolderInfo {
	path: string;
	name: string;
	id: string;
	physicalPath?: string | null;
	physicalExists?: boolean;
}

export interface RadProjectFilesInfo {
	cpp: number;
	headers: number;
	pascal: number;
	dfm: number;
	virtualFolders: number;
	virtualFolderItems?: RadVirtualFolderInfo[];
	items: RadProjectFileInfo[];
}

export interface RadInstallationInfo {
	version: string;
	rootDir: string;
	hasIde?: boolean;
	discoverySource?: string | null;
	selected?: boolean;
	cppBuilderVersion?: VersaoCppBuilder | null;
}

export interface RadEnvironmentInfo {
	dotEnv?: {
		path?: string | null;
		directory?: string | null;
	} | null;
	rad?: {
		selectionRequired: boolean;
		selectionSource?: string | null;
		selected?: {
			version: string;
			rootDir: string;
			rsVars?: string | null;
			bdsExe?: string | null;
			cppBuilderVersion?: VersaoCppBuilder | null;
		} | null;
		installations: RadInstallationInfo[];
	};
	toolchain?: Record<string, string> | null;
}

export interface RadProjectInfo {
	schemaVersion: number;
	command: string;
	ok: true;
	project: {
		path: string;
		directory: string;
		name: string;
		guid?: string | null;
		projectVersion?: string | null;
		frameworkType?: string | null;
		appType?: string | null;
		mainSource?: string | null;
		active: {
			platform: string;
			config: string;
		};
	};
	environment?: RadEnvironmentInfo;
	targets: RadTargetInfo[];
	activeTarget?: RadTargetInfo | null;
	files: RadProjectFilesInfo;
	cppEnvironment?: Record<string, unknown>;
}

export interface RadProjectError {
	schemaVersion: number;
	ok: false;
	error: {
		message: string;
		type?: string;
	};
}
