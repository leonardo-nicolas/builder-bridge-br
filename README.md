# Builder Bridge BR

> Integração open source entre **Visual Studio Code** e projetos **Embarcadero C++Builder® / RAD Studio™**, mantendo o toolchain proprietário instalado separadamente na máquina do usuário.

O **Builder Bridge BR** nasce para permitir que o Visual Studio Code seja usado como ambiente principal de edição, navegação, automação e, progressivamente, depuração de projetos C++Builder, sem tentar substituir o RAD Studio onde ele ainda é necessário.

O projeto é focado **exclusivamente em Windows**, pois o RAD Studio/C++Builder e seus toolchains de desenvolvimento são produtos voltados ao ambiente Windows.

Atualmente, o núcleo funcional do projeto é o:

```text
rad-tools.ps1
```

Ele atua como backend de automação para projetos `.cbproj` e é consumido pela extensão **Builder Bridge BR** para Visual Studio Code.

---

## Objetivo

A arquitetura pretendida é simples:

```text
Visual Studio Code
        |
        |  Builder Bridge BR
        |
        +--> lê e gerencia o .cbproj
        +--> seleciona Platform / Config
        +--> executa Make / Build
        +--> gerencia arquivos do projeto
        +--> gera IntelliSense
        +--> identifica targets depuráveis
        +--> futuramente inicia o debugger adequado
        |
        v
RAD Studio / C++Builder instalado separadamente
        |
        +--> MSBuild targets
        +--> BCC32 / BCC32C
        +--> BCC64 / BCC64X
        +--> DCC
        +--> ILINK / LLD
        +--> VCL / FMX / RTL
        +--> Designer visual
        +--> demais componentes proprietários
```

O `.cbproj` continua sendo a principal fonte de verdade do projeto.

O Builder Bridge BR **não pretende reimplementar o Form Designer do RAD Studio** e **não redistribui o toolchain proprietário da Embarcadero**.

---

# Estado atual

O inventário detalhado e cumulativo está em [`TODO.md`](./TODO.md). Abaixo está o resumo principal.

Já implementado no `rad-tools.ps1`:

- descoberta e seleção explícita de `.cbproj`;
- carregamento de `.env` e seleção por `RAD_CBPROJ`/`RAD_BDS`;
- descoberta de uma ou várias instalações do RAD Studio/C++Builder;
- leitura e alteração de Platform/Config do `.cbproj`;
- `--target <Platform> <Config>` sem persistência e `--set-target` com persistência;
- BCC32 clássico, BCC32C, BCC64 e preparação para BCC64X;
- Make, Build, Clean, Clean All e MakeOne;
- cadastro/remoção de `.cpp`, `.h`, `.hpp` e `.pas`;
- remoção apenas do build;
- criação de Unit C++, C++ standalone, Header standalone e Unit Delphi com templates;
- leitura, criação e movimentação de Virtual Folders por caminho/GUID;
- resolução física de VFOLDER pelo maior prefixo existente case-insensitive;
- integração com Units Delphi dentro de projetos C++ e geração de HPP/OBJ;
- pré-compilação de Units Delphi antes do C++;
- identificação do compilador/linker utilizado;
- log separado de warnings e execução do EXE após Make/Build;
- `--project-info`, `--project-info --json` e listagem de dependências;
- geração de `c_cpp_properties.json` e `embarcadero_compat.h`;
- leitura profunda da árvore de dependências com `MSBuild /pp` para descobrir includes/search paths de componentes;
- backend de Drag & Drop virtual para itens/VFOLDERs;
- aviso de reabertura do projeto no RAD Studio após alterações externas do `.cbproj`;
- GNU GPL v3 (`GPL-3.0-only`), tradução PT-BR não oficial e avisos jurídicos pela própria CLI.

Já implementado na extensão Visual Studio Code:

- Activity Bar própria do Builder Bridge BR;
- Project Manager nativo baseado em Tree View;
- leitura automática de `RAD_CBPROJ` do `.env` e seleção do projeto principal;
- Status Bar mostrando projeto e Platform/Config ativas;
- Refresh manual para alterações externas e automático para mutações do Builder Bridge;
- exibição de Virtual Folders, inclusive vazias;
- Units C++ (`.cpp + .h`) agrupadas como um item;
- ações inline para abrir CPP/Header;
- arquivos `.cpp`, `.h`, `.hpp` e `.pas` individuais;
- árvore `Configurações de Build` com Platforms/Configs dinâmicas;
- menus Limpar, Make, Build e Definir como padrão por target;
- context menu no root do `.cbproj` com Fechar, Make, Build, Novo, abertura no RAD Studio e geração de IntelliSense;
- escolha da instalação padrão ou alternativa do RAD Studio;
- criação de novos itens no root, em VFOLDERs e pelo Explorer;
- Drag & Drop de Units/arquivos/VFOLDERs dentro do Project Manager;
- aviso no VS Code quando o RAD Studio aberto precisa fechar/reabrir o projeto para refletir mudanças estruturais;
- menus Builder Bridge BR no Explorer;
- fallback PowerShell 7+ → Windows PowerShell usando caminho absoluto;
- suporte complementar a `__property`, `DELPHICLASS`, `__closure`, `__finally` e extensões de linguagem C++Builder;
- geração profunda de IntelliSense e tentativa de `C_Cpp.ResetDatabase` após atualizar `c_cpp_properties.json`;
- integração opcional com Microsoft Defender para exclusão apenas do `rad-tools.ps1`, com SHA-256, auditoria e consentimento explícito.

Principais pendências:

- carregamento real de `.groupproj` como root com múltiplos `.cbproj` filhos;
- debugger BCC64/LLDB-DAP;
- debugger BCC64X/PDB-COFF;
- solução de debugging Win32/TDS e mixed C++/Delphi;
- parser C++ completo/AST em lugar da camada semântica best-effort atual;
- testes automatizados/CI e auditoria final do `.vsix`/bundle efetivamente distribuído;
- publicação do repositório e da extensão.

Consulte [`TODO.md`](./TODO.md) para o estado detalhado com `[✔️]` e `[❌]`.

---

# Requisitos

## Sistema operacional

```text
Windows 10 / Windows 11
```

O projeto não tem como objetivo suportar Linux ou macOS como host de desenvolvimento do RAD Studio.

## Visual Studio Code

Recomendado para o fluxo principal.

Para IntelliSense C/C++, o projeto foi preparado para trabalhar com a extensão Microsoft C/C++ (`ms-vscode.cpptools`).

## PowerShell

Recomendado:

```text
PowerShell 7+
```

O projeto utiliza UTF-8, emojis no terminal e recursos mais previsíveis no PowerShell moderno.

## RAD Studio / C++Builder

