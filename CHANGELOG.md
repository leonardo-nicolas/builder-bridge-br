## __property — campos read/write


## Migração para GPL-3.0-only

- Licença do código próprio alterada de MIT para **GNU GPL v3 somente (`GPL-3.0-only`)** antes do primeiro release público.
- `LICENSE.md` agora contém o texto oficial em inglês da GNU GPL v3; `LICENSE-PT-BR.md` contém tradução não oficial para português brasileiro, sem substituir o texto governante em inglês.
- `rad-tools.ps1` passou a trazer cabeçalho SPDX/copyright e `--license en|pt|br` com a GPLv3 e avisos complementares.
- SHA-256 do backend regenerado para acompanhar a verificação de integridade usada pelo fluxo opcional do Microsoft Defender.
- Adicionados `CONTRIBUTING.md`, `THIRD_PARTY_NOTICES.md`, `LEGAL-NOTICE-BR.md`, `TRANSLATION-NOTICE.md` e `TODO.md`.
- `package.json` e o pacote raiz do `package-lock.json` agora declaram `GPL-3.0-only`.
- Fontes TypeScript/JavaScript próprios receberam identificadores SPDX; builds futuros do esbuild incluem banner GPL no bundle.

- Corrigido o parser de membros para reconhecer campos ponteiro no estilo comum do C++Builder (`Tipo *campo` e `Tipo* campo`).
- Campos com inicializador (`Tipo campo = Tipo()` e `Tipo campo{}`) deixam de ser confundidos com métodos.
- Declarações múltiplas simples (`int A, B, *C;`) passam a ser indexadas individualmente.
- A validação de `read=`/`write=` continua independente de `private`/`protected`/`public`.

## Aviso após movimentação virtual

- O Drag & Drop do Project Manager agora confirma a movimentação no VS Code e avisa que o RAD Studio precisa fechar/reabrir o mesmo projeto para atualizar seu Project Manager.
- O `rad-tools.ps1` exibe o mesmo aviso quando a movimentação é executada diretamente pelo terminal.
- O aviso só é emitido quando a movimentação realmente alterou o `.cbproj`; operações sem mudança não anunciam sucesso falso.


## Drag & Drop - correção

- Corrigido o MIME do TreeDragAndDropController para seguir o sample oficial do VS Code.
- IDs estáveis adicionados aos itens da Tree View.
- Logs [DnD] adicionados ao canal Saída > Builder Bridge BR.

# Change Log

### Drag-and-drop no Project Manager

- Itens/Units podem ser arrastados da raiz para VFOLDERs, entre VFOLDERs e de volta para a raiz.
- VFOLDERs/subpastas podem ser reparentadas por drag-and-drop, preservando seus GUIDs.
- O drag-and-drop altera somente a organização virtual do `.cbproj`; arquivos e diretórios físicos não são movidos.
- O `rad-tools.ps1` é o backend das operações através de `--move-project-item`, `--move-virtual-folder`, `--to-virtual-folder` e `--to-project-root`.


## 0.0.1

- Estrutura inicial do Builder Bridge BR.
- Integração com `resources/rad-tools.ps1`.
- Leitura de `--project-info --json`.
- Project Manager nativo na Activity Bar do VS Code.
- Seleção do projeto principal e persistência de `RAD_CBPROJ` no `.env`.
- Carregamento automático do projeto principal definido no `.env` ao abrir o Workspace.
- Status bar com projeto e Platform/Config ativas.
- Refresh manual do `.cbproj`, sem watcher automático.
- Exibição de Virtual Folders.
- Units C++ exibidas como um item único, com ações separadas para abrir CPP e Header.
- Exibição de arquivos C++, headers, HPP e Pascal individuais.

## Em desenvolvimento — Targets e suporte de linguagem C++Builder

- Adicionada árvore `Configurações de Build` com Platforms e Configs do `.cbproj`.
- Target padrão destacado na árvore.
- Menu de contexto de Config: Limpar, Make, Build e Definir como padrão.
- `rad-tools.ps1` ganhou `--target <platform> <config>` (runtime sem persistência) e `--set-target <platform> <config>` (persistência atômica).
- Units e arquivos da árvore ganharam Compilar, Remover do build e Remover do projeto.
- Menu equivalente mantido no Explorer para `.cpp`, `.h`, `.hpp` e `.pas`.
- A extensão agora resolve `pwsh.exe` para caminho absoluto; se não existir, usa `powershell.exe` legado também por caminho absoluto.
- Adicionada grammar injection para palavras-chave específicas do C++Builder.
- Adicionado suporte experimental de linguagem para `__property`, `__closure`, `__finally` e tipos `__int8/__int16/__int32/__int64`.
- `__property` aparece como Property no autocomplete, com indicação de somente leitura e validação best-effort de getter/setter/array property.


### Correções do analisador C++Builder

