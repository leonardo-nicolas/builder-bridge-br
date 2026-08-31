## Correção do indexador de membros de `__property`

O indexador de campos não depende mais da regex antiga `tipo + espaço + nome`, que falhava em `TFDQuery *campo`. Também deixou de descartar qualquer declaração que contivesse `(`, pois isso eliminava campos inicializados como `UnicodeString Campo = UnicodeString()`. O parser agora separa declaradores simples, preserva `*`/`&` no tipo e ignora somente declarações que realmente se parecem com métodos.

# Builder Bridge BR — alterações desta rodada

## Tree View / targets

A árvore agora contém `Configurações de Build`, construída dinamicamente de `project-info --json`.

Cada Platform contém todas as Configs realmente cadastradas no `.cbproj`. A combinação ativa global do projeto recebe a descrição `padrão`.

Menu de contexto da Config:

- Limpar → `--target <platform> <config> --clean-all`
- Make → `--target <platform> <config> --make`
- Build → `--target <platform> <config> --build`
- Definir como padrão → `--set-target <platform> <config>`

`--target` não persiste Platform/Config. `--set-target` altera as duas propriedades atomicamente.

## Units / arquivos

Na árvore do Builder Bridge BR, Unit e arquivos individuais possuem:

- Compilar
- Remover do build
- Remover do projeto

No Explorer do VS Code, `.cpp`, `.h`, `.hpp` e `.pas` continuam possuindo o submenu Builder Bridge BR, incluindo Adicionar ao projeto.

Quando a própria extensão modifica o `.cbproj`, `ProjectService.refresh()` é executado. Mudanças externas feitas pelo RAD Studio continuam dependendo do Refresh manual.

## PowerShell

A extensão procura `pwsh.exe` primeiro e guarda o caminho absoluto encontrado. Se não existir, usa o caminho absoluto do Windows PowerShell legado.

Nenhuma execução do backend usa apenas `pwsh`/`powershell` pelo nome.

## Linguagem C++Builder

Foi adicionada uma grammar injection TextMate e um provider programático complementar.

O provider não substitui o Microsoft C/C++ IntelliSense. Ele acrescenta:

- keyword highlighting;
- Property completion (`CompletionItemKind.Property`);
- hover de `__property` e `__int8/__int16/__int32/__int64`;
- semantic token `property` nas declarations;
- validação best-effort de getter/setter;
- array property signature checking;
- erro em escrita de property somente leitura quando detectável;
- validação da forma de `__closure`;
- diagnóstico para `try { ... } catch (...) { ... } __finally { ... }` como handlers diretos do mesmo `try`.

### Limitação importante

Uma extensão VS Code não consegue remover seletivamente diagnósticos produzidos por outra extensão. Portanto, se o parser interno de `ms-vscode.cpptools` ainda emitir um squiggle por alguma gramática `__property` que ele não compreende, o Builder Bridge BR não consegue filtrar apenas aquele diagnóstico sem desabilitar todos os squiggles do cpptools.

O suporte desta rodada complementa o parser com informações corretas e diagnósticos próprios; o compilador C++Builder continua sendo a autoridade final.


## Delphi-style classes e `__property`

O analisador reconhece os dois formatos abaixo como a mesma categoria de classe:

```cpp
class DELPHICLASS TPais : public TObject
```

e:

```cpp
class __declspec(delphiclass, package) TPais : public TObject
```

A validação de `__property` ignora o nível de acesso do accessor. Um `read=`/`write=` pode referenciar campo ou método `private`, `protected` ou `public`, desde que a assinatura/tipo seja compatível.

Delphi-style classes também recebem diagnóstico quando utilizadas por valor. O Builder Bridge BR considera válido o uso via ponteiro cru, referência ou smart pointer e não emite avisos de gerenciamento/liberação de ponteiros.

## Catálogo de versões C++Builder / RAD Studio

