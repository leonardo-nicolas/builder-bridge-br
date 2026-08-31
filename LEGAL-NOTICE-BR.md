# Aviso jurídico — Brasil

> Documento informativo. Não constitui parecer ou consultoria jurídica.

O **Builder Bridge BR** é distribuído sob a **GNU General Public License versão 3 somente (`GPL-3.0-only`)**. A licença governante é o texto original em inglês disponível em [`LICENSE.md`](./LICENSE.md). A tradução em [`LICENSE-PT-BR.md`](./LICENSE-PT-BR.md) é não oficial e serve apenas para facilitar a compreensão.

## 1. Direito autoral de programa de computador no Brasil

A **Lei nº 9.609, de 19 de fevereiro de 1998**, trata especificamente da proteção da propriedade intelectual de programas de computador no Brasil.

O art. 2º estabelece que o regime de proteção aplicável a programa de computador é o conferido às obras literárias pela legislação de direitos autorais e conexos, observadas as regras específicas da própria Lei nº 9.609/1998. O § 3º do mesmo artigo estabelece que a proteção independe de registro.

Fonte oficial:

- Presidência da República — Lei nº 9.609/1998: https://www.planalto.gov.br/ccivil_03/leis/l9609.htm

A **Lei nº 9.610, de 19 de fevereiro de 1998**, que consolida a legislação brasileira de direitos autorais, também inclui expressamente os programas de computador entre as obras intelectuais protegidas no art. 7º, XII, ressalvando a legislação específica aplicável a software. O art. 18 igualmente dispõe que a proteção dos direitos autorais independe de registro.

Fonte oficial:

- Presidência da República — Lei nº 9.610/1998: https://www.planalto.gov.br/ccivil_03/leis/l9610.htm

Em termos práticos, a licença GPL não “cria” o direito autoral do projeto. O direito autoral decorre da criação da obra e da legislação aplicável; a GPL é o instrumento pelo qual os titulares concedem permissões para uso, modificação e distribuição, condicionadas aos termos da licença.

## 2. Copyleft e disponibilidade do código-fonte

A escolha por `GPL-3.0-only` expressa a política do projeto de manter livres as versões distribuídas e obras derivadas abrangidas pela GPL.

Em especial, a GPLv3 contém regras de transmissão de código-fonte e código-objeto, incluindo a obrigação de disponibilizar o **Código-Fonte Correspondente** nas hipóteses aplicáveis quando uma obra abrangida é transmitida em forma não fonte.

Isso não significa que toda alteração feita de forma privada ou exclusivamente interna tenha de ser publicada. A obrigação depende do tipo de uso e, principalmente, dos atos de transmissão/distribuição previstos na GPLv3.

## 3. Patentes: GPLv3 e legislação brasileira

A seção 11 da GPLv3 contém disposições específicas sobre patentes. Entre elas, cada contribuidor concede uma licença de patente não exclusiva, mundial e livre de royalties sobre determinadas reivindicações essenciais controladas por esse contribuidor, nos limites descritos pela própria GPLv3.

Essa disposição **não registra uma patente, não cria uma patente e não garante que exista matéria patenteável**.

No Brasil, a **Lei nº 9.279, de 14 de maio de 1996** — Lei da Propriedade Industrial — estabelece no art. 10, V, que **“programas de computador em si”** não são considerados invenção nem modelo de utilidade.

Fonte oficial:

- Presidência da República — Lei nº 9.279/1996: https://www.planalto.gov.br/ccivil_03/leis/l9279.htm

Questões envolvendo invenções implementadas por computador, hardware, processos técnicos ou matéria que ultrapasse “programa de computador em si” exigem análise patentária específica e não devem ser inferidas apenas da licença deste projeto.

## 4. RAD Studio, C++Builder, Delphi e outros softwares externos

A GPL do Builder Bridge BR abrange apenas material sobre o qual seus respectivos titulares tenham poder para conceder essa licença.

O projeto foi desenhado para interoperar com ferramentas instaladas separadamente pelo usuário, como RAD Studio, C++Builder, Delphi, compiladores, linkers, SDKs e componentes de terceiros. O simples fato de o Builder Bridge BR localizar, invocar ou trocar arquivos com essas ferramentas não pretende relicenciá-las sob GPL.

O Builder Bridge BR não deve distribuir como parte do seu código GPL, sem autorização adequada, binários, bibliotecas, headers, runtimes, arquivos de licença, mecanismos de ativação ou outros materiais proprietários da Embarcadero/Idera, Microsoft ou de fornecedores de componentes.

Os produtos RAD Studio, Delphi e C++Builder permanecem sujeitos aos contratos/licenças próprios da Embarcadero/Idera. O portal jurídico oficial da Embarcadero/Idera mantém os acordos aplicáveis:

- https://www.ideracorp.com/legal/embarcadero

A arquitetura deste projeto pressupõe que o usuário possua a instalação e os direitos de uso necessários para o software externo que decidir utilizar.

## 5. Projetos e código do usuário

O uso do Builder Bridge BR para ler, editar, compilar, gerar metadados ou manipular arquivos como `.cbproj`, `.groupproj`, `.cpp`, `.h`, `.hpp`, `.pas`, `.dfm` ou outros arquivos do workspace **não relicencia automaticamente o projeto do usuário sob GPL**.

A licença do código gerado ou compilado depende de sua origem, do código do usuário e das licenças das bibliotecas, runtimes e demais componentes efetivamente incorporados ao produto final.

## 6. Marcas e independência do projeto

Builder Bridge BR é um projeto independente e não oficial.

Nomes como **RAD Studio**, **Delphi**, **C++Builder**, **Visual Studio Code**, **PowerShell** e nomes de componentes de terceiros são utilizados apenas de forma nominativa/referencial para indicar compatibilidade ou integração técnica. Nenhuma licença de marca é concedida pela GPL deste projeto.

## 7. Referências

- GNU GPL v3: https://www.gnu.org/licenses/gpl-3.0.html
- Informações da FSF sobre traduções não oficiais: https://www.gnu.org/licenses/translations.html
- Lei nº 9.609/1998: https://www.planalto.gov.br/ccivil_03/leis/l9609.htm
- Lei nº 9.610/1998: https://www.planalto.gov.br/ccivil_03/leis/l9610.htm
- Lei nº 9.279/1996: https://www.planalto.gov.br/ccivil_03/leis/l9279.htm
- Portal jurídico Embarcadero/Idera: https://www.ideracorp.com/legal/embarcadero

## 8. Limite deste documento

Este arquivo registra a intenção de licenciamento e algumas referências jurídicas relevantes para o contexto brasileiro. Ele não substitui análise profissional sobre um caso concreto, especialmente em temas como compatibilidade de licenças, redistribuição de runtimes, patentes, marcas, contratos de licença de software, distribuição comercial ou engenharia reversa.
