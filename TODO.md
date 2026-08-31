# TODO — Builder Bridge BR

Legenda:

- `[✔️]` implementado no Builder Bridge BR / `rad-tools.ps1` ao longo deste trabalho;
- `[❌]` ainda pendente, incompleto ou aguardando validação/etapa futura.


**Resumo atual:** `190` itens `[✔️]` e `42` itens `[❌]`. Sujeito a novas atualuizações por commit.


## Licenciamento, copyright e distribuição

- [✔️] Escolha da licença principal **GNU GPL v3 somente (`GPL-3.0-only`)**.
- [✔️] `LICENSE.md` com o texto original em inglês da GNU GPL v3.
- [✔️] `LICENSE-PT-BR.md` com tradução não oficial em português brasileiro e aviso de prevalência do texto inglês.
- [✔️] `LEGAL-NOTICE-BR.md` com referências informativas às Leis brasileiras nº 9.609/1998, 9.610/1998 e 9.279/1996.
- [✔️] `CONTRIBUTING.md` exigindo contribuições sob `GPL-3.0-only` e direito de contribuição.
- [✔️] `THIRD_PARTY_NOTICES.md` separando o código GPL dos produtos/toolchains/componentes de terceiros.
- [✔️] `rad-tools.ps1` com `SPDX-License-Identifier: GPL-3.0-only`.
- [✔️] `rad-tools.ps1 --license en` exibindo GPLv3 e avisos do projeto/terceiros.
- [✔️] `rad-tools.ps1 --license pt|br` exibindo tradução não oficial PT-BR e contexto jurídico brasileiro.
- [✔️] SHA-256 do `rad-tools.ps1` regenerado após a mudança de licença.
- [✔️] `package.json` real da extensão alterado para `"license": "GPL-3.0-only"`.
- [✔️] Cabeçalhos `SPDX-License-Identifier: GPL-3.0-only` aplicados aos fontes TypeScript/JavaScript em que comentários são válidos; JSON/grammar permanecem sem comentários para preservar o formato.
- [✔️] Inventário de metadados de licença do `package-lock.json` realizado e documentado em `THIRD_PARTY_NOTICES.md`.
- [✔️] `TRANSLATION-NOTICE.md` documentando separadamente a tradução PT-BR não oficial e a assistência do ChatGPT/OpenAI, sem alterar o texto governante da GPL.
- [✔️] `FILES.md` documentando os arquivos jurídicos/técnicos relevantes do pacote.
- [✔️] Banner SPDX/GPL configurado no bundle gerado pelo `esbuild`.
- [✔️] Migração de MIT para GPL-3.0-only realizada antes de qualquer publicação no GitHub/Marketplace, evitando releases públicos anteriores sob MIT.
- [❌] Auditar o `.vsix`/bundle final efetivamente distribuído antes do primeiro release público e confirmar todos os notices/licenças dos arquivos que realmente entrarem no artefato.
- [❌] Definir e validar o campo `repository`/URL de fonte pública no `package.json` antes do primeiro `.vsix` público, para facilitar o cumprimento da GPL ao distribuir binários/bundles.
- [❌] Publicar o primeiro repositório público no GitHub.
- [❌] Publicar o primeiro release na VS Code Marketplace.

## PowerShell / backend

- [✔️] `rad-tools.ps1` como backend das operações da extensão.
- [✔️] UTF-8 configurado para entrada/saída e preservação de caracteres no PowerShell 7+.
- [✔️] Compatibilidade mínima com Windows PowerShell 5.1, com preferência pelo PowerShell 7+.
- [✔️] Resolução do executável PowerShell por caminho absoluto.
- [✔️] Fallback de `pwsh.exe` para Windows PowerShell quando PowerShell 7+ não existir.
- [✔️] `.env` carregado com prioridade sobre ambiente anterior, preservando CLI como prioridade final.
- [✔️] `RAD_BDS`, `RAD_CBPROJ` e contexto de `RAD_GROUPPROJ`.
- [✔️] Backups timestampados antes de mutações no `.cbproj`.
- [✔️] Logs humanos `[ RAD ]`, `[ O K ]`, `[WARN ]`, `[ERROR]`.
- [✔️] `--project-info --json` para consumo estruturado pela extensão.
- [✔️] `--help` e exemplos de uso.
- [✔️] `--license` independente de projeto/RAD instalado.
- [✔️] `--rad-versions` para listar todas as instalações do RAD Studio/C++Builder detectadas sem exigir `.cbproj`.
- [✔️] `--rad-versions --json` retornando contrato JSON no mesmo estilo de `--project-info --json`, sem exigir projeto.
- [✔️] `--rad-versions` em modo humano exibindo tabela completa das instalações detectadas e metadados amigáveis quando disponíveis.
- [✔️] Leitura opcional de `cbversions.json` a partir de `$PSScriptRoot`; ausência, JSON inválido ou versão desconhecida não bloqueiam a descoberta normal.
- [✔️] `--project-info` e `--project-info --json` enriquecidos com metadados do catálogo quando a versão é conhecida.
- [❌] Testes de unidade para o `rad-tools.ps1`.

