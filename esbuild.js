// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Builder Bridge BR contributors

const esbuild = require("esbuild");
const fs = require('node:fs');
const crypto = require('node:crypto');

const production = process.argv.includes('--production');
const watch = process.argv.includes('--watch');

function writeRadToolsHash() {
	const scriptPath = 'resources/rad-tools.ps1';
	const hashPath = 'resources/rad-tools.ps1.sha256';
	const content = fs.readFileSync(scriptPath);
	const sha256 = crypto.createHash('sha256').update(content).digest('hex').toUpperCase();
	fs.writeFileSync(hashPath, `${sha256}  rad-tools.ps1\n`, 'utf8');
	console.log(`[integrity] rad-tools.ps1 SHA-256 ${sha256}`);
}

/**
 * @type {import('esbuild').Plugin}
 */
const esbuildProblemMatcherPlugin = {
	name: 'esbuild-problem-matcher',

	setup(build) {
		build.onStart(() => {
			console.log('[watch] build started');
		});
		build.onEnd((result) => {
			result.errors.forEach(({ text, location }) => {
				console.error(`✘ [ERROR] ${text}`);
				console.error(`    ${location.file}:${location.line}:${location.column}:`);
			});
			if (result.errors.length === 0) {
				writeRadToolsHash();
			}
			console.log('[watch] build finished');
		});
	},
};

async function main() {
	const ctx = await esbuild.context({
		entryPoints: [
			'src/extension.ts'
		],
		bundle: true,
		format: 'cjs',
		minify: production,
		sourcemap: !production,
		sourcesContent: false,
		platform: 'node',
		outfile: 'dist/extension.js',
		banner: { js: '/* SPDX-License-Identifier: GPL-3.0-only | Copyright (C) 2026 Builder Bridge BR contributors */' },
		external: ['vscode'],
		logLevel: 'silent',
		plugins: [
			/* add to the end of plugins array */
			esbuildProblemMatcherPlugin,
		],
	});
	if (watch) {
		await ctx.watch();
	} else {
		await ctx.rebuild();
		await ctx.dispose();
	}
}

main().catch(e => {
	console.error(e);
	process.exit(1);
});