O usuário precisa possuir uma instalação separada do RAD Studio/C++Builder compatível com o projeto.

O Builder Bridge BR **não inclui**:

- RAD Studio;
- C++Builder;
- Delphi;
- compiladores;
- linkers;
- debuggers;
- VCL;
- FMX;
- RTL;
- SDKs proprietários;
- arquivos de ativação;
- arquivos de licença.

---

# Estrutura recomendada

Exemplo simples:

```text
MeuProjeto/
├─ MeuProjeto.cbproj
├─ .env
└─ .vscode/
   ├─ rad-tools.ps1
   ├─ c_cpp_properties.json
   └─ embarcadero_compat.h
```

Workspace com vários projetos:

```text
Workspace/
├─ .env
├─ Workspace.groupproj
│
├─ ProjetoA/
│  └─ ProjetoA.cbproj
│
├─ ProjetoB/
│  └─ ProjetoB.cbproj
│
└─ .vscode/
   └─ rad-tools.ps1
```

---

# Precedência de ambiente

O `rad-tools` usa a seguinte ordem:

```text
Ambiente Windows / User / System
        <
ambiente herdado da sessão do VS Code
        <
.env do workspace
        <
parâmetros explícitos da CLI
```

Ou seja:

```text
Sistema < VS Code < .env < CLI
```

Um `.env` do projeto pode conter:

```dotenv
RAD_BDS="C:\Program Files (x86)\Embarcadero\Studio\22.0"
RAD_GROUPPROJ=".\Workspace.groupproj"
RAD_CBPROJ=".\ProjetoPrincipal\ProjetoPrincipal.cbproj"
```

## `RAD_BDS`

Seleciona qual instalação do RAD Studio/C++Builder deve ser utilizada.

Isso é especialmente útil quando há, por exemplo:

```text
RAD Studio 10.4 Sydney
RAD Studio 11.3 Alexandria
RAD Studio 12 Athens
```

instalados simultaneamente.

## `RAD_CBPROJ`

Define o projeto C++Builder principal do workspace.

## `RAD_GROUPPROJ`

Opcionalmente identifica o `.groupproj` principal do workspace.

Caminhos relativos dessas variáveis dentro do `.env` são resolvidos em relação à pasta onde o próprio `.env` está localizado.

O `.env` é carregado apenas no processo atual do `rad-tools`. O script não altera permanentemente o ambiente do Windows.

---

# Validação de instalações RAD Studio

O `rad-tools` procura instalações através de:

- `RAD_BDS`;
- `BDS`;
- Registry;
- diretórios padrão da Embarcadero.

A instalação precisa possuir:

```text
bin\rsvars.bat
```

A existência de:

```text
bin\bds.exe
```

também é identificada.

Comportamento:

```text
0 instalações
→ operações que dependem do toolchain falham

1 instalação
→ utilizada automaticamente

2 ou mais instalações
→ RAD_BDS/BDS precisa indicar qual usar
```

O script não escolhe arbitrariamente uma versão quando várias estão instaladas.

## Catálogo amigável de versões do C++Builder / RAD Studio

Ao lado de `rad-tools.ps1`, o Builder Bridge BR pode distribuir o arquivo opcional:

```text
resources/
├─ rad-tools.ps1
└─ cbversions.json
```

O catálogo relaciona a versão interna do Studio com dados amigáveis como nome comercial do C++Builder, codinome e ano de lançamento. Por exemplo, uma instalação detectada como `19.0` pode ser apresentada como `C++Builder 10.2 Tokyo`, com `RAD Studio 19.0`, codinome `Godzilla` e ano `2017`.

O `rad-tools.ps1` lê esse JSON para enriquecer listagens humanas e o contrato `--project-info --json`. A extensão usa os metadados retornados para melhorar o Quick Pick de **Abrir com outra versão do RAD Studio**, tooltips e mensagens de abertura.

O catálogo é deliberadamente **opcional**: se `cbversions.json` não existir, estiver inválido ou uma instalação futura ainda não estiver catalogada, o comportamento anterior é preservado e a versão continua aparecendo simplesmente como, por exemplo, `RAD Studio 31.0`. Assim, uma versão nova do RAD Studio nunca deixa de funcionar apenas porque o catálogo ainda não foi atualizado.

---

# Ambiente real do toolchain

Após selecionar o RAD Studio, o script carrega o:

```text
bin\rsvars.bat
```

e captura o ambiente real daquela instalação.

Exemplos:

```text
BDS
BDSBIN
BDSINCLUDE
BDSLIB
BDSCOMMONDIR
BDSPLATFORMSDKSDIR
FrameworkDir
FrameworkVersion
WindowsSdkDir
UniversalCRTSdkDir
UCRTVersion
INCLUDE
```

Isso evita depender de caminhos hardcoded.

---

# Platform e Config

O `rad-tools` não inventa `Debug`, `Release`, `Win32` ou `Win64`.

Quando nenhuma Platform/Config é informada, utiliza a seleção ativa gravada no próprio `.cbproj`.

## Mostrar Platforms

```powershell
.\rad-tools.ps1 --platform
```

A ativa recebe `*`.

## Mostrar apenas a Platform ativa

```powershell
.\rad-tools.ps1 --platform=
```

## Alterar a Platform ativa

```powershell
.\rad-tools.ps1 --platform Win64
```

## Alterar somente a Config

```powershell
.\rad-tools.ps1 --config Debug
```

A Platform ativa não é alterada.

## Mostrar toda a matriz Platform × Config

```powershell
.\rad-tools.ps1 --platform --config
```

## Mostrar Configs válidas de uma Platform

```powershell
.\rad-tools.ps1 --platform Win64 --config
```

## Mostrar apenas a Config ativa

```powershell
.\rad-tools.ps1 --config=
```

---

# Compiladores Win32

O script respeita o `.cbproj`.

## BCC32 clássico

Se o projeto possuir:

```xml
<BCC_UseClassicCompiler>true</BCC_UseClassicCompiler>
```

o target Win32 utiliza o compilador clássico:

```text
bcc32.exe
```

## BCC32C

Se possuir:

```xml
<BCC_UseClassicCompiler>false</BCC_UseClassicCompiler>
```

o target utiliza:

```text
bcc32c.exe
```

## Projetos muito antigos

Se `BCC_UseClassicCompiler` nem existir no `.cbproj`, o script **não força valor algum**.

Nesse caso, os targets da própria versão do RAD Studio decidem qual compilador utilizar.

Isso permite trabalhar com projetos legados anteriores ao BCC32C.

---

# BCC64 e BCC64X

Para:

```text
Win64
```

o projeto classifica o toolchain como:

```text
BCC64
```

Para plataformas modernas do tipo:

