// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Builder Bridge BR contributors

import { execFile } from 'node:child_process';
import { createHash } from 'node:crypto';
import * as fs from 'node:fs/promises';
import * as path from 'node:path';
import { promisify } from 'node:util';
import * as vscode from 'vscode';
import { PowerShellExecutable } from './powerShellService';

const execFileAsync = promisify(execFile);

interface ExecFileError extends Error {
	code?: number | string;
	stdout?: string;
	stderr?: string;
}

type DefenderExclusionState = 'excluded' | 'not-excluded' | 'unavailable' | 'unknown';

function quotePowerShellSingle(value: string): string {
	return `'${value.replace(/'/g, "''")}'`;
}

function encodePowerShellCommand(command: string): string {
	return Buffer.from(command, 'utf16le').toString('base64');
}

export class WindowsDefenderService {
	private readonly windowsPowerShellPath: string;

	public constructor(
		private readonly output: vscode.OutputChannel,
		private readonly powerShell: PowerShellExecutable,
		private readonly radToolsPath: string
	) {
		const systemRoot = process.env.SystemRoot ?? process.env.WINDIR ?? 'C:\\Windows';
		this.windowsPowerShellPath = path.join(
			systemRoot,
			'System32',
			'WindowsPowerShell',
			'v1.0',
			'powershell.exe'
		);
	}

	public async checkAndPrompt(): Promise<void> {
		if (process.platform !== 'win32') {
			return;
		}

		const state = await this.getExclusionState();

		if (state === 'excluded') {
			this.output.appendLine(
				`[Defender] rad-tools.ps1 já está coberto por uma exclusão: ${this.radToolsPath}`
			);
			return;
		}

		if (state === 'unavailable') {
			this.output.appendLine(
				'[Defender] Microsoft Defender/Defender PowerShell não está disponível. Nenhuma solicitação de exclusão será exibida.'
			);
			return;
		}

		if (state === 'unknown') {
			this.output.appendLine(
				'[Defender] Não foi possível verificar com segurança as exclusões atuais. Nenhuma alteração será sugerida automaticamente.'
			);
			return;
		}

		const sha256 = await this.calculateSha256();
		const integrity = await this.verifyPackagedHash(sha256);
		this.output.appendLine(`[Defender] SHA-256 rad-tools.ps1: ${sha256}`);

		if (!integrity.ok) {
			this.output.appendLine(`[Defender] Integridade recusada: ${integrity.reason}`);
			vscode.window.showWarningMessage(
				`Builder Bridge BR: o SHA-256 de rad-tools.ps1 não corresponde ao hash empacotado. Nenhuma exclusão do Defender será oferecida. ${integrity.reason}`
			);
			return;
		}

		const detail =
			'O Builder Bridge BR pode excluir SOMENTE o arquivo rad-tools.ps1 da verificação do Microsoft Defender. ' +
			'Isso reduz a proteção antivírus desse arquivo e é totalmente opcional.\n\n' +
			`Arquivo: ${this.radToolsPath}\n` +
			`SHA-256: ${sha256}\n\n` +
			'O código pode ser aberto e auditado antes da decisão. A elevação usa Windows PowerShell e -EncodedCommand; ' +
			'Base64 é apenas codificação para transportar o comando sem problemas de aspas, NÃO é criptografia.';

		const selection = await vscode.window.showWarningMessage(
			'Builder Bridge BR: adicionar rad-tools.ps1 às exclusões do Microsoft Defender?',
			{
				modal: true,
				detail
			},
			'Adicionar exclusão',
			'Ver código',
			'Agora não'
		);

		if (selection === 'Ver código') {
			const document = await vscode.workspace.openTextDocument(this.radToolsPath);
			await vscode.window.showTextDocument(document, { preview: false });
			return;
		}

		if (selection !== 'Adicionar exclusão') {
			return;
		}

		try {
			await this.addExclusionElevated();
			const verified = await this.getExclusionState();

			if (verified !== 'excluded') {
				throw new Error(
					'O comando terminou, mas a exclusão não pôde ser confirmada. Ela pode ter sido bloqueada por política corporativa ou Proteção contra Adulterações.'
				);
			}

			vscode.window.showInformationMessage(
				'Builder Bridge BR: rad-tools.ps1 foi adicionado às exclusões do Microsoft Defender.'
			);
		} catch (error) {
			const message = error instanceof Error ? error.message : String(error);
			this.output.appendLine(`[Defender] Falha ao adicionar exclusão: ${message}`);
			vscode.window.showWarningMessage(
				`Builder Bridge BR: não foi possível adicionar a exclusão do Defender. ${message}`
			);
		}
	}

	private async calculateSha256(): Promise<string> {
		const content = await fs.readFile(this.radToolsPath);
		return createHash('sha256').update(content).digest('hex').toUpperCase();
	}


	private async verifyPackagedHash(actualHash: string): Promise<{ ok: boolean; reason: string }> {
		const hashPath = `${this.radToolsPath}.sha256`;

		try {
			const text = await fs.readFile(hashPath, 'utf8');
			const expected = text.trim().split(/\s+/, 1)[0]?.toUpperCase();

			if (!expected || !/^[A-F0-9]{64}$/.test(expected)) {
				return {
					ok: false,
					reason: 'O arquivo rad-tools.ps1.sha256 é inválido.'
				};
			}

			if (expected !== actualHash.toUpperCase()) {
				return {
					ok: false,
					reason: `Esperado ${expected}; encontrado ${actualHash.toUpperCase()}.`
				};
			}

			return { ok: true, reason: 'SHA-256 confere com o hash empacotado.' };
		} catch {
			return {
				ok: false,
				reason: 'rad-tools.ps1.sha256 não foi encontrado. Execute npm run compile/package antes de distribuir a extensão.'
			};
		}
	}