- `resources/cbversions.json` é um catálogo opcional, carregado pelo `rad-tools.ps1` a partir de `$PSScriptRoot`.
- A chave de associação é `versao_interna_studio`, comparada primeiro textualmente e depois por `Major/Minor` para tolerar valores como `19.0.0` versus `19.0`.
- Instalações conhecidas recebem `cppBuilderVersion` em `environment.rad.selected` e `environment.rad.installations[]` do `--project-info --json`.
- A extensão tipa esse objeto através de `src/models/CppBuilderVersion.ts`.
- O Quick Pick mostra o nome comercial como label, `RAD Studio <versão> · <codinome> · <ano>` como descrição e o diretório instalado como detail.
- Ausência/JSON inválido/versão ainda não catalogada não é erro: o backend e a UI voltam ao rótulo histórico `RAD Studio <versão>`.

## RAD Studio project-root commands

The project root context menu uses the RAD installations returned by `--project-info --json`.

- One RAD installation: `Abrir projeto com o RAD Studio`.
- Multiple installations: `Abrir projeto com o RAD Studio padrão` plus `Abrir projeto com outra versão do RAD Studio...`.
- The default installation is the one selected by `RAD_BDS`; if none is configured, the extension asks the user and can write `RAD_BDS` to `.env`.
- `bds.exe` is always launched by absolute path (`<rootDir>\bin\bds.exe`).
- The one-off "other version" action never changes `RAD_BDS`.
- `Make`/`Build` on the project root use the active Platform/Config already stored in the `.cbproj`.
- `Fechar projeto` is session-only and intentionally does not remove `RAD_CBPROJ` from `.env`.

VS Code menu labels contributed through `package.json` are static. Therefore the context-menu title cannot safely be rewritten at runtime to contain an arbitrary detected version such as `RAD Studio 22.0`. The selected/default version is shown in the project tooltip, status-bar tooltip and launch notification instead.

## Novo / criação de itens

O backend `rad-tools.ps1` agora aceita `--new-cpp-unit`, `--new-cpp-file`,
`--new-header-file`, `--new-delphi-unit`, `--new-virtual-folder`,
`--new-item-directory` e `--virtual-folder`. A extensão usa essas operações
para manter a criação física e a edição do `.cbproj` em uma única camada.

Uma Unit C++ criada pelo Builder Bridge usa exatamente o par case-sensitive
`Nome.cpp + Nome.h`.

Para resolver o diretório físico de uma VFOLDER, o backend percorre seus
segmentos a partir do diretório do `.cbproj` destinatário e localiza o maior
prefixo existente de forma case-insensitive. Se nenhum primeiro segmento
existir, usa a raiz física do próprio `.cbproj`. Se houver prefixo, cria os
segmentos restantes preservando exatamente o casing solicitado. Isso também
mantém o comportamento correto quando um `.groupproj` vier a conter `.cbproj`
em diretórios distintos.



## Drag-and-drop de VFOLDERs e itens

A Tree View usa `TreeDragAndDropController`. Somente `folder`, `unit`, `cpp`, `header`, `hpp` e `pascal` são fontes arrastáveis. Os únicos destinos válidos são a raiz do `.cbproj` e VFOLDERs.

O TypeScript não altera XML diretamente: ele chama `rad-tools.ps1`. VFOLDERs são referenciadas preferencialmente pelo GUID retornado por `--project-info --json`; o backend também aceita caminho virtual como fallback. Ao mover uma VFOLDER, o nó XML é reparentado sem trocar seu GUID, portanto todos os itens que apontam para esse GUID continuam associados automaticamente.

Nenhum arquivo ou diretório físico é movido pelo drag-and-drop.


## Aviso de recarregamento do RAD Studio

Após uma movimentação virtual que realmente modifica o `.cbproj`, o backend imprime uma confirmação e um aviso informando que o RAD Studio não reflete alterações externas da estrutura do Project Manager enquanto o projeto permanece aberto. A extensão também mostra a mesma orientação via `showInformationMessage()` depois do backend concluir e a Tree View do Builder Bridge ser atualizada.

O aviso não é mostrado quando o item já estava no destino solicitado e nenhuma alteração foi salva.

## 2026-08-29 — IntelliSense profundo + Defender opcional

