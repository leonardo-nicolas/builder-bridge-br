// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Builder Bridge BR contributors

import * as assert from 'assert';
import * as vscode from 'vscode';

suite('Builder Bridge BR', () => {
	test('Comandos principais estão registrados', async () => {
		const commands = await vscode.commands.getCommands(true);

		assert.ok(commands.includes('builder-bridge-br.projectInfo'));
		assert.ok(commands.includes('builder-bridge-br.selectMainProject'));
		assert.ok(commands.includes('builder-bridge-br.refreshProject'));
		assert.ok(commands.includes('builder-bridge-br.openUnitCpp'));
		assert.ok(commands.includes('builder-bridge-br.openUnitHeader'));
	});
});