```text
Win64x
Win64Modern
```

o projeto classifica como:

```text
BCC64X
```

Essas informações também aparecem no `--project-info --json` para consumo da futura extensão.

---

# Make

```powershell
.\rad-tools.ps1 --make
```

ou:

```powershell
.\rad-tools.ps1 -M
```

Fluxo:

```text
localiza output
    ↓
remove artefatos temporários do Clean
    ↓
preserva .obj
    ↓
MSBuild /t:Make
```

O script **não utiliza `/t:Clean`**.

---

# Build

```powershell
.\rad-tools.ps1 --build
```

ou:

```powershell
.\rad-tools.ps1 -B
```

Fluxo:

```text
localiza output
    ↓
Clean All físico
    ↓
remove .obj
    ↓
MSBuild /t:Build
```

---

# Clean

```powershell
.\rad-tools.ps1 --clean
```

Remove fisicamente:

```text
.pch
.res
.tds
.map
.ils
.ilf
.ild
.ilc
EXE esperado/gerado
```

O script usa `Remove-Item -Force`.

Os arquivos não passam pela Lixeira.

---

# Clean All

```powershell
.\rad-tools.ps1 --clean-all
```

Faz tudo do `--clean` e também remove:

```text
.obj
```

---

# Executar depois da compilação

```powershell
.\rad-tools.ps1 --make --run
```

ou:

```powershell
.\rad-tools.ps1 --build --run
```

O EXE é executado sem debugger.

---

# Compilar apenas um CPP

```powershell
.\rad-tools.ps1 --code-file ".\Fontes\MinhaUnit.cpp"
```

Alias:

```powershell
.\rad-tools.ps1 -F ".\Fontes\MinhaUnit.cpp"
```

Internamente:

```text
MSBuild
/t:MakeOne
/p:FileToCompile=<arquivo>
```

O `.cpp` precisa:

- existir;
- estar cadastrado no `.cbproj`.

Isso reaproveita:

- Include Paths;
- Defines;
- PCH;
- opções de compilação;
- toolchain do projeto.

---

# Cadastro de arquivos

```powershell
.\rad-tools.ps1 --add-code-file ".\Fontes\Arquivo.cpp"
```

Alias:

```powershell
.\rad-tools.ps1 -A ".\Fontes\Arquivo.cpp"
```

Extensões aceitas:

```text
.cpp
.h
.hpp
.pas
```

O script nunca adiciona arquivos aleatoriamente ao projeto.

Somente arquivos explicitamente informados são cadastrados.

---

# Units C++

Uma Unit C++ não visual é reconhecida somente quando existe o par case-sensitive:

```text
Nome.cpp
Nome.h
```

Sem `.dfm`.

O `.cpp` vira o item principal:

```xml
<CppCompile Include="Nome.cpp">
    <DependentOn>Nome.h</DependentOn>
</CppCompile>
```

`.hpp` não forma Unit.

Um `.hpp` é tratado como header individual.

Um `.cpp` sem `.h` correspondente continua sendo permitido como arquivo C++ individual.

---

# Virtual Folders do RAD Studio

O script lê:

```xml
ProjectExtensions
VFOLDERS
```

e preserva os GUIDs das Virtual Folders existentes.

Isso evita criar no Project Manager algo como:

```text
RotinasSistemas
RotinasSistemas
```

onde uma entrada é pasta física e outra é Virtual Folder.

Arquivos adicionados passam a reutilizar a Virtual Folder compatível quando ela já existe.

---

# Remover do projeto

```powershell
.\rad-tools.ps1 --remove-code-file ".\Fontes\MinhaUnit.cpp"
```

Alias:

```powershell
.\rad-tools.ps1 -RC ".\Fontes\MinhaUnit.cpp"
```

Remove a entrada do `.cbproj`, porém:

```text
NÃO exclui o arquivo físico.
```

---

# Remover apenas do build

```powershell
.\rad-tools.ps1 --remove-code-from-build ".\Fontes\MinhaUnit.cpp"
```

Alias:

```powershell
.\rad-tools.ps1 -RB ".\Fontes\MinhaUnit.cpp"
```

O arquivo continua aparecendo no RAD Studio, mas deixa de participar de Make/Build.

Para reativar:

```powershell
.\rad-tools.ps1 --add-code-file ".\Fontes\MinhaUnit.cpp"
```

---

# Delphi dentro de projetos C++

O Builder Bridge BR considera o caso em que um `.cbproj` C++ possui Units ou arquivos Delphi.

Exemplos:

```text
MinhaUnit.pas
MinhaUnit.dfm
```

ou:

```text
MinhaClasse.pas
```

Arquivos `.pas` cadastrados são tratados como código Delphi dentro do projeto C++.

---

# Adicionar um `.pas`

```powershell
.\rad-tools.ps1 --add-code-file ".\Fontes\MinhaUnitDelphi.pas"
```

O fluxo é:

```text
registra DelphiCompile
        ↓
preserva Virtual Folder
        ↓
executa o DCC correspondente ao target
        ↓
gera HPP
        ↓
gera OBJ/O
        ↓
coloca objeto no target
        ↓
adiciona HPP ao cbproj
```

---

# Gerar HPP/OBJ de uma Unit Delphi específica

```powershell
.\rad-tools.ps1 --generate-delphi-hpp ".\Fontes\MinhaUnitDelphi.pas"
```

Aliases:

```powershell
.\rad-tools.ps1 -DH ".\Fontes\MinhaUnitDelphi.pas"
.\rad-tools.ps1 /DH ".\Fontes\MinhaUnitDelphi.pas"
```

O `.pas` precisa já estar registrado no `.cbproj`.

O DCC é executado usando interoperabilidade C++ com:

```text
-JPHNE
```

e diretórios explícitos para HPP/OBJ.

Para Win64 moderno, quando necessário, o fluxo acrescenta suporte a objeto COFF.

---

# Pré-compilação Delphi automática

Antes de Make, Build ou compilação C++ individual, o script identifica:

```xml
<DelphiCompile ...>
```

e:

```xml
<DCCReference ...>
```

de arquivos `.pas`.

As Units Delphi são compiladas primeiro:

```text
Delphi
  ↓
HPP + objeto
  ↓
C++
  ↓
Link
```

Isso reduz os casos em que o RAD Studio deixa de gerar o `.hpp` ou objeto esperado de uma Unit Delphi intrusa.

---

# Dependências do projeto

```powershell
.\rad-tools.ps1 --deps
```

O script classifica itens como:

```text
Visual Unit
Unit
Pair (não-Unit)
Single Header File
Single C++ file
```

---

# Warnings e saída do MSBuild

Sem `--verbose`, a saída é filtrada para mostrar principalmente:

