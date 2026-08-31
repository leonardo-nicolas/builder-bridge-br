// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Builder Bridge BR contributors

import * as fs from 'node:fs/promises';
import * as path from 'node:path';
import * as vscode from 'vscode';

export interface PowerShellExecutable {
	path: string;
	kind: 'pwsh' | 'windows-powershell';
}

async function exists(filePath: string): Promise<boolean> {
	try {
		const stat = await fs.stat(filePath);
		return stat.isFile();
	} catch {
		return false;
	}
}

function pathCandidates(executable: string): string[] {
	const values = (process.env.PATH ?? '')
		.split(path.delimiter)
		.map(value => value.trim().replace(/^"|"$/g, ''))
		.filter(value => value.length > 0);

	return values.map(directory => path.join(directory, executable));
}

async function firstExisting(candidates: string[]): Promise<string | undefined> {
	const seen = new Set<string>();

	for (const candidate of candidates) {
		const normalized = path.normalize(candidate);
		const key = normalized.toLowerCase();

		if (seen.has(key)) {
			continue;
		}

		seen.add(key);

		if (await exists(normalized)) {
			return normalized;
		}
	}

	return undefined;
}

export async function resolvePowerShellExecutable(
	output: vscode.OutputChannel
): Promise<PowerShellExecutable> {
	const programFiles = process.env.ProgramFiles;
	const localAppData = process.env.LOCALAPPDATA;
	const systemRoot = process.env.SystemRoot ?? process.env.WINDIR ?? 'C:\\Windows';

	const pwshCandidates = [
		...pathCandidates('pwsh.exe'),
		programFiles ? path.join(programFiles, 'PowerShell', '7', 'pwsh.exe') : '',
		localAppData ? path.join(localAppData, 'Microsoft', 'WindowsApps', 'pwsh.exe') : ''
	].filter(value => value.length > 0);

	const pwshPath = await firstExisting(pwshCandidates);

	if (pwshPath) {
		output.appendLine(`[PowerShell] PowerShell 7+ detectado: ${pwshPath}`);
		return {
			path: pwshPath,
			kind: 'pwsh'
		};
	}

	const legacyCandidates = [
		path.join(
			systemRoot,
			'System32',
			'WindowsPowerShell',
			'v1.0',
			'powershell.exe'
		),
		...pathCandidates('powershell.exe')
	];

	const legacyPath = await firstExisting(legacyCandidates);

	if (legacyPath) {
		output.appendLine(
			`[PowerShell] pwsh.exe não encontrado. Usando Windows PowerShell legado: ${legacyPath}`
		);
		return {
			path: legacyPath,
			kind: 'windows-powershell'
		};
	}

	throw new Error(
		'Builder Bridge BR: não foi encontrado PowerShell 7+ (pwsh.exe) nem Windows PowerShell legado (powershell.exe).'
	);
}