## Descoberta de RAD Studio

- [✔️] Uso de `RAD_BDS` explícito quando configurado.
- [✔️] Descoberta por `BDS`/Registro/Program Files quando necessário.
- [✔️] Validação de `rsvars.bat`.
- [✔️] Detecção de uma instalação única sem perguntar ao usuário.
- [✔️] Rejeição de escolha arbitrária quando existem múltiplas instalações sem preferência.
- [✔️] Abertura do `.cbproj` no RAD Studio por caminho absoluto de `bds.exe`.
- [✔️] Menu para abrir com a versão padrão/configurada do RAD Studio.
- [✔️] Menu para escolher outra versão do RAD Studio quando há mais de uma instalação.
- [✔️] Quick Pick “Abrir com outra versão” enriquecido com nome comercial, versão interna, codinome, ano, caminho e indicação de padrão quando o catálogo conhece a versão.
- [✔️] Abertura tanto da versão padrão quanto da versão escolhida manualmente passa `-pCBuilder` imediatamente após `bds.exe`.
- [✔️] Catálogo opcional `resources/cbversions.json` mapeando versão interna do Studio para nome comercial do C++Builder, codinome, ano e observações.
- [✔️] `src/models/CppBuilderVersion.ts` (`VersaoCppBuilder`) usado pela extensão para representar os dados do catálogo.
- [✔️] Catálogo atual cobre a linha histórica fornecida, de C++Builder 1 até C++Builder 13 Florence, quando existe informação suficiente para mapeamento.
- [✔️] Versões futuras/instalações não presentes no `cbversions.json` continuam aparecendo no formato legado `RAD Studio X`, sem erro funcional.
- [✔️] `rad-tools.ps1` enriquecendo listagens humanas e `--project-info --json` com o catálogo, com fallback transparente quando o arquivo/versão não existe.
- [✔️] Quick Pick de versões do RAD Studio exibindo nome comercial + versão interna + codinome + ano, mantendo o formato antigo para versões futuras não catalogadas.
- [✔️] A escolha “outra versão” não altera automaticamente `RAD_BDS`.
- [✔️] Abertura pelo `bds.exe -pCBuilder <projeto>` para carregar explicitamente a personalidade/splash do C++Builder.
- [❌] Implementar árvore real de `.groupproj` com múltiplos `.cbproj` filhos e seleção visual completa da versão/projeto por filho.

## Build, clean e execução

- [✔️] `--clean` removendo artefatos de build sem remover todos os `.obj`.
- [✔️] `--clean-all` removendo também `.obj`.
- [✔️] `--make` via MSBuild `/t:Make`.
- [✔️] `--build` via MSBuild `/t:Build`.
- [✔️] `--code-file`/MakeOne para compilar uma unidade C++ individual registrada.
- [✔️] `--run` para executar o `.exe` após Make/Build sem debugger.
- [✔️] `--verbose` com saída completa do MSBuild.
- [✔️] Log de warnings em `.vscode/rad-tools-warnings.log`.
- [✔️] Detecção/apresentação de compilador/linker em uso.
- [✔️] Respeito a `BCC_UseClassicCompiler=true|false` para BCC32/BCC32C.
- [✔️] Quando `BCC_UseClassicCompiler` está ausente, deixar os targets da versão RAD decidirem.
- [✔️] `--target <Platform> <Config>` para executar ação sem persistir o target padrão.
- [✔️] `--set-target <Platform> <Config>` para persistir Platform+Config ativas no `.cbproj`.
- [✔️] Árvore de Configurações de Build no Project Manager com Platform/Config e compilador/debug info.
- [✔️] Context menu da configuração: Limpar, Make, Build e Definir como padrão.