- arquivo C++ sendo compilado;
- linker detectado;
- erros;
- falhas fatais;
- resumo.

Warnings são gravados em:

```text
.vscode\rad-tools-warnings.log
```

Para visualizar a saída completa:

```powershell
.\rad-tools.ps1 --make --verbose
```

---

# Detecção do linker

Durante a compilação o script tenta detectar o linker real utilizado.

Exemplo:

```text
⏳ LINKANDO com ilink32
```

Também reconhece toolchains como:

```text
ilink64
ilink64x
lld-link
ld.lld
link.exe
clang++
gcc
g++
bcc64
bcc64x
bcc32
bcc32c
```

conforme a saída real do build.

---

# `--project-info`

```powershell
.\rad-tools.ps1 --project-info
```

É uma operação somente leitura.

Mostra uma radiografia humana do `.cbproj`, incluindo:

- caminho do projeto;
- GUID;
- versão do projeto;
- tipo/framework;
- Main Source;
- Platform/Config ativas;
- instalações RAD detectadas;
- instalação selecionada;
- matriz Platform × Config;
- compilador esperado;
- indicação de target depurável;
- formato esperado de símbolos;
- output;
- EXE;
- quantidade de CPP/H/HPP/PAS/DFM;
- quantidade de Virtual Folders;
- propriedades de ambiente C++ relevantes.

Exemplo conceitual:

```text
Builder Bridge BR - Project Info
================================

Projeto     : C:\Fontes\MeuProjeto\MeuProjeto.cbproj
Ativo       : Win64 / Debug

RAD Studio / C++Builder
-----------------------
* 22.0  C:\Program Files (x86)\Embarcadero\Studio\22.0

Targets
-------

Platform  Config   Compiler  Debug  Symbols
Win32     Debug    BCC32C    Sim    TDS
Win32     Release  BCC32C    Não    None
Win64*    Debug*   BCC64     Sim    DWARF4
Win64     Release  BCC64     Não    None
```

---

# `--project-info --json`

```powershell
.\rad-tools.ps1 --project-info --json
```

Este modo foi criado especificamente como contrato entre:

```text
rad-tools.ps1
       ↕ JSON
Builder Bridge BR VS Code Extension
```

O stdout contém apenas JSON.

Não são impressos:

- banner;
- mensagens do `.env`;
- tabela visual;
- stopwatch.

Erros também são retornados como JSON e o processo retorna exit code diferente de zero.

Schema atual:

```json
{
    "schemaVersion": 1,
    "command": "project-info",
    "ok": true
}
```

Campos principais:

```text
project
environment
targets
activeTarget
files
cppEnvironment
```

## `targets[]`

Contém:

- Platform;
- Config;
- compiler;
- debug;
- symbolFormat;
- backendHint;
- output;
- EXE.

## `files.items[]`

Contém os itens do projeto e foi pensado para os futuros menus de contexto da extensão.

## `cppEnvironment`

Expõe declarações relevantes como:

```text
IncludePath
BCC_IncludePath
BCC_Define
DCC_Define
BCC_PCHName_Clang
```

## `environment.toolchain`

Quando uma instalação RAD pode ser selecionada, também expõe o ambiente real obtido de `rsvars.bat`.

---

# IntelliSense do Visual Studio Code

O comando:

```powershell
.\rad-tools.ps1 --generate-cpp-properties
```

aliases:

```powershell
.\rad-tools.ps1 --cpp-properties
.\rad-tools.ps1 -CP
.\rad-tools.ps1 /CP
```

gera:

```text
.vscode/
├─ c_cpp_properties.json
└─ embarcadero_compat.h
```

---

# Como o `c_cpp_properties.json` é gerado

O gerador combina:

```text
1. cbproj
2. rsvars.bat
3. ambiente real do RAD
4. includes padrões do C++Builder
5. includes externos do projeto
6. defines do target
7. profile de compatibilidade Builder Bridge BR
```

Uma configuração é criada para cada combinação Platform × Config.

Exemplo:

```text
BuilderBridge Win32 - Debug
BuilderBridge Win32 - Release *
BuilderBridge Win64 - Debug
BuilderBridge Win64 - Release
```

O `*` representa a combinação ativa no `.cbproj` no momento da geração.

---

# Variáveis internas do `c_cpp_properties.json`

O arquivo gerado possui um bloco próprio:

```json
{
    "env": {
        "BDS": "C:/Program Files (x86)/Embarcadero/Studio/22.0",
        "BDSBIN": "C:/Program Files (x86)/Embarcadero/Studio/22.0/bin",
        "BDSINCLUDE": "C:/Program Files (x86)/Embarcadero/Studio/22.0/include",
        "BDSLIB": "C:/Program Files (x86)/Embarcadero/Studio/22.0/lib"
    }
}
```

Assim o IntelliSense não depende de o processo principal do VS Code ter sido iniciado dentro de um prompt previamente preparado pelo `rsvars.bat`.

Os paths podem utilizar:

```json
"${BDSINCLUDE}/windows/rtl"
```

em vez de hardcode completo.

---

# Includes e componentes de terceiros

O Microsoft C/C++ IntelliSense não trata um `includePath` como recursivo por padrão.

Por isso o gerador utiliza:

```text
/**
```

para roots externos e de terceiros.

Exemplo:

```json
"C:/Program Files (x86)/FastReports/LibD28",
"C:/Program Files (x86)/FastReports/LibD28/**"
```

Isso ajuda componentes que usam:

```cpp
#include "frxClass.hpp"
#include "AlgumOutroHeader.hpp"
```

mesmo quando os arquivos estão em subdiretórios internos do componente.

A raiz do workspace recebe:

```json
"${workspaceFolder}/**"
```

Já o diretório completo do RAD Studio não recebe busca recursiva indiscriminada para evitar indexação excessiva.

---

# `embarcadero_compat.h`

O arquivo:

```text
.vscode\embarcadero_compat.h
```

é gerado automaticamente.

Ele é um **shim exclusivamente para IntelliSense**.

Ele nunca deve ser usado pelo compilador real.

O `c_cpp_properties.json` o injeta através de:

```json
"forcedInclude": [
    "${workspaceFolder}/.vscode/embarcadero_compat.h"
]
```

---

# Extensões específicas do C++Builder

O C++Builder possui extensões de linguagem que outros parsers C++ normalmente não conhecem.

Entre elas:

```text
__property
__published
__automated
__closure
__classid
__classmethod
__delphirtti
__dispid
__rtti
__emit__
__msfastcall
__msreturn
__thread
__pascal
__declspec(package)
__declspec(delphiclass)
__declspec(delphirecord)
__declspec(delphirtti)
__declspec(dynamic)
__declspec(hidesbase)
__declspec(pascalimplementation)
```

