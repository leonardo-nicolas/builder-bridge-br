// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Builder Bridge BR contributors

import * as fs from 'node:fs/promises';
import * as path from 'node:path';
import * as vscode from 'vscode';
import { ProjectService } from '../services/projectService';

const cppSelector: vscode.DocumentSelector = [
	{ language: 'cpp', scheme: 'file' },
	{ language: 'c', scheme: 'file' }
];

const integerTypeBits = new Map<string, number>([
	['__int8', 8],
	['__int16', 16],
	['__int32', 32],
	['__int64', 64]
]);

const embarcaderoKeywords = [
	'__published', '__automated', '__closure', '__classmethod', '__msfastcall',
	'__msreturn', '__thread', '__pascal', '_pascal', '__classid', '__delphirtti',
	'__dispid', '__rtti', '__declspec', '__interface', '__import', '_import',
	'__export', '_export', '__int8', '__int16', '__int32', '__int64', 'typeof',
	'__typeof', '__typeof__', '__property', '__finally'
];

interface ParsedParameter {
	type: string;
	name?: string;
}

interface ParsedMember {
	name: string;
	kind: 'field' | 'method';
	type: string;
	parameters: ParsedParameter[];
}

interface ParsedProperty {
	name: string;
	type: string;
	className: string;
	read?: string;
	write?: string;
	indexes: ParsedParameter[];
	declarationRange: vscode.Range;
	nameRange: vscode.Range;
	readOnly: boolean;
	writeOnly: boolean;
}

interface ParsedClass {
	name: string;
	isDelphiClass: boolean;
	startOffset: number;
	bodyStartOffset: number;
	bodyEndOffset: number;
	properties: ParsedProperty[];
	members: ParsedMember[];
}

interface ParsedDocument {
	uri: vscode.Uri;
	classes: ParsedClass[];
	text: string;
	masked: string;
}

function maskCommentsAndStrings(text: string): string {
	const chars = [...text];
	let i = 0;
	let state: 'normal' | 'line' | 'block' | 'single' | 'double' = 'normal';

	while (i < chars.length) {
		const ch = chars[i];
		const next = i + 1 < chars.length ? chars[i + 1] : '';

		if (state === 'normal') {
			if (ch === '/' && next === '/') {
				chars[i] = ' '; chars[i + 1] = ' '; i += 2; state = 'line'; continue;
			}
			if (ch === '/' && next === '*') {
				chars[i] = ' '; chars[i + 1] = ' '; i += 2; state = 'block'; continue;
			}
			if (ch === '\'') { chars[i] = ' '; i++; state = 'single'; continue; }
			if (ch === '"') { chars[i] = ' '; i++; state = 'double'; continue; }
			i++; continue;
		}

		if (state === 'line') {
			if (ch === '\n') { state = 'normal'; i++; } else { chars[i] = ' '; i++; }
			continue;
		}

		if (state === 'block') {
			if (ch === '*' && next === '/') {
				chars[i] = ' '; chars[i + 1] = ' '; i += 2; state = 'normal';
			} else {
				if (ch !== '\n' && ch !== '\r') { chars[i] = ' '; }
				i++;
			}
			continue;
		}

		if (state === 'single' || state === 'double') {
			const quote = state === 'single' ? '\'' : '"';
			if (ch === '\\') {
				chars[i] = ' ';
				if (i + 1 < chars.length && chars[i + 1] !== '\n') { chars[i + 1] = ' '; }
				i += 2;
				continue;
			}
			if (ch === quote) {
				chars[i] = ' '; i++; state = 'normal'; continue;
			}
			if (ch !== '\n' && ch !== '\r') { chars[i] = ' '; }
			i++;
		}
	}

	return chars.join('');
}

function findMatchingBrace(text: string, openOffset: number): number | undefined {
	let depth = 0;
	for (let i = openOffset; i < text.length; i++) {
		if (text[i] === '{') { depth++; }
		else if (text[i] === '}') {
			depth--;
			if (depth === 0) { return i; }
		}
	}
	return undefined;
}

function splitTopLevel(value: string): string[] {
	const result: string[] = [];
	let current = '';
	let angle = 0;
	let paren = 0;
	let bracket = 0;

	for (const ch of value) {
		if (ch === '<') { angle++; }
		else if (ch === '>') { angle = Math.max(0, angle - 1); }
		else if (ch === '(') { paren++; }
		else if (ch === ')') { paren = Math.max(0, paren - 1); }
		else if (ch === '[') { bracket++; }
		else if (ch === ']') { bracket = Math.max(0, bracket - 1); }

		if (ch === ',' && angle === 0 && paren === 0 && bracket === 0) {
			if (current.trim()) { result.push(current.trim()); }
			current = '';
		} else {
			current += ch;
		}
	}

	if (current.trim()) { result.push(current.trim()); }
	return result;
}

function parseParameter(value: string): ParsedParameter {
	const cleaned = value.replace(/\s*=.*$/, '').trim();
	const match = cleaned.match(/^(.*?)([A-Za-z_]\w*)\s*$/);
	if (!match) { return { type: cleaned }; }
	return { type: match[1].trim(), name: match[2] };
}

function normalizeType(value: string): string {
	return value
		.replace(/\b(?:__fastcall|__msfastcall|__pascal|_pascal|pascal|static|virtual|inline|explicit|mutable)\b/g, ' ')
		.replace(/\s+/g, ' ')
		.replace(/\s*([*&,:<>])\s*/g, '$1')
		.trim();
}