## Delphi dentro de projeto C++Builder

- [✔️] Detecção de Units Delphi registradas no `.cbproj`.
- [✔️] Pré-compilação de `.pas` com DCC antes do C++ quando necessário.
- [✔️] Geração de HPP/OBJ para interoperabilidade Delphi → C++.
- [✔️] `--generate-delphi-hpp` para Unit Delphi standalone ou registrada.
- [✔️] Mapeamentos de DCC para plataformas principais.
- [❌] Validar todos os mapeamentos DCC de plataformas menos comuns em instalações reais atuais do RAD Studio.
- [❌] Depuração source-level mista C++/Delphi dentro do VS Code.

## Gerenciamento de arquivos do projeto

- [✔️] `--add-code-file` para `.cpp`, `.h`, `.hpp` e `.pas`.
- [✔️] `--remove-code-file` sem apagar arquivo físico.
- [✔️] `--remove-code-from-build` preservando item visual e removendo participação em build.
- [✔️] Restaurar ao build ao adicionar novamente quando aplicável.
- [✔️] Unidades C++ agrupadas como `.cpp + .h` quando a estrutura do `.cbproj` representa uma Unit.
- [✔️] `.hpp` standalone não é forçado a virar Unit.
- [✔️] `.cpp` standalone permitido.
- [✔️] Headers standalone registrados sem compilação independente.
- [✔️] Menus de Explorer para adicionar, compilar, remover do build e remover do projeto.
- [✔️] Multi-select para operações de adição/remoção onde aplicável.

## Criação de novos itens

- [✔️] `Novo → Unit C++` criando `.cpp` + `.h` com templates C++Builder definidos.
- [✔️] Nome da Unit preservado case-sensitive no arquivo, include e header guard.
- [✔️] `Novo → Código C++` standalone.
- [✔️] `Novo → Arquivo Header` com escolha `.h` ou `.hpp`.
- [✔️] `Novo → Unit Delphi (.pas)` com template `unit ...; interface; implementation; end.`.
- [✔️] Novos arquivos são adicionados automaticamente ao `.cbproj`.
- [✔️] Menu `Novo` no root do `.cbproj`.
- [✔️] Menu `Novo` nas Virtual Folders.
- [✔️] Menu `Novo` no Explorer para pastas dentro da raiz do projeto.
- [✔️] Proteção contra sobrescrever arquivo existente.

## Virtual Folders

- [✔️] Leitura de `ProjectExtensions/VFOLDERS`.
- [✔️] Exibição de VFOLDERs vazias no Project Manager.
- [✔️] Associação de itens ao GUID da VFOLDER.
- [✔️] Criação de nova VFOLDER com GUID.
- [✔️] Criação de pasta física correspondente para VFOLDER raiz nova.
- [✔️] Criação de subpasta física quando existe um prefixo físico da árvore virtual.
- [✔️] Busca do maior prefixo físico existente de forma case-insensitive.
- [✔️] Criação de novos segmentos preservando o case solicitado.
- [✔️] Se nenhum primeiro segmento físico existir, fallback para a raiz física do `.cbproj` destinatário.
- [✔️] Arquivo criado em VFOLDER puramente lógica pode permanecer fisicamente na raiz do `.cbproj` e virtualmente na VFOLDER.
- [✔️] Base física sempre derivada do `.cbproj` destinatário, preparando o comportamento para múltiplos projetos em `groupproj`.

## Drag & Drop no Project Manager do VS Code