O shim tenta neutralizar ou aproximar essas extensões apenas o suficiente para que o IntelliSense consiga continuar analisando o arquivo.

Exemplos:

```cpp
#define __published public
#define __automated public
#define __closure
#define __classmethod
#define __thread thread_local
```

Atributos proprietários via `__declspec(...)` são neutralizados para o parser.

Isso **não reproduz a semântica real do compilador Embarcadero**.

---

# Limitação de `__property`

C++Builder permite sintaxe como:

```cpp
__property int Value = {
    read = FValue,
    write = SetValue
};
```

Essa construção possui gramática própria do C++Builder.

Um simples macro do preprocessor não consegue convertê-la perfeitamente para uma construção C++ padrão ou MSVC equivalente.

O `embarcadero_compat.h` reduz a quantidade de erros de parsing, mas dependendo da versão do IntelliSense, algumas declarações individuais de `__property` ainda podem apresentar squiggles.

Para toolchains Clang-based, o gerador também fornece:

```text
-fborland-extensions
```

como argumento de compiler query quando apropriado.

---

# Backup do IntelliSense anterior

Antes de substituir:

```text
.vscode\c_cpp_properties.json
.vscode\embarcadero_compat.h
```

o script cria:

```text
*.builder-bridge-YYYYMMDD-HHMMSS.bak
```

---



# Criar novos arquivos, Units e Virtual Folders

O Project Manager do Builder Bridge BR oferece **Novo** no menu de contexto do
root do `.cbproj` e de cada Virtual Folder. O mesmo submenu aparece em
**Builder Bridge BR → Novo** ao clicar com o botão direito em uma pasta do
Explorer que esteja dentro da raiz física do projeto.

Opções atuais:

```text
Novo
├─ Unit C++
├─ Código C++
├─ Arquivo Header (.h/.hpp)
├─ Unit Delphi (.pas)
└─ Pasta virtual
```

Uma nova Unit C++ usa o par case-sensitive `Nome.cpp + Nome.h` e os templates:

```cpp
//---------------------------------------------------------------------------

#ifndef Unit1H
#define Unit1H
//---------------------------------------------------------------------------
#endif
```

```cpp
//---------------------------------------------------------------------------

#pragma hdrstop

#include "Unit1.h"
//---------------------------------------------------------------------------
#pragma package(smart_init)
```

A Unit Delphi usa:

```pascal
unit Unit2;

interface

implementation

end.
```

O nome informado substitui `Unit1`/`Unit2` preservando maiúsculas e minúsculas.
O arquivo é criado e cadastrado no `.cbproj` na mesma operação.

Para Virtual Folders, uma pasta de primeiro nível também cria a pasta física
homônima na raiz do projeto. Ao criar uma subpasta virtual, a pasta física é
criada somente quando o diretório físico do pai existe. Caso contrário, a
VFOLDER continua perfeitamente válida e fica apenas no `.cbproj`.

Ao criar um arquivo dentro de uma Virtual Folder, o Builder Bridge procura o
maior prefixo físico existente do caminho virtual de forma **case-insensitive**.

- se nem o primeiro segmento da VFOLDER existir fisicamente, o arquivo é salvo
  na raiz física do `.cbproj` específico que receberá o item e continua associado
  à Virtual Folder;
- se existir um prefixo físico (por exemplo `Rotinas` para a VFOLDER
  `Rotinas\Importacao\Nova`), as subpastas que faltarem são criadas a partir da
  última pasta física encontrada;
- nomes de pastas já existentes são localizados sem diferenciar maiúsculas e
  minúsculas; **pastas novas preservam exatamente o case informado pelo usuário**.

A base física é sempre o diretório do `.cbproj` destinatário. Portanto, em um
workspace/groupproj com vários projetos, a criação nunca usa por engano a pasta
de outro `.cbproj`.

A CLI equivalente inclui:

```powershell
.\rad-tools.ps1 --project .\MeuProjeto.cbproj --new-cpp-unit Unit1
.\rad-tools.ps1 --project .\MeuProjeto.cbproj --new-cpp-file MeuCodigo
.\rad-tools.ps1 --project .\MeuProjeto.cbproj --new-header-file MeuHeader.hpp
.\rad-tools.ps1 --project .\MeuProjeto.cbproj --new-delphi-unit Unit2
.\rad-tools.ps1 --project .\MeuProjeto.cbproj --new-virtual-folder "Rotinas\Importacao"
```

# Debug: estado e roadmap

O backend atual identifica se um target parece tecnicamente depurável analisando propriedades reais do `.cbproj`.

Ele não confia apenas no nome:

```text
Debug
```

São verificadas propriedades como:

```text
BCC_DebugLineNumbers
BCC_SourceDebuggingOn
ILINK_FullDebugInfo
BCC_DisableOptimizations
```

Um Config chamado:

```text
Desenvolvimento
```

pode ser identificado como depurável se essas propriedades estiverem habilitadas.

---

# Formatos de debug mapeados

O projeto atualmente classifica:

```text
Win32
→ TDS

Win64 / BCC64
→ DWARF4

Win64x / BCC64X
→ PDB
```

Essas informações são expostas no `--project-info --json`.

---

# Roadmap do debugger VS Code

A primeira versão de debugger está planejada prioritariamente para 64 bits.

## BCC64

Arquitetura pretendida:

```text
BCC64
  ↓
DWARF
  ↓
LLDB / lldb-dap
  ↓
Visual Studio Code
```

## BCC64X

Arquitetura pretendida:

```text
BCC64X
   ↓
PDB / COFF
   ↓
backend compatível com PDB
   ↓
Visual Studio Code
```

A integração ainda precisa ser validada empiricamente antes de ser declarada como suporte estável.

## Win32/TDS

Não faz parte do primeiro objetivo do debugger.

O projeto evita depender de engenharia reversa de formatos proprietários.

---

# Extensão Visual Studio Code

O objetivo da extensão é expor os recursos do `rad-tools.ps1` através da UI nativa do VS Code.

## Project Manager na Activity Bar

A extensão cria um View Container próprio na Activity Bar. Quando nenhum projeto está selecionado, a View mostra um botão para escolher um `.cbproj`.

Quando `RAD_CBPROJ` já existe no `.env` do Workspace, o projeto é carregado automaticamente ao ativar a extensão.

O Project Manager exibe:

```text
Projeto.cbproj
├─ Virtual Folder
│  ├─ MinhaUnit          [CPP] [H]
│  ├─ Arquivo.cpp
│  ├─ Header.hpp
│  └─ MinhaUnitDelphi.pas
└─ ...
```