- Novo comando contextual do root `.cbproj`: `Gerar IntelliSense pelas dependências`.
- `rad-tools.ps1 --generate-cpp-properties` agora tenta `MSBuild /pp` por Platform/Config para agregar o cbproj e todos os imports MSBuild, sem compilar.
- Caminhos de `IncludePath`, `UnitSearchPath`, `LibraryPath`, `LibPath` e `SearchPath` encontrados na árvore agregada entram como candidatos do IntelliSense; artefatos `.h/.hpp/.bpi/.lib/.a/.dcp/.bpl` também contribuem com seu diretório.
- Depois da geração a extensão tenta ativar `ms-vscode.cpptools` e executar `C_Cpp.ResetDatabase`.
- `package.json` declara `ms-vscode.cpptools` em `extensionDependencies` e `hars.CppSnippets` em `extensionPack`.
- Corrigida também a contribuição duplicada de `builderBridge.sourceExplorer` em `explorer/context`.
- Novo `WindowsDefenderService`: consulta exclusões, calcula SHA-256, valida contra `resources/rad-tools.ps1.sha256`, permite abrir o script para auditoria e, após consentimento explícito, eleva Windows PowerShell para adicionar somente `rad-tools.ps1` via `Add-MpPreference -ExclusionPath`.
- A elevação usa `-EncodedCommand` Base64 UTF-16LE apenas como transporte; não é tratada/documentada como criptografia.
- A extensão não promete nem tenta forçar cor específica do UAC; isso pertence ao Windows e ao estado de assinatura/confiança do executável elevado.

## Migração jurídica para GPL-3.0-only

Nesta entrega, os arquivos jurídicos/documentais fornecidos foram migrados da MIT para **GNU GPL v3 somente (`GPL-3.0-only`)**.

- `LICENSE.md`: texto original em inglês da GNU GPL v3, sem alterações materiais.
- `LICENSE-PT-BR.md`: tradução não oficial para português brasileiro; o inglês continua governante.
- `LEGAL-NOTICE-BR.md`: contexto informativo das Leis brasileiras nº 9.609/1998, 9.610/1998 e 9.279/1996.
- `TRANSLATION-NOTICE.md`: registra a preparação/revisão da tradução PT-BR com assistência de IA e a prevalência do texto inglês.
- `THIRD_PARTY_NOTICES.md`: separação entre o código GPL e toolchains/componentes externos.
- `CONTRIBUTING.md`: contribuições aceitas sob `GPL-3.0-only`, sem cessão geral de copyright ao mantenedor.
- `TODO.md`: inventário consolidado do que foi implementado e do que permanece pendente.
- `rad-tools.ps1`: cabeçalho SPDX, `--license en` com GPLv3 completa e `--license pt|br` com tradução não oficial + aviso jurídico brasileiro/terceiros.
- `rad-tools.ps1.sha256`: deve ser regenerado sempre que o backend for alterado, inclusive por mudanças exclusivamente jurídicas/comentários.

A GPL não pretende relicenciar RAD Studio, C++Builder, Delphi, Visual Studio Code, cpptools, SDKs ou componentes de terceiros apenas por interoperabilidade. O projeto continua evitando redistribuição de binários, bibliotecas, headers, runtimes e materiais proprietários não autorizados.

### Pendência fora dos arquivos fornecidos

O `package.json`, `package-lock.json` e os fontes TypeScript da extensão não foram fornecidos nesta etapa. Portanto, a alteração física de `"license": "GPL-3.0-only"`, a aplicação de cabeçalhos SPDX nos fontes e a auditoria final das licenças npm devem ser feitas quando esses arquivos estiverem disponíveis. A pendência está registrada no `TODO.md`.

## Personalidade C++Builder ao abrir o RAD Studio

Todas as ações `Abrir projeto com o RAD Studio`, incluindo a versão padrão e uma versão escolhida manualmente, iniciam o IDE como `bds.exe -pCBuilder <caminho-do-projeto>`. O caminho absoluto de `bds.exe` continua sendo usado.