- [✔️] `TreeDragAndDropController` registrado na Tree View.
- [✔️] Payload interno JSON estável, sem depender de `instanceof ProjectTreeItem` após o drop.
- [✔️] MIME próprio `application/vnd.builder-bridge-br.project-items+json` e suporte ao MIME interno da Tree View para o DnD.
- [✔️] `ownerProjectPath` transportado por item para que a mutação seja aplicada somente ao `.cbproj` proprietário.
- [✔️] IDs estáveis nos nós da árvore.
- [✔️] Logs `[DnD] handleDrag`, `[DnD] handleDrop` e projeto afetado.
- [✔️] Arrastar arquivo/Unit da raiz do `.cbproj` para VFOLDER.
- [✔️] Arrastar arquivo/Unit de uma VFOLDER para outra VFOLDER.
- [✔️] Arrastar arquivo/Unit de VFOLDER para raiz visual do `.cbproj`.
- [✔️] Arrastar VFOLDER para outra VFOLDER preservando seu GUID.
- [✔️] Arrastar VFOLDER de volta à raiz do projeto.
- [✔️] Bloqueio de mover VFOLDER para dentro dela própria/descendente.
- [✔️] DnD muda somente a estrutura virtual do `.cbproj`; arquivos físicos não são movidos.
- [✔️] Backend seleciona o `.cbproj` proprietário do item para a mutação.
- [✔️] Aviso de sucesso após movimentação.
- [✔️] Aviso no VS Code e no PowerShell informando que o RAD Studio aberto pode exigir fechar/reabrir o projeto para refletir a estrutura no Project Manager.
- [✔️] Bug PowerShell `$matches`/`$Matches` corrigido na resolução de item.
- [❌] DnD entre `.cbproj` diferentes dentro de uma árvore real de `.groupproj`; atualmente a movimentação cruzada deve continuar bloqueada até existir semântica explícita de transferência entre projetos.
- [❌] Drag & Drop direto do Explorer físico do VS Code para a Tree View do Builder Bridge (adicionar ao projeto ou somente alterar a VFOLDER conforme o arquivo já pertença ou não ao `.cbproj`).
- [❌] Forçar o Project Manager interno do RAD Studio a recarregar `.cbproj` alterado externamente; não foi identificada API pública confiável e o RAD mantém a estrutura em memória.

## Project Manager / UI do VS Code

- [✔️] View Container própria na Activity Bar.
- [✔️] Tree View nativa, sem WebView para o Project Manager.
- [✔️] Welcome View quando nenhum projeto está selecionado.
- [✔️] Seleção de `.cbproj` e persistência em `RAD_CBPROJ` no `.env`.
- [✔️] Status bar exibindo projeto e Platform/Config ativas.
- [✔️] Root do `.cbproj` abrindo o próprio arquivo de projeto.
- [✔️] Context menu no root: Fechar projeto, Make, Build, abrir no RAD Studio, Novo, gerar IntelliSense pelas dependências.
- [✔️] `Fechar projeto` fecha apenas o estado da sessão da extensão e preserva `RAD_CBPROJ` no `.env`.
- [✔️] Abertura pela versão RAD padrão/configurada e escolha avulsa de outra versão diretamente pelo root do projeto.
- [✔️] Tooltips/mensagens de abertura podem usar os nomes amigáveis do `cbversions.json`, com fallback para `RAD Studio X`.
- [✔️] Make/Build do root disponíveis somente para `.cbproj`.
- [✔️] Refresh automático após mutações feitas pelo próprio Builder Bridge.
- [✔️] Refresh manual para mudanças externas realizadas pelo RAD Studio, por decisão de design.
- [❌] Carregamento efetivo de `.groupproj` como root com vários projetos filhos e todos os context menus por projeto.
- [❌] Menu específico no Explorer do VS Code ao clicar diretamente em um arquivo `.cbproj`; hoje os menus principais de projeto estão na Tree View do Builder Bridge.

## IntelliSense C/C++

- [✔️] `--generate-cpp-properties` / `-CP` gerando `.vscode/c_cpp_properties.json`.
- [✔️] Comando de contexto `Gerar IntelliSense pelas dependências` disponível somente no root de `.cbproj`.
- [✔️] Geração de `.vscode/embarcadero_compat.h`.
- [✔️] Backup de configurações IntelliSense existentes.
- [✔️] Uma configuração por Platform × Config.
- [✔️] Uso do ambiente real de `rsvars.bat`/RAD selecionado.
- [✔️] Inclusão do workspace e caminhos do BDS.
- [✔️] Fallback recursivo `/**` para dependências externas onde útil.
- [✔️] Leitura profunda da árvore MSBuild via `/pp` para descobrir `.props`/`.targets` e paths de componentes.
- [✔️] Coleta de propriedades como IncludePath, UnitSearchPath, LibraryPath, LibPath e SearchPath.
- [✔️] Uso de artefatos `.h/.hpp/.bpi/.lib/.a/.dcp/.bpl` como pistas de diretório.
- [✔️] Após geração pela extensão, tentativa de ativar `ms-vscode.cpptools` e executar `C_Cpp.ResetDatabase`.
- [✔️] Correções de StrictMode encontradas durante a execução (`AllowEmptyCollection`, propriedades opcionais do ambiente, `${default}` literal).
- [✔️] Correção do conflito entre `${default}` do `c_cpp_properties.json` e expansão de variável do PowerShell, preservando o valor literal esperado pelo cpptools.
- [❌] Confirmar em teste real que a geração profunda conclui sem novos erros após as últimas correções do `rad-tools.ps1`.
- [❌] Auditar qualidade/volume dos paths encontrados em projetos grandes com FastReport, TMS, IPWorks, Boost e outros componentes reais.