Units C++ são agrupadas quando o `.cpp` possui um Header associado no `.cbproj`. O clique no nome da Unit abre o CPP; ações inline permitem abrir explicitamente CPP ou Header.

## Refresh manual

O `.cbproj` **não é monitorado automaticamente por FileSystemWatcher nesta fase**. Isso é intencional para manter o comportamento previsível quando o mesmo projeto estiver aberto simultaneamente no RAD Studio e no VS Code.

Se o RAD Studio alterar o `.cbproj`, clique no botão **Atualizar projeto** no topo da View. A extensão executa novamente:

```powershell
rad-tools.ps1 --project-info --json --project "<projeto>"
```

e reconstrói a árvore e a Status Bar.

## Status Bar

Com projeto carregado, a barra inferior mostra algo como:

```text
$(project) MeuProjeto · Win64/Debug
```

Ao clicar nela, o comando de seleção do projeto principal é aberto. Sem projeto selecionado, a barra oferece a seleção de um `.cbproj`.

## Seleção do projeto principal

O comando:

```text
Builder Bridge BR: Projeto principal do Workspace
```

lista os `.cbproj` do Workspace e grava a escolha em:

```dotenv
RAD_CBPROJ='.\MeuProjeto\MeuProjeto.cbproj'
```

no `.env` da raiz do Workspace.

## Recursos planejados

## Menu de contexto do `.cbproj`

Planejado:

```text
Builder Bridge BR
├─ Projeto principal do Workspace
├─ Compilar
├─ Depurar
├─ Gerar c_cpp_properties.json
└─ Empacotar
```

### Projeto principal do Workspace

Seleciona o `.cbproj` principal e alimenta:

```text
RAD_CBPROJ
```

### Compilar

Quick Picks previstos:

```text
Platform
   ↓
Config
   ↓
Make ou Build
```

### Depurar

Disponível somente para targets:

- 64 bits;
- tecnicamente depuráveis;
- com backend suportado.

### Gerar `c_cpp_properties.json`

Chamará:

```powershell
rad-tools.ps1 --generate-cpp-properties
```

### Empacotar

Planejado para:

- selecionar o último EXE do target;
- descobrir dependências `.dll`/`.bpl`;
- montar staging;
- gerar pacote `.7z`.

Esse recurso ainda não está implementado.

---

# Menu de contexto de código

Planejado para:

```text
.cpp
.h
.hpp
.pas
```

Menu:

```text
Builder Bridge BR
├─ Adicionar ao projeto
├─ Compilar apenas este arquivo
├─ Remover apenas do build
└─ Remover do projeto sem excluir o arquivo
```

Para `.h`/`.hpp`, "Compilar apenas este arquivo" deverá informar que headers não são unidades compiláveis independentes.

---

# Licença pela CLI

```powershell
.\rad-tools.ps1 --license
```

Mostra a GNU General Public License versão 3 e os avisos jurídicos em inglês.

Também:

```powershell
.\rad-tools.ps1 --license en
```

Português brasileiro:

```powershell
.\rad-tools.ps1 --license pt
.\rad-tools.ps1 --license br
```

A versão PT-BR é **tradução não oficial e exclusivamente informativa**. O texto original em inglês da GNU GPL v3 continua sendo a referência juridicamente governante.

---

# Licença do Builder Bridge BR

Copyright (C) 2026 Builder Bridge BR contributors.

O código próprio do **Builder Bridge BR**, incluindo a extensão e o `rad-tools.ps1`, é distribuído sob:

```text
GNU General Public License v3.0 only
SPDX-License-Identifier: GPL-3.0-only
```

Consulte:

- [`LICENSE.md`](./LICENSE.md) — texto original em inglês da GNU GPL v3, governante;
- [`LICENSE-PT-BR.md`](./LICENSE-PT-BR.md) — tradução não oficial para português brasileiro;
- [`LEGAL-NOTICE-BR.md`](./LEGAL-NOTICE-BR.md) — contexto jurídico brasileiro e limites da licença;
- [`TRANSLATION-NOTICE.md`](./TRANSLATION-NOTICE.md) — origem e caráter não oficial da tradução PT-BR;
- [`THIRD_PARTY_NOTICES.md`](./THIRD_PARTY_NOTICES.md) — softwares, toolchains e marcas de terceiros;
- [`CONTRIBUTING.md`](./CONTRIBUTING.md) — regras de contribuição sob `GPL-3.0-only`.

## Objetivo de copyleft

A política do projeto é que versões distribuídas do Builder Bridge BR e obras derivadas abrangidas pela GPL permaneçam livres e tenham o respectivo Código-Fonte Correspondente disponível nos termos da GPLv3.

Isso **não significa** que toda modificação privada ou puramente interna tenha de ser publicada. A GPLv3 impõe as obrigações de disponibilização de fonte principalmente quando uma obra abrangida é transmitida/distribuída nas hipóteses previstas pela licença.

A escolha `GPL-3.0-only` também evita autorizar automaticamente versões futuras da GPL. O projeto usa especificamente a versão 3.

## Patentes

A seção 11 da GPLv3 contém uma licença expressa de patentes de contribuidores para reivindicações essenciais abrangidas por aquela seção. Isso ajuda a impedir que direitos de patente controlados por contribuidores sejam utilizados para retirar dos destinatários as liberdades concedidas pela licença.

A GPL **não registra, concede nem garante a existência de uma patente**. Patente e direito autoral são regimes jurídicos distintos.

---

# Ferramentas externas não são GPL do Builder Bridge BR

A GPL do Builder Bridge BR **não relicencia** componentes externos apenas porque o projeto os localiza, executa ou integra por interfaces separadas.

Dependendo do projeto, o Builder Bridge BR pode localizar ou executar software já instalado pelo usuário, incluindo:

```text
RAD Studio
C++Builder
Delphi
rsvars.bat
MSBuild targets
BCC32
BCC32C
BCC64
BCC64X
DCC32
DCC64
ILINK
LLD
VCL
FMX
RTL
Windows SDKs
debuggers externos
```

Esses componentes continuam sujeitos às respectivas licenças e EULAs. O Builder Bridge BR não redistribui esses componentes proprietários como parte do seu código-fonte GPL.

A arquitetura pretendida é de interoperabilidade com ferramentas instaladas e licenciadas separadamente pelo usuário. Se no futuro algum binário, header, biblioteca ou código de terceiro vier a ser incorporado ao pacote distribuído do Builder Bridge BR, sua licença deverá ser analisada antes da distribuição.

---

# Detecção de instalação não é validação de licença

O Builder Bridge BR pode verificar que existe, por exemplo:

```text
C:\Program Files (x86)\Embarcadero\Studio\XX.X
```