- Corrigido reconhecimento de classes declaradas como `class DELPHICLASS Nome` e `class __declspec(delphiclass, package) Nome`.
- Accessors de `__property` agora são procurados em membros `private`, `protected` e `public` sem distinção.
- Métodos getter/setter com `__fastcall`, `noexcept`, `const`, `override` e `final` passam a ser reconhecidos pelo analisador.
- Campos privados usados por `read=`/`write=` não são mais confundidos com o rótulo `private:`.
- Adicionado diagnóstico para uso por valor de Delphi-style classes; a extensão exige ponteiro ou smart pointer para instâncias desse tipo.
- Macros como `DELPHICLASS`, `PASCALIMPLEMENTATION`, `PACKAGE` e relacionadas agora recebem destaque sintático próprio.


## Project root context menu

- Added context actions on the `.cbproj` root in the Builder Bridge BR tree:
  - Fechar projeto;
  - Make using the active Platform/Config;
  - Build using the active Platform/Config;
  - open with the only installed RAD Studio;
  - open with the configured/default RAD Studio when several versions are installed;
  - open once with another installed RAD Studio version.
- When multiple RAD Studio installations exist and no `RAD_BDS` is configured, choosing the default RAD Studio can persist `RAD_BDS` into the workspace `.env`.
- RAD Studio is launched through the absolute `bds.exe` path from the selected installation.
- Closing a project affects only the current VS Code extension session; `RAD_CBPROJ` remains configured in `.env`.
- Added separate context command wiring for a future `.groupproj` root; Make/Build are intentionally restricted to `.cbproj` roots.
## Correção — resolução física de Virtual Folders

- criação de arquivos em VFOLDER agora usa sempre o diretório do `.cbproj` destinatário como base;
- procura o maior prefixo físico existente do caminho virtual de forma case-insensitive;
- quando nenhum primeiro segmento existe fisicamente, cria o arquivo na raiz do `.cbproj` sem materializar a árvore virtual;
- quando existe um prefixo físico, cria as subpastas restantes preservando exatamente o case informado;
- corrigido falso erro de contenção quando o diretório de destino era exatamente a própria raiz do `.cbproj`.

## Em desenvolvimento — criação de itens

- submenu **Novo** no root do `.cbproj` e em Virtual Folders do Project Manager;
- mesmo submenu dentro de **Builder Bridge BR** ao clicar em pastas no Explorer;
- criação de Unit C++ (`.cpp + .h`) com template C++Builder;
- criação de `.cpp`, `.h`, `.hpp` e Unit Delphi `.pas`;
- os novos arquivos são cadastrados automaticamente no `.cbproj`;
- criação de VFOLDERs, inclusive aninhadas, com pasta física quando aplicável;
- Virtual Folders vazias agora também aparecem na árvore do Builder Bridge BR.


### Drag & Drop do Project Manager

- Corrigido o transporte interno do Drag & Drop usando payload JSON próprio, sem depender de `instanceof`/identidade dos `TreeItem`.
- Adicionado fallback para o MIME automático `application/vnd.code.tree.builderbridge.projectmanager` do VS Code.
- Nós da árvore agora recebem ID estável, referência ao pai e ao `.cbproj` proprietário antes de serem entregues ao VS Code.
- A movimentação é escopada ao `.cbproj` proprietário do item; a infraestrutura já impede mover VFOLDER/arquivo virtualmente entre dois `.cbproj` diferentes.
- Em futuro `.groupproj`, o backend recebe `--project` apontando apenas para o `.cbproj` filho afetado.

## 0.0.1 — 2026-08-29

- Adicionado `Gerar IntelliSense pelas dependências` ao menu contextual do `.cbproj`.
- `rad-tools.ps1 --generate-cpp-properties` passa a analisar a árvore MSBuild agregada com `/pp` por Platform/Config e coletar paths de dependências/componentes.
- Após gerar `c_cpp_properties.json`, o Builder Bridge tenta reiniciar a base do Microsoft C/C++ IntelliSense.
- Adicionada verificação opcional de exclusão do `rad-tools.ps1` no Microsoft Defender, sempre com consentimento explícito, SHA-256 e opção de auditoria do código.
- Adicionados `ms-vscode.cpptools` como dependência e `hars.CppSnippets` ao extension pack.
- Corrigida contribuição duplicada do submenu do Explorer.
## Catálogo amigável de versões do RAD Studio / C++Builder

- Adicionado `resources/cbversions.json` como catálogo opcional de versões.
- `rad-tools.ps1` passa a enriquecer listagens de instalações e `--project-info --json` com nome comercial do C++Builder, codinome e ano quando a versão interna estiver catalogada.
- Quick Pick de abertura com outra versão passa a exibir, por exemplo, `C++Builder 10.2 Tokyo` / `RAD Studio 19.0 · Godzilla · 2017`.
- Se o catálogo não existir, estiver inválido ou a versão instalada for mais nova que o catálogo, o comportamento antigo `RAD Studio <versão>` é preservado.


## 2026-08-30 — Abertura do RAD Studio na personalidade C++Builder

- A abertura de `.cbproj`/`.groupproj` pelo Builder Bridge BR agora executa `bds.exe -pCBuilder <projeto>`, forçando a personalidade C++Builder antes do caminho do projeto.