function setterTypeCompatible(actual: string, propertyType: string): boolean {
	const expected = normalizeType(propertyType);
	const direct = normalizeType(actual);

	/*
	 * Formas aceitas para o valor do setter:
	 *
	 *   Tipo
	 *   const Tipo          // top-level const em parâmetro por valor
	 *   Tipo const
	 *   const Tipo&
	 *   Tipo const&
	 *
	 * Em C++, top-level const em parâmetro passado por valor não muda a
	 * assinatura efetiva da função.
	 */
	if (direct === expected) {
		return true;
	}

	let candidate = direct;
	const hasReference = candidate.endsWith('&');

	if (hasReference) {
		candidate = candidate.slice(0, -1).trim();
	}

	if (candidate.startsWith('const ')) {
		candidate = candidate.slice('const '.length).trim();
	} else if (candidate.endsWith(' const')) {
		candidate = candidate.slice(
			0,
			candidate.length - ' const'.length
		).trim();
	} else {
		return false;
	}

	return normalizeType(candidate) === expected;
}

function stripClassAccessLabels(body: string): string {
	return body.replace(
		/^[ \t]*(?:public|private|protected|__published|__automated)\s*:\s*/gm,
		match => match.replace(/[^\r\n]/g, ' ')
	);
}

function findBaseClassColon(header: string): number {
	let parenDepth = 0;
	let angleDepth = 0;

	for (let i = 0; i < header.length; i++) {
		const ch = header[i];

		if (ch === '(') { parenDepth++; continue; }
		if (ch === ')') { parenDepth = Math.max(0, parenDepth - 1); continue; }
		if (ch === '<') { angleDepth++; continue; }
		if (ch === '>') { angleDepth = Math.max(0, angleDepth - 1); continue; }

		if (
			ch === ':' &&
			parenDepth === 0 &&
			angleDepth === 0 &&
			header[i - 1] !== ':' &&
			header[i + 1] !== ':'
		) {
			return i;
		}
	}

	return -1;
}

function parseClassHeader(header: string): {
	name?: string;
	isDelphiClass: boolean;
} {
	const isDelphiClass =
		/\bDELPHICLASS\b/.test(header) ||
		/\b__declspec\s*\([^)]*\bdelphiclass\b[^)]*\)/i.test(header);

	const colon = findBaseClassColon(header);
	let left = (colon >= 0 ? header.slice(0, colon) : header).trim();

	left = left
		.replace(/\b__declspec\s*\([^)]*\)/gi, ' ')
		.replace(/\balignas\s*\([^)]*\)/gi, ' ')
		.replace(/\bfinal\b/g, ' ')
		.replace(/\s+/g, ' ')
		.trim();

	const identifiers = left.match(/[A-Za-z_]\w*/g) ?? [];

	if (identifiers.length === 0) {
		return { isDelphiClass };
	}

	/*
	 * Pega o ÚLTIMO identificador antes da lista de bases.
	 *
	 * Isso suporta:
	 *   class TPais : public TObject
	 *   class DELPHICLASS TPais : public TObject
	 *   class __declspec(delphiclass, package) TPais : public TObject
	 *   class MINHA_API TPais : public TObject
	 */
	return {
		name: identifiers[identifiers.length - 1],
		isDelphiClass
	};
}

function splitFieldDeclarators(value: string): string[] {
	const result: string[] = [];
	let current = '';
	let angle = 0;
	let paren = 0;
	let bracket = 0;
	let brace = 0;

	for (const ch of value) {
		if (ch === '<') { angle++; }
		else if (ch === '>') { angle = Math.max(0, angle - 1); }
		else if (ch === '(') { paren++; }
		else if (ch === ')') { paren = Math.max(0, paren - 1); }
		else if (ch === '[') { bracket++; }
		else if (ch === ']') { bracket = Math.max(0, bracket - 1); }
		else if (ch === '{') { brace++; }
		else if (ch === '}') { brace = Math.max(0, brace - 1); }

		if (ch === ',' && angle === 0 && paren === 0 && bracket === 0 && brace === 0) {
			result.push(current.trim());
			current = '';
			continue;
		}

		current += ch;
	}

	if (current.trim().length > 0) {
		result.push(current.trim());
	}

	return result;
}

function stripTopLevelFieldInitializer(value: string): string {
	let angle = 0;
	let paren = 0;
	let bracket = 0;

	for (let i = 0; i < value.length; i++) {
		const ch = value[i];

		if (ch === '<') { angle++; continue; }
		if (ch === '>') { angle = Math.max(0, angle - 1); continue; }
		if (ch === '(') { paren++; continue; }
		if (ch === ')') { paren = Math.max(0, paren - 1); continue; }
		if (ch === '[') { bracket++; continue; }
		if (ch === ']') { bracket = Math.max(0, bracket - 1); continue; }

		if (angle === 0 && paren === 0 && bracket === 0 && (ch === '=' || ch === '{')) {
			return value.slice(0, i).trim();
		}
	}

	return value.trim();
}

function isMethodLikeFieldStatement(value: string): boolean {
	/*
	 * Um '(' no nível superior antes de qualquer inicializador indica, para
	 * os membros que interessam a read=/write=, uma declaração de método.
	 * Parênteses dentro de templates (std::function<void(...)>) e depois de
	 * '=' não tornam o membro um método.
	 */
	const scan = value
		.replace(/\b__declspec\s*\([^)]*\)/gi, ' ')
		.replace(/\balignas\s*\([^)]*\)/gi, ' ');
	let angle = 0;
	let bracket = 0;

	for (let i = 0; i < scan.length; i++) {
		const ch = scan[i];

		if (ch === '<') { angle++; continue; }
		if (ch === '>') { angle = Math.max(0, angle - 1); continue; }
		if (ch === '[') { bracket++; continue; }
		if (ch === ']') { bracket = Math.max(0, bracket - 1); continue; }

		if (angle === 0 && bracket === 0) {
			if (ch === '=' || ch === '{') { return false; }
			if (ch === '(') { return true; }
		}
	}

	return false;
}

