# Arquivos jurídicos e de governança

A raiz do projeto contém, além do código-fonte e arquivos de build da extensão:

- `LICENSE.md` — texto governante da GNU GPL v3 em inglês (`GPL-3.0-only`).
- `LICENSE-PT-BR.md` — tradução não oficial para português brasileiro; não substitui o texto governante.
- `TRANSLATION-NOTICE.md` — origem, revisão e caráter informativo da tradução.
- `LEGAL-NOTICE-BR.md` — referências jurídicas brasileiras e separação em relação a software proprietário de terceiros.
- `CONTRIBUTING.md` — política de contribuições sob `GPL-3.0-only`.
- `THIRD_PARTY_NOTICES.md` — separação de componentes externos e inventário de licenças/dependências conhecido.
- `TODO.md` — inventário `[✔️]` / `[❌]` do estado funcional e jurídico conhecido nesta conversa.
- `README.md` — documentação principal.
- `IMPLEMENTATION-NOTES.md` — notas técnicas acumuladas.
- `CHANGELOG.md` — histórico das alterações.
- `resources/rad-tools.ps1` — backend PowerShell GPL-3.0-only, com `--license en|pt|br`.
- `resources/rad-tools.ps1.sha256` — SHA-256 do backend utilizado pela verificação de integridade opcional.

O manifesto `package.json` declara `GPL-3.0-only`. Arquivos e ferramentas de terceiros mantêm suas próprias licenças; consulte `THIRD_PARTY_NOTICES.md`.

## Catálogo de versões

- `resources/cbversions.json` — catálogo opcional de versões C++Builder/RAD Studio usado pelo backend e refletido no JSON de project-info.
- `src/models/CppBuilderVersion.ts` — contrato TypeScript dos metadados do catálogo e helpers de apresentação com fallback.