## Suporte de linguagem C++Builder

- [✔️] Grammar injection/TextMate para palavras-chave C++Builder/Embarcadero.
- [✔️] Destaque de `__published`, `__automated`, `__closure`, `__classmethod`, `__msfastcall`, `__msreturn`, `__thread`, `__pascal`, `_pascal`, `__classid`, `__delphirtti`, `__dispid`, `__rtti`, `__declspec`, `__interface`, imports/exports, tipos `__int*`, `typeof`, `__property`, `__finally` e atributos relacionados.
- [✔️] Reconhecimento de `DELPHICLASS`/`__declspec(delphiclass, package)` sem tratar a macro como nome da classe.
- [✔️] Diagnósticos complementares de `__property`.
- [✔️] Getters/setters podem ser privados, protegidos ou públicos; a visibilidade não invalida o accessor.
- [✔️] Accessor por campo ou método validado por tipo/assinatura.
- [✔️] Setters com `noexcept` e qualificadores comuns reconhecidos.
- [✔️] Setter por valor `const Tipo` aceito quando semanticamente compatível.
- [✔️] Array properties com validação dos índices e parâmetro final de valor.
- [✔️] Completion/hover de properties.
- [✔️] Semantic tokens de properties/readonly.
- [✔️] Diagnóstico de tentativa de escrita em property readonly em casos detectáveis.
- [✔️] Inferência simples de propriedades via ponteiro cru, `unique_ptr`, `shared_ptr` e `make_unique`.
- [✔️] Diagnósticos complementares para forma típica de `__closure`.
- [✔️] Diagnóstico para `try/catch/__finally` direto incompatível.
- [✔️] Regra para `DELPHICLASS`: rejeitar instanciação por valor e aceitar ponteiro/referência/smart pointer.
- [✔️] Sem avisos paternalistas sobre `delete`/liberação de raw pointer.
- [✔️] Indexador de campos atualizado para ponteiros `Tipo *campo`, inicializadores e declarações comuns.
- [✔️] Correção de falso “getter/setter não encontrado” em campos ponteiro como `TFDQuery *campo`.
- [✔️] Declarações de campos contendo inicializadores/parênteses deixaram de ser descartadas apenas por conter `(`.
- [✔️] Parser de classes ignora corretamente macros/atributos `DELPHICLASS` e `__declspec(delphiclass, package)` ao determinar o nome real da classe.
- [❌] Substituir a análise regex/error-tolerant por parser/AST C++ completo com semântica equivalente ao compilador Embarcadero.
- [❌] Eliminar seletivamente squiggles incorretos produzidos pelo `ms-vscode.cpptools`; a API pública do VS Code não permite filtrar diagnósticos de outra extensão individualmente.

## Dependências de extensões VS Code

- [✔️] Decisão de usar `ms-vscode.cpptools` como `extensionDependencies`.
- [✔️] Decisão de usar `hars.CppSnippets` como `extensionPack`.
- [✔️] Correção da contribuição duplicada do submenu `builderBridge.sourceExplorer` em `explorer/context` na versão de projeto em que isso foi implementado.
- [✔️] `package.json` final confirma `extensionDependencies: ["ms-vscode.cpptools"]` e `extensionPack: ["hars.CppSnippets"]`.

## Microsoft Defender / segurança