function parseFieldStatement(statement: string): ParsedMember[] {
	const trimmed = statement.trim();

	if (
		trimmed.length === 0 ||
		trimmed.startsWith('#') ||
		/^(?:typedef|using|return|throw|delete|new|static_assert|class|struct|enum|union)\b/.test(trimmed) ||
		trimmed.includes('__property') ||
		isMethodLikeFieldStatement(trimmed)
	) {
		return [];
	}

	const declarators = splitFieldDeclarators(trimmed);
	if (declarators.length === 0) { return []; }

	const first = stripTopLevelFieldInitializer(declarators[0]);
	const firstNameMatch = first.match(/([A-Za-z_]\w*)\s*(?:\[[^\]]*\]\s*)*$/);
	if (!firstNameMatch || firstNameMatch.index === undefined) { return []; }

	const firstName = firstNameMatch[1];
	const firstPrefix = first.slice(0, firstNameMatch.index).trimEnd();
	if (firstPrefix.length === 0) { return []; }

	const pointerMatch = firstPrefix.match(/^(.*?)([*&]+)\s*$/);
	const baseType = (pointerMatch ? pointerMatch[1] : firstPrefix).trim();
	const firstPointer = pointerMatch?.[2] ?? '';
	if (baseType.length === 0) { return []; }

	const result: ParsedMember[] = [{
		name: firstName,
		kind: 'field',
		type: normalizeType(`${baseType}${firstPointer}`),
		parameters: []
	}];

	for (const rawDeclarator of declarators.slice(1)) {
		const declarator = stripTopLevelFieldInitializer(rawDeclarator);
		const nameMatch = declarator.match(/([A-Za-z_]\w*)\s*(?:\[[^\]]*\]\s*)*$/);
		if (!nameMatch || nameMatch.index === undefined) { continue; }

		const name = nameMatch[1];
		const prefix = declarator.slice(0, nameMatch.index).trim();
		if (prefix.length > 0 && !/^[*&]+$/.test(prefix)) { continue; }

		result.push({
			name,
			kind: 'field',
			type: normalizeType(`${baseType}${prefix}`),
			parameters: []
		});
	}

	return result;
}