	private async getExclusionState(): Promise<DefenderExclusionState> {
		try {
			await fs.access(this.windowsPowerShellPath);
		} catch {
			return 'unavailable';
		}

		const scriptPath = quotePowerShellSingle(path.resolve(this.radToolsPath));
		const command = [
			"$ErrorActionPreference='Stop'",
			"if (-not (Get-Command Get-MpPreference -ErrorAction SilentlyContinue)) { [Console]::Out.Write('unavailable'); exit 0 }",
			`$target=[System.IO.Path]::GetFullPath(${scriptPath})`,
			'$excluded=$false',
			'foreach ($entry in @((Get-MpPreference).ExclusionPath)) {',
			'  if ([string]::IsNullOrWhiteSpace([string]$entry)) { continue }',
			'  try {',
			'    $candidate=[Environment]::ExpandEnvironmentVariables([string]$entry)',
			'    $candidate=[System.IO.Path]::GetFullPath($candidate)',
			'    if ($candidate -ieq $target) { $excluded=$true; break }',
			'    if ((Test-Path -LiteralPath $candidate -PathType Container) -and $target.StartsWith($candidate.TrimEnd("\\")+"\\", [System.StringComparison]::OrdinalIgnoreCase)) { $excluded=$true; break }',
			'  } catch { }',
			'}',
			"if ($excluded) { [Console]::Out.Write('excluded') } else { [Console]::Out.Write('not-excluded') }"
		].join('; ');

		try {
			const result = await execFileAsync(
				this.windowsPowerShellPath,
				['-NoLogo', '-NoProfile', '-NonInteractive', '-Command', command],
				{
					windowsHide: true,
					encoding: 'utf8',
					maxBuffer: 1024 * 1024
				}
			);

			const text = result.stdout.trim().toLowerCase();
			if (text === 'excluded' || text === 'not-excluded' || text === 'unavailable') {
				return text;
			}

			this.output.appendLine(`[Defender] Resposta inesperada ao consultar exclusões: ${result.stdout.trim()}`);
			return 'unknown';
		} catch (error) {
			const execError = error as ExecFileError;
			const detail = [execError.stderr, execError.stdout, execError.message]
				.filter(value => typeof value === 'string' && value.trim().length > 0)
				.join(' | ');
			this.output.appendLine(`[Defender] Não foi possível consultar Get-MpPreference: ${detail}`);
			return 'unknown';
		}
	}

	private async addExclusionElevated(): Promise<void> {
		const target = path.resolve(this.radToolsPath);
		const quotedTarget = quotePowerShellSingle(target);
		const elevatedCommand = [
			"$ErrorActionPreference='Stop'",
			`$target=${quotedTarget}`,
			'Add-MpPreference -ExclusionPath $target -Force',
			'$found=$false',
			'foreach ($entry in @((Get-MpPreference).ExclusionPath)) { if ([string]$entry -ieq $target) { $found=$true; break } }',
			"if (-not $found) { throw 'A exclusão não foi encontrada após Add-MpPreference.' }"
		].join('; ');
		const encoded = encodePowerShellCommand(elevatedCommand);

		this.output.appendLine(
			`[Defender] Solicitação elevada: Add-MpPreference -ExclusionPath ${target}`
		);
		this.output.appendLine(
			'[Defender] A elevação usa -EncodedCommand (Base64 UTF-16LE). Base64 não é criptografia.'
		);
		this.output.appendLine(
			'[Defender] A aparência/cor do UAC é decidida pelo Windows e não pode ser forçada pela extensão.'
		);

		const elevatedExecutable = this.windowsPowerShellPath;
		const launchScript = [
			"$ErrorActionPreference='Stop'",
			`$exe=${quotePowerShellSingle(elevatedExecutable)}`,
			`$encoded=${quotePowerShellSingle(encoded)}`,
			"try { $process=Start-Process -FilePath $exe -Verb RunAs -ArgumentList @('-NoLogo','-NoProfile','-NonInteractive','-EncodedCommand',$encoded) -Wait -PassThru; exit $process.ExitCode }",
			"catch { if ($_.Exception.NativeErrorCode -eq 1223) { [Console]::Error.Write('Elevação recusada pelo usuário.'); exit 1223 }; throw }"
		].join('; ');

		try {
			await execFileAsync(
				this.powerShell.path,
				['-NoLogo', '-NoProfile', '-NonInteractive', '-Command', launchScript],
				{
					windowsHide: true,
					encoding: 'utf8',
					maxBuffer: 1024 * 1024
				}
			);
		} catch (error) {
			const execError = error as ExecFileError;
			const detail = [execError.stderr, execError.stdout]
				.filter(value => typeof value === 'string' && value.trim().length > 0)
				.join(' ')
				.trim();

			if (String(execError.code) === '1223' || /recusada|canceled|cancelled|cancelada/i.test(detail)) {
				throw new Error('A elevação administrativa foi recusada pelo usuário.');
			}

			throw new Error(detail || execError.message);
		}
	}
}
