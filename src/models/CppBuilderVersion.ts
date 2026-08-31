// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Builder Bridge BR contributors

export interface VersaoCppBuilder
{
    ano_lancamento: number;
    nome_comercial: string;
    codinome: string;
    versao_interna_studio?: string | null;
    observacoes?: string | null;
}

export function formatRadStudioDisplayName(
    studioVersion: string,
    versionInfo?: VersaoCppBuilder | null
): string {
    return versionInfo?.nome_comercial?.trim()
        ? versionInfo.nome_comercial.trim()
        : `RAD Studio ${studioVersion}`;
}

export function formatRadStudioVersionDescription(
    studioVersion: string,
    versionInfo?: VersaoCppBuilder | null,
    isDefault = false
): string | undefined {
    const parts: string[] = [];

    if (versionInfo) {
        parts.push(`RAD Studio ${studioVersion}`);

        if (versionInfo.codinome?.trim()) {
            parts.push(versionInfo.codinome.trim());
        }

        if (Number.isFinite(versionInfo.ano_lancamento)) {
            parts.push(String(versionInfo.ano_lancamento));
        }
    }

    if (isDefault) {
        parts.push('padrão');
    }

    return parts.length > 0 ? parts.join(' · ') : undefined;
}