ou localizar executáveis e arquivos necessários ao build. Isso **não significa** que o projeto esteja certificando:

- validade da licença;
- assinatura;
- entitlement;
- elegibilidade para Community Edition;
- direitos de redistribuição;
- direitos comerciais;
- limites de usuário ou máquina.

Essas responsabilidades continuam sendo do usuário e dos termos do fabricante.

---

# Ativação e mecanismos de proteção

O projeto não é destinado a:

- gerar ou falsificar licenças;
- transferir licenças entre usuários ou máquinas de forma não autorizada;
- burlar ativação, serial, autenticação ou entitlement;
- desabilitar mecanismos de proteção do RAD Studio ou de software de terceiros.

`RAD_BDS` apenas seleciona qual instalação local será utilizada.

---

# Artefatos gerados

O fato de o Builder Bridge BR gerar ou provocar a geração de:

```text
.hpp
.obj
.o
.dcu
.exe
.dll
.bpl
.pdb
.tds
```

não significa que esses artefatos sejam automaticamente relicenciados sob GPL. A situação jurídica do resultado pode depender do código do usuário, bibliotecas utilizadas, runtime packages, SDKs, componentes de terceiros, regras da Embarcadero e licença do toolchain.

A GPL do Builder Bridge BR governa o próprio Builder Bridge BR e obras derivadas por ela abrangidas; ela não pretende alterar a licença do projeto do usuário meramente porque a ferramenta o leu, compilou ou modificou metadados de projeto.

---

# Projetos do usuário não são relicenciados

Ler ou modificar:

```text
.cbproj
.groupproj
.cpp
.h
.hpp
.pas
.dfm
.env
tasks.json
```

não coloca automaticamente esses arquivos sob a GPL do Builder Bridge BR.

Os backups gerados mantêm a situação jurídica dos respectivos arquivos originais.

---

# Marcas

**Delphi®** e **C++Builder®** são marcas associadas à **Embarcadero Technologies, Inc.**

**RAD Studio™** é marca associada à **Embarcadero Technologies, Inc.**

Os nomes de produtos e fornecedores são utilizados de forma nominativa/referencial para indicar compatibilidade técnica. A GPL do Builder Bridge BR não concede direitos sobre marcas de terceiros.

---

# Projeto independente

O Builder Bridge BR é um projeto independente e não oficial. Salvo se houver acordo escrito expresso no futuro, ele não é afiliado, autorizado, patrocinado, certificado ou endossado pela Embarcadero Technologies, Inc., Idera, Inc., Microsoft Corporation ou outros fornecedores citados no projeto.

---

# Engenharia reversa e interoperabilidade

O projeto prioriza APIs documentadas, formatos públicos/documentados e interoperabilidade entre processos/ferramentas separadas. A GPL deste projeto não concede direitos sobre componentes proprietários externos e não deve ser interpretada como autorização para violar EULAs ou legislação aplicável.

---

# Contexto jurídico brasileiro

O arquivo [`LEGAL-NOTICE-BR.md`](./LEGAL-NOTICE-BR.md) registra, de forma informativa, referências brasileiras relevantes, incluindo a **Lei nº 9.609/1998** (proteção da propriedade intelectual de programas de computador), a **Lei nº 9.610/1998** (direitos autorais) e a **Lei nº 9.279/1996** (propriedade industrial/patentes).

A legislação brasileira reconhece proteção autoral de programa de computador e estabelece que essa proteção independe de registro. Ao mesmo tempo, a Lei nº 9.279/1996 estabelece que “programas de computador em si” não são considerados invenção ou modelo de utilidade. A cláusula de patentes da GPLv3 é uma concessão/licença entre titulares e destinatários; ela não cria uma patente.

---

# Aviso jurídico

Este README, o código, a tradução e os avisos do projeto são informativos e **não constituem consultoria jurídica**.

Para redistribuição comercial, incorporação de componentes de terceiros, uso de runtimes proprietários, licenciamento corporativo, patentes, engenharia reversa ou outros cenários de maior risco, consulte os termos oficiais aplicáveis e, quando necessário, orientação jurídica profissional.

---

# Referências jurídicas e de licenciamento

GNU GPL v3 e traduções não oficiais:

```text
https://www.gnu.org/licenses/gpl-3.0.html
https://www.gnu.org/licenses/translations.html
```

Embarcadero/Idera:

```text
https://www.ideracorp.com/legal/embarcadero
```

Diretrizes de marcas:

```text
https://www.ideracorp.com/Legal/idera-trademark-usage-guidelines-and-abuse-policy
```

Legislação brasileira citada no aviso específico:

```text
Lei nº 9.609/1998
Lei nº 9.610/1998
Lei nº 9.279/1996
```

---

# Exemplos rápidos

## Make

```powershell
.\rad-tools.ps1 --make
```

## Build

```powershell
.\rad-tools.ps1 --build
```

## Build Win64

```powershell
.\rad-tools.ps1 --build --platform Win64
```

## Trocar para Debug

```powershell
.\rad-tools.ps1 --config Debug
```

## Compilar um CPP

```powershell
.\rad-tools.ps1 --code-file ".\Fontes\MinhaUnit.cpp"
```

## Adicionar uma Unit C++

```powershell
.\rad-tools.ps1 --add-code-file ".\Fontes\MinhaUnit.cpp"
```

## Adicionar uma Unit Delphi

```powershell
.\rad-tools.ps1 --add-code-file ".\Fontes\MinhaUnitDelphi.pas"
```

## Regenerar HPP Delphi

```powershell
.\rad-tools.ps1 --generate-delphi-hpp ".\Fontes\MinhaUnitDelphi.pas"
```

## Gerar IntelliSense

```powershell
.\rad-tools.ps1 --generate-cpp-properties
```

## Inspecionar o projeto

```powershell
.\rad-tools.ps1 --project-info
```

## JSON para integração

```powershell
.\rad-tools.ps1 --project-info --json
```

## Ver dependências

```powershell
.\rad-tools.ps1 --deps
```

## Executar após Make

```powershell
.\rad-tools.ps1 --make --run
```

## Ajuda completa

```powershell
.\rad-tools.ps1 --help
```

---

# Filosofia do projeto

O Builder Bridge BR não tenta fingir que o C++Builder é GCC, MSVC ou Clang puro.

Ele parte do princípio de que:

```text
o .cbproj conhece o projeto
o rsvars.bat conhece o ambiente
o toolchain Embarcadero conhece a compilação
o VS Code conhece a experiência de edição
```

O Builder Bridge BR existe para fazer essas partes conversarem.

```text
.cbproj
   ↓
rad-tools.ps1
   ↓
Builder Bridge BR
   ↓
Visual Studio Code
```

