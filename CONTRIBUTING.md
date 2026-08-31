# Contribuindo com o Builder Bridge BR

Obrigado por considerar uma contribuição.

## Licença das contribuições

O Builder Bridge BR adota:

```text
GPL-3.0-only
```

Ao enviar uma contribuição para inclusão no projeto, você concorda que sua contribuição será disponibilizada sob a **GNU General Public License versão 3 somente (`GPL-3.0-only`)**, juntamente com o restante do código ao qual ela se aplica.

Você mantém os direitos autorais sobre sua contribuição, salvo acordo escrito específico em contrário. Este projeto não exige, por padrão, cessão integral de copyright nem autorização geral para relicenciamento proprietário.

## Declaração de origem

Ao contribuir, você declara que possui direito de enviar aquele código e de licenciá-lo sob `GPL-3.0-only`.

Não envie:

- código copiado de software proprietário sem autorização compatível;
- headers, bibliotecas, binários, SDKs ou fontes da Embarcadero/Idera que não possam ser redistribuídos;
- código de componentes comerciais de terceiros;
- chaves, serial numbers, arquivos de licença, tokens ou credenciais;
- material cuja licença seja incompatível com a GPLv3;
- código obtido por meios que violem contrato, lei ou direitos de terceiros.

## Signed-off-by

Contribuições podem usar o mecanismo `Signed-off-by` no commit para registrar autoria e direito de contribuição, por exemplo:

```text
Signed-off-by: Nome do Contribuidor <email@example.com>
```

A intenção é manter uma trilha simples de procedência sem transferir automaticamente o copyright do contribuidor ao mantenedor.

## Código de terceiros

Se sua contribuição precisar utilizar material de terceiro, informe no PR:

- origem;
- autor/titular;
- URL oficial;
- licença;
- versão;
- justificativa de compatibilidade com `GPL-3.0-only`.

Quando necessário, atualize [`THIRD_PARTY_NOTICES.md`](./THIRD_PARTY_NOTICES.md).

## RAD Studio e toolchain proprietário

Contribuições devem preservar a separação arquitetural entre o Builder Bridge BR e o toolchain proprietário instalado pelo usuário.

Prefira:

- detectar instalações existentes;
- invocar executáveis por caminho absoluto;
- utilizar interfaces documentadas;
- ler `.cbproj`/`.groupproj` e arquivos gerados de forma compatível;
- nunca embutir binários ou materiais proprietários da Embarcadero/Idera no repositório GPL sem permissão adequada.

## Alterações de licença

Mudanças na licença principal do projeto são alterações jurídicas relevantes e não devem ser feitas incidentalmente em um PR técnico.

Contribuições aceitas sob `GPL-3.0-only` não concedem, por si só, permissão automática para que terceiros relicenciem essas contribuições como software proprietário.

## Estilo técnico

- Preserve UTF-8.
- No PowerShell, mantenha compatibilidade mínima com Windows PowerShell 5.1 quando a rotina suportar esse ambiente, ainda que PowerShell 7+ seja preferido.
- Não faça seleção arbitrária de uma instalação RAD quando houver múltiplas instalações e não existir preferência configurada.
- Preserve backups antes de modificar `.cbproj`/`.groupproj`.
- Mudanças estruturais feitas pelo Builder Bridge devem atualizar a Tree View da extensão.
- Mudanças externas feitas pelo RAD Studio continuam dependendo de refresh/reabertura quando o próprio RAD não recarrega a estrutura do Project Manager.

## Testes antes do PR

Quando aplicável:

```powershell
npm install
npm run compile
```

Teste em Windows com uma instalação real e licenciada do RAD Studio quando a mudança depender de compiladores, MSBuild, DCC, BDS ou estruturas específicas de `.cbproj`.

## Segurança

Não esconda comandos elevados ou ações de sistema. Qualquer operação administrativa deve ter finalidade clara, consentimento explícito do usuário e logs suficientes para auditoria.