- [✔️] Verificação opcional, na inicialização, de exclusão do `rad-tools.ps1` no Microsoft Defender.
- [✔️] Usuário pode recusar; não é requisito para funcionamento do Builder Bridge.
- [✔️] Exclusão limitada ao arquivo `rad-tools.ps1`, não ao workspace inteiro.
- [✔️] SHA-256 empacotado e verificado antes de oferecer a exclusão.
- [✔️] Se o SHA-256 atual do `rad-tools.ps1` divergir do `.sha256` empacotado, a extensão bloqueia a sugestão automática de exclusão.
- [✔️] Opção de abrir o código para auditoria antes da elevação.
- [✔️] Uso de `Add-MpPreference -ExclusionPath` após consentimento explícito.
- [✔️] Elevação via Windows PowerShell/`RunAs`.
- [✔️] `-EncodedCommand` em Base64 UTF-16LE usado apenas como codificação/transporte, sem chamá-lo de criptografia.
- [✔️] Sem tentativa de falsificar cor/identidade do UAC; aparência do prompt é controlada pelo Windows.
- [✔️] SHA-256 desta entrega jurídica atualizado juntamente com o `rad-tools.ps1`.
- [❌] Assinar digitalmente releases/VSIX/artefatos com certificado de code signing/reputação de publisher.

## `.groupproj` / múltiplos projetos

- [✔️] Backend e modelos já carregam contexto de `RAD_GROUPPROJ` e preservam o conceito de `.cbproj` proprietário nas operações.
- [✔️] Operações de DnD/criação foram desenhadas para receber explicitamente o `.cbproj` destinatário, evitando usar a raiz do grupo por engano.
- [❌] Parsear efetivamente um `.groupproj` e montar a árvore completa com todos os `.cbproj` filhos.
- [❌] Mostrar cada `.cbproj` filho com suas próprias VFOLDERs, arquivos e Configurações de Build.
- [❌] Seleção/indicação de projeto principal dentro da árvore do `.groupproj`.
- [❌] Aplicar menus `Novo`, Make/Build, RAD Studio e IntelliSense por `.cbproj` filho na árvore de grupo.
- [❌] Definir UX e semântica de transferência de arquivo/Unit entre `.cbproj` diferentes por Drag & Drop.

## Empacotamento / publicação

- [❌] Implementar empacotamento do executável final do projeto `.cbproj` com descoberta controlada de DLL/BPL necessárias.
- [❌] Criar staging de distribuição sem copiar indiscriminadamente componentes proprietários/não redistribuíveis.
- [❌] Integração opcional com 7-Zip para geração de pacote `.7z`.
- [❌] Gerar e auditar o `.vsix` final do Builder Bridge BR.
- [❌] Automatizar build/release versionado do VSIX.
- [❌] Publicar repositório GitHub e releases.
- [❌] Publicar na VS Code Marketplace.

## Debugger

- [❌] Backend DAP/LLDB estável para BCC64 Win64/DWARF4.
- [❌] Backend estável para BCC64X/Win64x PDB/COFF.
- [❌] Solução de debugging VS Code para Win32/TDS.
- [❌] Mixed-mode debugging C++ + Delphi.
- [✔️] Possibilidade de abrir projeto/aplicação no RAD Studio continua sendo a rota para recursos proprietários ainda não implementados no VS Code.

## Testes e qualidade

- [✔️] Diversas validações reais do `rad-tools.ps1` em Windows foram feitas durante o desenvolvimento, incluindo MakeOne, criação de Units, VFOLDER e Drag & Drop.
- [✔️] Drag & Drop foi validado até a alteração correta do `.cbproj`.
- [✔️] Confirmado comportamento do RAD Studio de não atualizar automaticamente a estrutura do Project Manager após mudança externa do `.cbproj`; aviso implementado.
- [✔️] Criação de Unit C++ pelo backend validada no RAD Studio, aparecendo como Unit agrupada e dentro da VFOLDER esperada.
- [❌] Validar `--rad-versions` e `--rad-versions --json` em máquinas com 0, 1 e múltiplas versões do RAD Studio.
- [❌] Validar a UI enriquecida do `cbversions.json` com versões conhecidas e com uma versão futura não catalogada.
- [❌] Testar abertura `bds.exe -pCBuilder` em versões antigas e atuais suportadas.
- [❌] Criar suíte automatizada de testes unitários do parser de `.cbproj` e das mutações XML.
- [❌] Criar fixtures com múltiplas versões/formatações reais de `.cbproj` e `.groupproj`.
- [❌] CI pública para Windows executando lint/TypeScript/testes sem depender de toolchain proprietário.
- [❌] Matriz de testes manuais documentada para RAD Studio 10.4/11/12/13 e toolchains clássicos/modernos conforme suporte real desejado.
- [❌] Testes de unidade para a extensão do VS Code.