sem remover do usuário a possibilidade de abrir o mesmo projeto normalmente no RAD Studio quando precisar do Designer, ferramentas proprietárias ou recursos ainda não suportados pela extensão.

---

# Configurações de Build na árvore

A View do Builder Bridge BR possui uma pasta **Configurações de Build** construída a partir da matriz Platform × Config do `.cbproj`.

Exemplo:

```text
Configurações de Build
├─ Win32                         padrão
│  ├─ Debug
│  └─ Release                   padrão · BCC32C
└─ Win64
   ├─ Debug                     BCC64 · DWARF4
   └─ Release                   BCC64
```

O `.cbproj` possui uma combinação ativa global de Platform + Config. Essa combinação é destacada como **padrão**.

Ao clicar com o botão direito em uma Config estão disponíveis:

```text
Limpar
Make
Build
Definir como padrão
```

`Limpar` equivale ao `--clean-all`: remove os artefatos de saída e os objetos do target.

Make/Build usam um target temporário e **não mudam** o target padrão do projeto.

A CLI correspondente é:

```powershell
.\rad-tools.ps1 --target Win64 Debug --make
.\rad-tools.ps1 --target Win64 Debug --build
.\rad-tools.ps1 --target Win64 Debug --clean-all
```

Para alterar Platform + Config padrão atomicamente:

```powershell
.\rad-tools.ps1 --set-target Win64 Debug
```

# PowerShell usado pela extensão

A extensão não executa simplesmente `pwsh` ou `powershell` pelo nome.

Na ativação ela procura primeiro `pwsh.exe`. Quando encontrado, guarda e utiliza seu **caminho absoluto**.

Se PowerShell 7+ não estiver disponível, usa o Windows PowerShell legado (`powershell.exe`) também através do caminho absoluto.

A escolha aparece em **Saída → Builder Bridge BR**.

# Palavras-chave e semântica C++Builder no VS Code

O Builder Bridge BR injeta scopes TextMate sobre C/C++ e adiciona uma camada complementar de linguagem para extensões do C++Builder, incluindo:

```text
__published  __automated  __closure  __classmethod
__msfastcall __msreturn   __thread   __pascal  _pascal
__classid    __delphirtti __dispid   __rtti
__declspec   __interface  __import   _import
__export     _export
__int8       __int16      __int32    __int64
typeof       __typeof     __typeof__
__property   __finally
```

## `__property`

A extensão faz análise complementar das declarations `__property` e apresenta a propriedade no autocomplete com `CompletionItemKind.Property` (ícone de Property do VS Code).

Ela tenta validar:

- existência de `read`, `write` ou ambos;
- getter por campo ou método em property não indexada;
- setter por campo ou método em property não indexada;
- accessors `private`, `protected` ou `public` sem distinção de visibilidade;
- métodos accessors com `__fastcall`, `noexcept`, `const`, `override` e `final`;
- getter com retorno do mesmo tipo;
- setter `void` recebendo `Tipo`, `const Tipo&` ou `Tipo const&`;
- assinatura dos índices de array properties;
- array properties usando métodos nos accessors;
- tentativa de escrita em property somente leitura.

Essa análise é **best-effort** e complementa o Microsoft C/C++ IntelliSense. Ela não substitui o parser/compilador real do C++Builder.

## `DELPHICLASS` / `__declspec(delphiclass, package)`

As duas formas abaixo são reconhecidas como Delphi-style class:

```cpp
class DELPHICLASS TPais : public TObject
```

```cpp
class __declspec(delphiclass, package) TPais : public TObject
```

O Builder Bridge BR diagnostica o uso dessas classes **por valor**:

```cpp
TPais pais;       // erro
TPais pais();     // erro
TPais pais{};     // erro
```

Use ponteiro ou smart pointer:

```cpp
TPais *pais = new TPais();

auto pais2 = std::make_unique<TPais>();

std::unique_ptr<TPais> pais3(new TPais());
```

A extensão não emite avisos sobre liberação/ownership de ponteiros crus.

## `__closure`

A extensão valida a forma típica de ponteiro de método C++Builder:

```cpp
typedef void __fastcall (__closure *TNotifyEvent)(System::TObject* Sender);
```

## `__finally`

A extensão diagnostica a forma inválida em que `catch` e `__finally` são handlers diretos do mesmo `try`.

Use `try { ... } __finally { ... }` quando adequado ao toolchain, ou aninhe/separe `try/catch` e cleanup quando ambos forem necessários.

## Inteiros estendidos

`__int8`, `__int16`, `__int32` e `__int64` são tratados como tipos inteiros assinados de 8, 16, 32 e 64 bits respectivamente, além das definições de compatibilidade usadas pelo IntelliSense.

## IntelliSense pelas dependências do projeto

No Project Manager do Builder Bridge BR, o botão direito sobre um `.cbproj` possui **Gerar IntelliSense pelas dependências**. A operação é executada pelo `rad-tools.ps1 --generate-cpp-properties`.

O backend carrega o ambiente da instalação RAD selecionada e usa `MSBuild /pp` para gerar temporariamente a visão agregada do `.cbproj` com seus `.props` e `.targets` importados. A partir dessa árvore são coletados os caminhos de include/search/library utilizados pelo projeto e por componentes instalados, sem manter uma lista fixa de fabricantes. O resultado continua sendo `.vscode/c_cpp_properties.json` + `.vscode/embarcadero_compat.h`.

Depois da geração, a extensão ativa `ms-vscode.cpptools` e executa `C_Cpp.ResetDatabase` para reiniciar a base de IntelliSense. Se o reset automático não estiver disponível, o arquivo ainda é gerado e a extensão informa que o comando **C/C++: Reset IntelliSense Database** pode ser executado manualmente.

## Exclusão opcional do Microsoft Defender

Ao ativar no Windows, a extensão verifica se o arquivo exato `resources/rad-tools.ps1` já está coberto por uma exclusão do Microsoft Defender. Quando não está, oferece uma escolha explícita ao usuário. Nada é alterado sem confirmação.

Antes da decisão são mostrados o caminho exato e o SHA-256 do script, e o usuário pode abrir o arquivo para auditoria. O build também gera `resources/rad-tools.ps1.sha256`; se o hash em disco não corresponder ao hash empacotado, a extensão se recusa a sugerir a exclusão. A elevação adiciona somente o arquivo `rad-tools.ps1` com `Add-MpPreference -ExclusionPath`; não exclui a pasta da extensão nem o workspace inteiro.

A elevação usa `-EncodedCommand` em Base64 UTF-16LE para transportar o comando sem ambiguidades de quoting. Base64 é **codificação, não criptografia**. A cor/aparência do UAC é definida pelo próprio Windows e não pode ser forçada pela extensão.
