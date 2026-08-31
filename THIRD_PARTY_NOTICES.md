# Third-Party Notices

Este arquivo separa o código próprio do **Builder Bridge BR** dos softwares e serviços externos com os quais o projeto pode interoperar.

## Builder Bridge BR

O código próprio do Builder Bridge BR é licenciado sob:

```text
SPDX-License-Identifier: GPL-3.0-only
```

Consulte [`LICENSE.md`](./LICENSE.md).

## Embarcadero / Idera

O Builder Bridge BR pode localizar ou invocar ferramentas de uma instalação separada do usuário, incluindo, conforme versão e plataforma:

- RAD Studio;
- C++Builder;
- Delphi;
- `bds.exe`;
- `rsvars.bat`;
- BCC32/BCC32C/BCC64/BCC64X;
- DCC32/DCC64 e outros compiladores Delphi;
- ILINK, LLD e ferramentas de linkedição;
- VCL, FMX, RTL, packages e SDKs associados.

Esses itens **não são distribuídos nem relicenciados pela GPL do Builder Bridge BR**. Permanecem sujeitos aos contratos e licenças dos respectivos titulares.

Portal jurídico: https://www.ideracorp.com/legal/embarcadero

## Microsoft Visual Studio Code

A extensão é executada pelo host de extensões do Visual Studio Code e utiliza a API pública `vscode`. O projeto não pretende redistribuir o produto Visual Studio Code dentro do Builder Bridge BR.

A distribuição oficial do Visual Studio Code possui termos próprios da Microsoft; o projeto Code - OSS possui seu próprio licenciamento. Consulte os termos aplicáveis à distribuição utilizada pelo usuário.

## Microsoft C/C++ Extension

O Builder Bridge BR pode depender da extensão:

```text
ms-vscode.cpptools
```

para IntelliSense e recursos C/C++. A extensão C/C++ não é incorporada ao código-fonte do Builder Bridge BR e mantém seus próprios termos de licença/distribuição.

## C++ Snippets

O projeto pode recomendar ou empacotar como `extensionPack` a extensão:

```text
hars.CppSnippets
```

Ela é um projeto separado e permanece sujeita à sua própria licença.

## PowerShell e Windows

O backend `rad-tools.ps1` pode executar em PowerShell 7+ ou Windows PowerShell, conforme disponibilidade, e pode usar recursos do Windows, como Microsoft Defender, MSBuild e SDKs presentes no sistema.

Esses componentes não são relicenciados pelo Builder Bridge BR.

## Componentes de terceiros usados por projetos C++Builder

A geração de `c_cpp_properties.json` pode descobrir caminhos pertencentes a bibliotecas/componentes instalados pelo usuário, por exemplo:

- FastReport;
- TMS Software;
- TComPortDrv;
- SynEdit;
- IPWorks;
- Boost;
- outros packages, SDKs e bibliotecas presentes na árvore de dependências do projeto.

A descoberta de um caminho de include, lib ou package **não significa incorporação nem redistribuição desse componente pelo Builder Bridge BR**. Cada componente permanece sujeito à licença do respectivo fornecedor/projeto.

## Dependências npm da extensão

O `package.json` atual não declara dependências npm de runtime; os imports do código da extensão usam módulos internos do projeto, a API `vscode` e módulos nativos do Node.js. O bundle é produzido pelo esbuild com `vscode` como `external`.

O `package-lock.json` foi inventariado nesta migração. Excluindo o pacote raiz, os metadados declarados no lockfile atualmente se distribuem entre as seguintes famílias/licenças: MIT, ISC, Apache-2.0, BlueOak-1.0.0, BSD-3-Clause, BSD-2-Clause, Python-2.0, `(MIT OR GPL-3.0-or-later)`, `(MIT AND Zlib)`, CC-BY-3.0 e CC0-1.0. Esses pacotes aparecem na árvore de desenvolvimento/testes/transpilação e **não devem ser tratados automaticamente como conteúdo distribuído no VSIX**.

Há uma dependência transitiva de desenvolvimento, `memorystream@0.3.1`, cujo `package-lock.json`/registro npm não declara licença. Ela chega pela ferramenta de desenvolvimento `npm-run-all`; como não é importada pelo código runtime nem deve compor o bundle da extensão, isso não altera por si só a licença do Builder Bridge BR, mas fica registrada para auditoria antes do primeiro release público.

Antes de cada release público, deve ser feita uma auditoria do **artefato efetivamente distribuído** (`.vsix`/bundle), não apenas do lockfile, para confirmar:

- quais arquivos de terceiros entram realmente no pacote;
- licença e copyright de cada material redistribuído;
- eventual obrigação de NOTICE/atribuição;
- compatibilidade do material redistribuído com `GPL-3.0-only`;
- ausência de binários, headers, SDKs ou outros materiais proprietários incorporados por engano.

Essa verificação final do artefato distribuído continua registrada em [`TODO.md`](./TODO.md).

## Regra geral

Nada neste arquivo pretende substituir, reduzir ou ampliar os direitos e obrigações estabelecidos pela licença aplicável a um componente de terceiro. Havendo conflito, a licença válida do componente de terceiro governa aquele componente.