function parseMembers(body: string): ParsedMember[] {
	const result: ParsedMember[] = [];
	const normalizedBody = stripClassAccessLabels(body);
	let match: RegExpExecArray | null;

	/*
	 * Reconhece getters/setters declarados com as extensões/qualificadores
	 * comuns do C++Builder, inclusive noexcept.
	 */
	const methodRegex = /^\s*(?!#)([~A-Za-z_][\w:<>,\s*&]*?)\s+([A-Za-z_]\w*)\s*\(([^()]*)\)\s*(?:(?:const|volatile|override|final)\b\s*|noexcept(?:\s*\([^)]*\))?\s*)*(?:=\s*(?:0|default|delete)\s*)?[;{]/gm;

	while ((match = methodRegex.exec(normalizedBody)) !== null) {
		const rawReturn = match[1].trim();
		const returnType = normalizeType(rawReturn);

		if (
			rawReturn.includes('__property') ||
			/^(?:class|struct|enum|typedef|using)\b/.test(rawReturn) ||
			returnType.length === 0
		) {
			/*
			 * Construtores/destrutores não são accessors válidos de
			 * __property e não possuem tipo de retorno.
			 */
			continue;
		}

		result.push({
			name: match[2],
			kind: 'method',
			type: returnType,
			parameters:
				match[3].trim().length === 0 ||
				match[3].trim() === 'void'
					? []
					: splitTopLevel(match[3]).map(parseParameter)
		});
	}

	/*
	 * O nível de acesso não importa para read=/write=. Campos privados,
	 * protegidos e públicos são tratados da mesma forma.
	 *
	 * Não usamos mais uma regex de "tipo + espaço + nome" aqui. Essa forma
	 * falhava em declarações perfeitamente válidas e muito comuns no
	 * C++Builder, por exemplo:
	 *
	 *   TFDQuery *sqlConsulta;
	 *   TFDQuery* sqlConsulta;
	 *   UnicodeString FHost = UnicodeString();
	 *   int A, B, *C;
	 *
	 * Além disso, o antigo teste whole.includes('(') confundia inicializador
	 * de campo com método.
	 */
	const fieldStatementRegex = /^[ \t]*(?!#)([^;\r\n]+);/gm;

	while ((match = fieldStatementRegex.exec(normalizedBody)) !== null) {
		result.push(...parseFieldStatement(match[1]));
	}

	return result;
}

function parseText(uri: vscode.Uri, text: string): ParsedDocument {
	const masked = maskCommentsAndStrings(text);
	const document = new vscode.Position(0, 0);
	void document;
	const classes: ParsedClass[] = [];
	const classRegex = /\b(?:class|struct)\b([^;{}]*)\{/g;
	let match: RegExpExecArray | null;

	while ((match = classRegex.exec(masked)) !== null) {
		const openOffset =
			match.index + match[0].lastIndexOf('{');
		const closeOffset = findMatchingBrace(masked, openOffset);

		if (closeOffset === undefined) { continue; }

		const parsedHeader = parseClassHeader(match[1]);

		if (!parsedHeader.name) {
			classRegex.lastIndex = closeOffset + 1;
			continue;
		}

		const className = parsedHeader.name;
		const bodyStart = openOffset + 1;
		const bodyText = text.slice(bodyStart, closeOffset);
		const bodyMasked = masked.slice(bodyStart, closeOffset);
		const properties: ParsedProperty[] = [];
		const propertyRegex = /\b__property\b([\s\S]*?)=\s*\{([\s\S]*?)\}\s*;/g;
		let propertyMatch: RegExpExecArray | null;

		while ((propertyMatch = propertyRegex.exec(bodyMasked)) !== null) {
			const lhs = propertyMatch[1].trim();
			const lhsMatch = lhs.match(/^([\s\S]*?)\b([A-Za-z_]\w*)\s*((?:\[[^\]]+\]\s*)*)$/);
			if (!lhsMatch) { continue; }

			const propertyType = normalizeType(lhsMatch[1]);
			const propertyName = lhsMatch[2];
			const indexesRaw = lhsMatch[3] ?? '';
			const indexes = [...indexesRaw.matchAll(/\[([^\]]+)\]/g)]
				.map(indexMatch => parseParameter(indexMatch[1]));
			const accessors = propertyMatch[2];
			const read = accessors.match(/\bread\s*=\s*([A-Za-z_]\w*)/i)?.[1];
			const write = accessors.match(/\bwrite\s*=\s*([A-Za-z_]\w*)/i)?.[1];

			const absoluteStart = bodyStart + propertyMatch.index;
			const absoluteEnd = absoluteStart + propertyMatch[0].length;
			const nameRelative = propertyMatch[0].indexOf(propertyName);
			const nameStart = absoluteStart + Math.max(0, nameRelative);

			properties.push({
				name: propertyName,
				type: propertyType,
				className,
				read,
				write,
				indexes,
				declarationRange: new vscode.Range(
					positionAt(text, absoluteStart),
					positionAt(text, absoluteEnd)
				),
				nameRange: new vscode.Range(
					positionAt(text, nameStart),
					positionAt(text, nameStart + propertyName.length)
				),
				readOnly: Boolean(read && !write),
				writeOnly: Boolean(write && !read)
			});
		}

		classes.push({
			name: className,
			isDelphiClass: parsedHeader.isDelphiClass,
			startOffset: match.index,
			bodyStartOffset: bodyStart,
			bodyEndOffset: closeOffset,
			properties,
			members: parseMembers(bodyMasked)
		});

		classRegex.lastIndex = closeOffset + 1;
	}

	return { uri, classes, text, masked };
}

function positionAt(text: string, offset: number): vscode.Position {
	const safe = Math.max(0, Math.min(offset, text.length));
	let line = 0;
	let character = 0;

	for (let i = 0; i < safe; i++) {
		if (text[i] === '\r' && i + 1 < safe && text[i + 1] === '\n') {
			line++;
			character = 0;
			i++;
		} else if (text[i] === '\n') {
			line++;
			character = 0;
		} else {
			character++;
		}
	}

	return new vscode.Position(line, character);
}

function offsetAt(text: string, position: vscode.Position): number {
	let line = 0;
	let character = 0;

	for (let i = 0; i < text.length; i++) {
		if (line === position.line && character === position.character) {
			return i;
		}

		if (text[i] === '\r' && i + 1 < text.length && text[i + 1] === '\n') {
			if (line === position.line) {
				return i;
			}
			line++;
			character = 0;
			i++;
		} else if (text[i] === '\n') {
			if (line === position.line) {
				return i;
			}
			line++;
			character = 0;
		} else {
			character++;
		}
	}

	return text.length;
}

function currentClass(parsed: ParsedDocument, offset: number): ParsedClass | undefined {
	return parsed.classes.find(item => offset >= item.bodyStartOffset && offset <= item.bodyEndOffset);
}

function validateProperty(parsedClass: ParsedClass, property: ParsedProperty): vscode.Diagnostic[] {
	const diagnostics: vscode.Diagnostic[] = [];
	const memberByName = (name: string): ParsedMember[] =>
		parsedClass.members.filter(member => member.name === name);

	if (!property.read && !property.write) {
		diagnostics.push(new vscode.Diagnostic(
			property.declarationRange,
			`__property ${property.name} precisa declarar read, write ou ambos.`,
			vscode.DiagnosticSeverity.Error
		));
		return diagnostics;
	}

	if (property.read) {
		const candidates = memberByName(property.read);
		if (candidates.length === 0) {
			diagnostics.push(new vscode.Diagnostic(
				property.nameRange,
				`Getter '${property.read}' não foi encontrado na classe ${parsedClass.name}.`,
				vscode.DiagnosticSeverity.Error
			));
		} else {
			const valid = candidates.some(member => {
				if (property.indexes.length > 0 && member.kind !== 'method') { return false; }
				if (member.kind === 'field') {
					return property.indexes.length === 0 && normalizeType(member.type) === normalizeType(property.type);
				}
				if (normalizeType(member.type) !== normalizeType(property.type)) { return false; }
				if (member.parameters.length !== property.indexes.length) { return false; }
				return member.parameters.every((parameter, index) =>
					normalizeType(parameter.type) === normalizeType(property.indexes[index].type)
				);
			});

			if (!valid) {
				diagnostics.push(new vscode.Diagnostic(
					property.nameRange,
					property.indexes.length > 0
						? `Getter '${property.read}' deve retornar ${property.type} e receber exatamente os índices da property, na mesma ordem e tipagem.`
						: `Getter '${property.read}' deve ser um campo ${property.type} ou um método sem parâmetros que retorne ${property.type}.`,
					vscode.DiagnosticSeverity.Error
				));
			}
		}
	}

	if (property.write) {
		const candidates = memberByName(property.write);
		if (candidates.length === 0) {
			diagnostics.push(new vscode.Diagnostic(
				property.nameRange,
				`Setter '${property.write}' não foi encontrado na classe ${parsedClass.name}.`,
				vscode.DiagnosticSeverity.Error
			));
		} else {
			const valid = candidates.some(member => {
				if (property.indexes.length > 0 && member.kind !== 'method') { return false; }
				if (member.kind === 'field') {
					return property.indexes.length === 0 && normalizeType(member.type) === normalizeType(property.type);
				}
				if (normalizeType(member.type) !== 'void') { return false; }
				if (member.parameters.length !== property.indexes.length + 1) { return false; }
				for (let i = 0; i < property.indexes.length; i++) {
					if (normalizeType(member.parameters[i].type) !== normalizeType(property.indexes[i].type)) {
						return false;
					}
				}
				return setterTypeCompatible(
					member.parameters[member.parameters.length - 1].type,
					property.type
				);
			});

			if (!valid) {
				diagnostics.push(new vscode.Diagnostic(
					property.nameRange,
					property.indexes.length > 0
						? `Setter '${property.write}' deve retornar void, receber os índices da property e, por último, ${property.type} ou const ${property.type}&.`
						: `Setter '${property.write}' deve ser um campo ${property.type} ou um método void com um parâmetro ${property.type} (ou const ${property.type}&).`,
					vscode.DiagnosticSeverity.Error
				));
			}
		}
	}

	return diagnostics;
}

function validateReadonlyWrites(parsed: ParsedDocument, parsedClass: ParsedClass): vscode.Diagnostic[] {
	const diagnostics: vscode.Diagnostic[] = [];
	const classText = parsed.masked.slice(parsedClass.bodyStartOffset, parsedClass.bodyEndOffset);

	for (const property of parsedClass.properties.filter(item => item.readOnly)) {
		const escaped = property.name.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
		const regex = new RegExp(`(?:\\bthis\\s*->\\s*)?\\b${escaped}\\b\\s*(?:\\[[^\\]]+\\]\\s*)?(?:=(?!=)|\\+=|-=|\\*=|/=|%=|\\+\\+|--)`, 'g');
		let match: RegExpExecArray | null;

		while ((match = regex.exec(classText)) !== null) {
			const absolute = parsedClass.bodyStartOffset + match.index + match[0].indexOf(property.name);
			if (absolute >= offsetAt(parsed.text, property.declarationRange.start) &&
				absolute <= offsetAt(parsed.text, property.declarationRange.end)) {
				continue;
			}

			diagnostics.push(new vscode.Diagnostic(
				new vscode.Range(positionAt(parsed.text, absolute), positionAt(parsed.text, absolute + property.name.length)),
				`A property '${property.name}' é somente leitura: possui read, mas não possui write.`,
				vscode.DiagnosticSeverity.Error
			));
		}
	}

	return diagnostics;
}

function validateFinally(parsed: ParsedDocument): vscode.Diagnostic[] {
	const diagnostics: vscode.Diagnostic[] = [];
	const text = parsed.masked;
	const tryRegex = /\btry\s*\{/g;
	let match: RegExpExecArray | null;

	while ((match = tryRegex.exec(text)) !== null) {
		const open = text.indexOf('{', match.index);
		const close = findMatchingBrace(text, open);
		if (close === undefined) { continue; }
		let cursor = close + 1;
		let hadCatch = false;

		while (true) {
			while (/\s/.test(text[cursor] ?? '')) { cursor++; }
			if (!text.startsWith('catch', cursor)) { break; }
			hadCatch = true;
			const catchOpen = text.indexOf('{', cursor);
			if (catchOpen < 0) { break; }
			const catchClose = findMatchingBrace(text, catchOpen);
			if (catchClose === undefined) { break; }
			cursor = catchClose + 1;
		}

		while (/\s/.test(text[cursor] ?? '')) { cursor++; }
		if (hadCatch && text.startsWith('__finally', cursor)) {
			diagnostics.push(new vscode.Diagnostic(
				new vscode.Range(positionAt(parsed.text, cursor), positionAt(parsed.text, cursor + '__finally'.length)),
				`Não use catch e __finally como handlers diretos do mesmo try. Use try { ... } __finally { ... } sem catch; se precisar dos dois, aninhe o try/catch dentro de outro try/__finally ou separe o cleanup com RAII.`,
				vscode.DiagnosticSeverity.Error
			));
		}

		tryRegex.lastIndex = close + 1;
	}

	return diagnostics;
}

function validateClosures(parsed: ParsedDocument): vscode.Diagnostic[] {
	const diagnostics: vscode.Diagnostic[] = [];
	const regex = /\b__closure\b/g;
	let match: RegExpExecArray | null;

	while ((match = regex.exec(parsed.masked)) !== null) {
		const lineStart = parsed.masked.lastIndexOf('\n', match.index) + 1;
		const lineEndRaw = parsed.masked.indexOf('\n', match.index);
		const lineEnd = lineEndRaw < 0 ? parsed.masked.length : lineEndRaw;
		const line = parsed.masked.slice(lineStart, lineEnd);
		const snippetStart = Math.max(0, match.index - 140);
		const snippetEnd = Math.min(parsed.masked.length, match.index + 180);
		const snippet = parsed.masked.slice(snippetStart, snippetEnd);
		const valid = /\(\s*(?:__\w+\s+)*__closure\s*\*\s*[A-Za-z_]\w*\s*\)/s.test(snippet);

		if (!valid && !line.trimStart().startsWith('#')) {
			diagnostics.push(new vscode.Diagnostic(
				new vscode.Range(positionAt(parsed.text, match.index), positionAt(parsed.text, match.index + '__closure'.length)),
				`__closure é uma extensão C++Builder para ponteiro de método. Use a forma '( __closure *Nome )(...)', opcionalmente com calling convention.`,
				vscode.DiagnosticSeverity.Error
			));
		}
	}

	return diagnostics;
}

function isInsidePreprocessorDirective(
	text: string,
	offset: number
): boolean {
	const lineStart = text.lastIndexOf('\n', offset) + 1;
	return text.slice(lineStart, offset).trimStart().startsWith('#');
}

function validateDelphiClassValueUsage(
	parsed: ParsedDocument,
	delphiClassNames: Iterable<string>
): vscode.Diagnostic[] {
	const diagnostics: vscode.Diagnostic[] = [];

	for (const className of delphiClassNames) {
		const escapedClass =
			className.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');

		/*
		 * Proíbe semântica por valor/stack para Delphi-style classes:
		 *
		 *   TPais pais;
		 *   TPais pais();
		 *   TPais pais{};
		 *   TPais pais = ...;
		 *   TPais pais[10];
		 *   void Foo(TPais pais);
		 *   TPais CriarPais();
		 *
		 * Ponteiro, referência e smart pointer não casam com esta regra.
		 */
		const declarationRegex = new RegExp(
			`\\b(?:const\\s+|volatile\\s+|const\\s+volatile\\s+|volatile\\s+const\\s+)?` +
			`${escapedClass}\\s+` +
			`(?![*&])` +
			`([A-Za-z_]\\w*)\\s*` +
			`(?=\\[|\\{|\\(|=|;|,|\\))`,
			'g'
		);

		let match: RegExpExecArray | null;

		while ((match = declarationRegex.exec(parsed.masked)) !== null) {
			if (
				isInsidePreprocessorDirective(
					parsed.masked,
					match.index
				)
			) {
				continue;
			}

			const statementStart = Math.max(
				0,
				parsed.masked.lastIndexOf(';', match.index) + 1,
				parsed.masked.lastIndexOf('{', match.index) + 1,
				parsed.masked.lastIndexOf('}', match.index) + 1
			);

			const before = parsed.masked
				.slice(statementStart, match.index)
				.trim();

			if (/\btypedef\s*$/.test(before)) {
				continue;
			}

			const variableName = match[1];
			const variableOffset =
				match.index + match[0].indexOf(variableName);

			diagnostics.push(
				new vscode.Diagnostic(
					new vscode.Range(
						positionAt(parsed.text, variableOffset),
						positionAt(
							parsed.text,
							variableOffset + variableName.length
						)
					),
					`'${className}' é uma Delphi-style class (DELPHICLASS / __declspec(delphiclass, package)) e não deve ser usada por valor. ` +
						`Use ponteiro (por exemplo: ${className} *${variableName} = new ${className}(...)) ` +
						`ou smart pointer (por exemplo: auto ${variableName} = std::make_unique<${className}>(...)).`,
					vscode.DiagnosticSeverity.Error
				)
			);
		}
	}

	return diagnostics;
}

function propertyDocumentation(property: ParsedProperty): vscode.MarkdownString {
	const markdown = new vscode.MarkdownString();
	markdown.appendMarkdown(`🔧 **__property ${property.type} ${property.name}**\n\n`);
	markdown.appendMarkdown(`Classe: \`${property.className}\`\n\n`);
	markdown.appendMarkdown(`Read: ${property.read ? `\`${property.read}\`` : '**não disponível**'}  \n`);
	markdown.appendMarkdown(`Write: ${property.write ? `\`${property.write}\`` : '**não disponível**'}\n\n`);
	if (property.indexes.length > 0) {
		markdown.appendMarkdown(`Índices: ${property.indexes.map(item => `\`${item.type}${item.name ? ` ${item.name}` : ''}\``).join(', ')}\n\n`);
	}
	if (property.readOnly) { markdown.appendMarkdown('$(lock) **Somente leitura**\n'); }
	return markdown;
}

function findVariablesOfClass(
	masked: string,
	className: string
): string[] {
	const escapedClass =
		className.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
	const result = new Set<string>();

	const directRegex = new RegExp(
		`\\b${escapedClass}\\s*(?:[*&]\\s*)?([A-Za-z_]\\w*)\\b`,
		'g'
	);

	for (const match of masked.matchAll(directRegex)) {
		result.add(match[1]);
	}

	const smartPointerRegex = new RegExp(
		`\\b(?:std::)?(?:unique_ptr|shared_ptr|weak_ptr)\\s*<\\s*${escapedClass}\\s*>\\s*([A-Za-z_]\\w*)\\b`,
		'g'
	);

	for (const match of masked.matchAll(smartPointerRegex)) {
		result.add(match[1]);
	}

	const makeSmartRegex = new RegExp(
		`\\bauto\\s+([A-Za-z_]\\w*)\\s*=\\s*(?:std::)?make_(?:unique|shared)\\s*<\\s*${escapedClass}\\s*>`,
		'g'
	);

	for (const match of masked.matchAll(makeSmartRegex)) {
		result.add(match[1]);
	}

	return [...result];
}

export class EmbarcaderoLanguageService implements vscode.Disposable {
	private readonly diagnostics = vscode.languages.createDiagnosticCollection('builder-bridge-br');
	private readonly disposables: vscode.Disposable[] = [];
	private readonly parsedByUri = new Map<string, ParsedDocument>();
	private readonly classes = new Map<string, ParsedClass[]>();
	private rebuildTimer?: NodeJS.Timeout;

	private readonly semanticLegend = new vscode.SemanticTokensLegend(
		['keyword', 'type', 'property'],
		['declaration', 'readonly']
	);

	public constructor(private readonly projectService: ProjectService) {
		this.disposables.push(
			this.diagnostics,
			vscode.workspace.onDidOpenTextDocument(document => this.analyzeDocument(document)),
			vscode.workspace.onDidChangeTextDocument(event => this.scheduleAnalyze(event.document)),
			vscode.workspace.onDidCloseTextDocument(document => {
				this.diagnostics.delete(document.uri);
			}),
			this.projectService.onDidChange(() => { void this.rebuildProjectIndex(); }),
			vscode.languages.registerCompletionItemProvider(
				cppSelector,
				{ provideCompletionItems: (document, position) => this.provideCompletions(document, position) },
				'.', '>'
			),
			vscode.languages.registerHoverProvider(
				cppSelector,
				{ provideHover: (document, position) => this.provideHover(document, position) }
			),
			vscode.languages.registerDocumentSemanticTokensProvider(
				cppSelector,
				{ provideDocumentSemanticTokens: document => this.provideSemanticTokens(document) },
				this.semanticLegend
			)
		);

		for (const document of vscode.workspace.textDocuments) {
			this.analyzeDocument(document);
		}
		void this.rebuildProjectIndex();
	}

	public dispose(): void {
		if (this.rebuildTimer) { clearTimeout(this.rebuildTimer); }
		for (const disposable of this.disposables) { disposable.dispose(); }
	}

	private scheduleAnalyze(document: vscode.TextDocument): void {
		if (this.rebuildTimer) { clearTimeout(this.rebuildTimer); }
		this.rebuildTimer = setTimeout(() => this.analyzeDocument(document), 180);
	}

	private analyzeDocument(document: vscode.TextDocument): void {
		if (document.languageId !== 'cpp' && document.languageId !== 'c') { return; }
		const parsed = parseText(document.uri, document.getText());
		this.parsedByUri.set(document.uri.toString(), parsed);
		this.replaceClassesForUri(document.uri, parsed.classes);

		const diagnostics: vscode.Diagnostic[] = [];
		for (const parsedClass of parsed.classes) {
			for (const property of parsedClass.properties) {
				diagnostics.push(...validateProperty(parsedClass, property));
			}
			diagnostics.push(...validateReadonlyWrites(parsed, parsedClass));
		}
		diagnostics.push(...this.validateExternalReadonlyWrites(parsed));

		const delphiClassNames = new Set<string>();

		for (const [className, variants] of this.classes) {
			if (variants.some(variant => variant.isDelphiClass)) {
				delphiClassNames.add(className);
			}
		}

		for (const parsedClass of parsed.classes) {
			if (parsedClass.isDelphiClass) {
				delphiClassNames.add(parsedClass.name);
			}
		}

		diagnostics.push(
			...validateDelphiClassValueUsage(
				parsed,
				delphiClassNames
			)
		);
		diagnostics.push(...validateFinally(parsed));
		diagnostics.push(...validateClosures(parsed));

		for (const diagnostic of diagnostics) {
			diagnostic.source = 'Builder Bridge BR';
		}
		this.diagnostics.set(document.uri, diagnostics);
	}

	private replaceClassesForUri(uri: vscode.Uri, parsedClasses: ParsedClass[]): void {
		for (const [name, values] of this.classes) {
			const filtered = values.filter(item => (item as ParsedClass & { __uri?: string }).__uri !== uri.toString());
			if (filtered.length === 0) { this.classes.delete(name); }
			else { this.classes.set(name, filtered); }
		}

		for (const parsedClass of parsedClasses) {
			(parsedClass as ParsedClass & { __uri?: string }).__uri = uri.toString();
			const values = this.classes.get(parsedClass.name) ?? [];
			values.push(parsedClass);
			this.classes.set(parsedClass.name, values);
		}
	}

	private async rebuildProjectIndex(): Promise<void> {
		const info = this.projectService.current.info;
		if (!info) { return; }

		this.classes.clear();
		this.parsedByUri.clear();

		for (const document of vscode.workspace.textDocuments) {
			if (document.languageId === 'cpp' || document.languageId === 'c') {
				this.analyzeDocument(document);
			}
		}

		const pathSet = new Set<string>();

		for (const item of info.files.items) {
			if (item.physicalPath) {
				pathSet.add(item.physicalPath);
			}

			if (!item.dependentOn) {
				continue;
			}

			if (path.isAbsolute(item.dependentOn)) {
				pathSet.add(item.dependentOn);
				continue;
			}

			if (item.physicalPath) {
				pathSet.add(
					path.resolve(
						path.dirname(item.physicalPath),
						item.dependentOn
					)
				);
			}

			pathSet.add(
				path.resolve(
					info.project.directory,
					item.dependentOn
				)
			);
		}

		const paths = [...pathSet]
			.filter(value =>
				['.cpp', '.h', '.hpp'].includes(
					path.extname(value).toLowerCase()
				)
			);

		for (const filePath of paths) {
			const uri = vscode.Uri.file(filePath);
			const open = vscode.workspace.textDocuments.find(document => document.uri.fsPath.toLowerCase() === filePath.toLowerCase());
			if (open) {
				this.analyzeDocument(open);
				continue;
			}
			try {
				const text = await fs.readFile(filePath, 'utf8');
				const parsed = parseText(uri, text);
				this.parsedByUri.set(uri.toString(), parsed);
				this.replaceClassesForUri(uri, parsed.classes);
			} catch {
				// Arquivo pode desaparecer entre refresh do cbproj e indexação.
			}
		}
	}

	private validateExternalReadonlyWrites(parsed: ParsedDocument): vscode.Diagnostic[] {
		const diagnostics: vscode.Diagnostic[] = [];

		for (const [className, classVariants] of this.classes) {
			const parsedClass = classVariants[0];
			const readonlyProperties = parsedClass.properties.filter(property => property.readOnly);
			if (readonlyProperties.length === 0) { continue; }

			for (const variableName of findVariablesOfClass(
				parsed.masked,
				className
			)) {
				for (const property of readonlyProperties) {
					const escapedVariable =
						variableName.replace(
							/[.*+?^${}()|[\]\\]/g,
							'\\$&'
						);
					const escapedProperty =
						property.name.replace(
							/[.*+?^${}()|[\]\\]/g,
							'\\$&'
						);
					const assignmentRegex = new RegExp(
						`\\b${escapedVariable}\\s*(?:->|\\.)\\s*${escapedProperty}\\b\\s*(?:\\[[^\\]]+\\]\\s*)?(?:=(?!=)|\\+=|-=|\\*=|/=|%=|\\+\\+|--)`,
						'g'
					);
					let assignment: RegExpExecArray | null;

					while (
						(assignment =
							assignmentRegex.exec(
								parsed.masked
							)) !== null
					) {
						const propertyOffset =
							assignment.index +
							assignment[0].lastIndexOf(
								property.name
							);

						diagnostics.push(
							new vscode.Diagnostic(
								new vscode.Range(
									positionAt(
										parsed.text,
										propertyOffset
									),
									positionAt(
										parsed.text,
										propertyOffset +
											property.name.length
									)
								),
								`A property '${className}::${property.name}' é somente leitura: possui read, mas não possui write.`,
								vscode.DiagnosticSeverity.Error
							)
						);
					}
				}
			}
		}

		return diagnostics;
	}

	private provideCompletions(
		document: vscode.TextDocument,
		position: vscode.Position
	): vscode.CompletionItem[] {
		const parsed = this.parsedByUri.get(document.uri.toString()) ?? parseText(document.uri, document.getText());
		const offset = offsetAt(parsed.text, position);
		const prefix = parsed.text.slice(Math.max(0, offset - 160), offset);
		const access = prefix.match(/(?:\b([A-Za-z_]\w*)\s*(->|\.)\s*)?([A-Za-z_]\w*)?$/);
		let targetClass: ParsedClass | undefined;

		if (access?.[1] === 'this') {
			targetClass = currentClass(parsed, offset);
		} else if (access?.[1]) {
			const variableName = access[1];
			const before = parsed.masked.slice(0, offset);

			for (const className of this.classes.keys()) {
				if (
					findVariablesOfClass(
						before,
						className
					).includes(variableName)
				) {
					targetClass =
						this.classes.get(className)?.[0];
				}
			}
		} else {
			targetClass = currentClass(parsed, offset);
		}

		if (!targetClass) { return []; }

		return targetClass.properties.map(property => {
			const item = new vscode.CompletionItem(property.name, vscode.CompletionItemKind.Property);
			item.detail = `__property ${property.type} ${property.name}${property.readOnly ? ' (somente leitura)' : ''}`;
			item.documentation = propertyDocumentation(property);
			item.sortText = `0_${property.name}`;
			return item;
		});
	}

	private provideHover(document: vscode.TextDocument, position: vscode.Position): vscode.Hover | undefined {
		const range = document.getWordRangeAtPosition(position);
		if (!range) { return undefined; }
		const word = document.getText(range);

		const integerBits = integerTypeBits.get(word);
		if (integerBits) {
			return new vscode.Hover(
				new vscode.MarkdownString(`**${word}** — tipo inteiro assinado de **${integerBits} bits** no C++Builder.`),
				range
			);
		}

		for (const values of this.classes.values()) {
			for (const parsedClass of values) {
				const property = parsedClass.properties.find(item => item.name === word);
				if (property) { return new vscode.Hover(propertyDocumentation(property), range); }
			}
		}

		return undefined;
	}

	private provideSemanticTokens(document: vscode.TextDocument): vscode.SemanticTokens {
		const text = document.getText();
		const parsed = this.parsedByUri.get(document.uri.toString()) ?? parseText(document.uri, text);
		const builder = new vscode.SemanticTokensBuilder(this.semanticLegend);
		const properties = parsed.classes
			.flatMap(parsedClass => parsedClass.properties)
			.sort((a, b) => offsetAt(text, a.nameRange.start) - offsetAt(text, b.nameRange.start));

		for (const property of properties) {
			builder.push(
				property.nameRange,
				'property',
				property.readOnly ? ['declaration', 'readonly'] : ['declaration']
			);
		}

		return builder.build();
	}

}
