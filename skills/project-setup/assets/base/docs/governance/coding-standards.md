# Padrões de código

Regras para todo o código do projeto. As decisões estruturais por trás delas estão nos ADRs; aqui fica como
aplicá-las no dia a dia. A estratégia de testes está em [test-strategy.md](../quality/test-strategy.md). Stack,
comandos e ferramentas estão no [perfil do projeto](project-profile.md).

## Idioma

- Nomes, comentários e mensagens de log em inglês.
- Textos visíveis ao usuário no idioma definido no [perfil do projeto](project-profile.md).

## Arquitetura

- Dependências apontam em uma direção: o núcleo de domínio não depende da interface nem dos adaptadores externos.
- As fronteiras para o mundo externo são interfaces definidas pelo domínio; as implementações concretas ficam nos adaptadores.
- O ponto de entrada do aplicativo apenas compõe: liga a interface ou CLI ao domínio e aos adaptadores.
- **Núcleo funcional, casca imperativa:** o núcleo calcula (estado, validações, regras, transformações); efeitos colaterais e I/O ficam nos adaptadores.
- Operações de I/O bloqueantes ou chamadas externas não devem travar o fluxo interativo ou a renderização da interface.
- Uma integração nova entra como implementação das interfaces existentes, sem acoplar o núcleo ao adaptador.

## Design de tipos e módulos

- **SOLID, adaptado à linguagem:** interfaces pequenas e com uma responsabilidade; dependências por abstrações, não por implementações concretas.
- **Estados inválidos difíceis de representar:** valores com invariantes são validados na fronteira e modelados em tipos explícitos antes de chegarem às operações críticas.
- Erros e estados são explícitos no retorno ou no modelo, não em sinalizações implícitas ou variáveis globais.
- Evite abstrações especulativas, herança artificial ou objetos "faz-tudo".

## Erros

- Funções que podem falhar retornam ou propagam erros explícitos com contexto suficiente para diagnóstico.
- Nenhum erro é ignorado silenciosamente; se não puder ser tratado localmente, sobe com contexto claro.
- Não use atalhos que derrubam o processo em código de produção (como abortar sem tratamento, exceções não capturadas ou retornos forçados), salvo invariante comprovada e documentada no local.
- Mensagens de erro dizem o que aconteceu e o que fazer.

## Recursos de baixo nível (quando aplicável)

- Se a linguagem permitir código de baixo nível ou sem verificação de memória, ele é proibido no núcleo de domínio e restrito a adaptadores onde não há alternativa segura.
- Cada trecho exige justificativa explícita explicando por que as invariantes estão garantidas e deve ficar encapsulado atrás de uma API segura.

## Documentação

- Todo item público de API ou módulo tem comentário de documentação.
- Comentários explicam o porquê; o código diz o quê.
- Formatos de arquivo, protocolos e contratos citam, no comentário, a referência ou `SPEC` correspondente.
- Um `TODO` registra o motivo e o contexto ou identificador relacionado, quando houver.

## Testes

- Lógica e contratos são escritos preferencialmente com o teste primeiro, usando fixtures e sistemas simulados.
<!-- kit:if ui -->
- Adaptadores externos e interface são testados com testes de integração, contratos e validações adequadas à stack.
<!-- kit:else -->
- Adaptadores externos são testados com testes de integração e contratos adequados à stack.
<!-- kit:endif -->
- Toda implementação de uma mesma interface passa pela mesma bateria de testes de contrato.
- Dados de referência gravados nunca são regenerados automaticamente a partir do código que verificam.

## Regras da stack

<!-- Regras próprias da linguagem, do framework e das ferramentas deste projeto (por exemplo, organização de pacotes,
convenções do framework, padrões de concorrência). Ficam aqui, e não em outro documento de padrões; só entra o que
está verificado no repositório ou foi confirmado pelo mantenedor. -->

## Formatação e lint

- O formatter do projeto é obrigatório; a configuração fica versionada.
- O lint não pode ter avisos.
- Qualquer supressão local de lint exige comentário justificando a exceção.
- Comandos exatos no [perfil do projeto](project-profile.md).

## Dependências

- Uma dependência nova precisa de motivo e é avaliada por tamanho, manutenção, licença e segurança.
- Uma dependência só é declarada quando passa a ser usada.
- Configurações de lint e build comuns ficam centralizadas.
- Dependências distribuídas com o produto respeitam as atribuições de licença exigidas, registradas no aviso de
  terceiros (ver [Versionamento](#versionamento)).

## Segurança

- Nenhum segredo, credencial, token ou dado pessoal é versionado ou escrito em log.
- Toda entrada externa é validada antes de ser usada em uma operação.
<!-- kit:if safety -->
- Operações irreversíveis seguem a [política de segurança](safety.md).
<!-- kit:endif -->
- Dados reais do usuário nunca são usados em teste; use fixtures sintéticas ou pastas temporárias isoladas.

## Verificações

Antes de cada commit que toca código, formatação e lint; antes de entregar ou integrar, também os testes (no Windows, execute `sh` via Git Bash):

```sh
sh scripts/verify.sh
```

Modos:

- `sh scripts/verify.sh`: verificação completa, antes de integrar;
- `sh scripts/verify.sh -- <argumentos>`: formatação, lint e testes focados;
- `sh scripts/verify.sh --staged`: formatação, lint, checagem de docs e sincronização de adaptadores usada pelo hook.

O hook `.githooks/pre-commit` é ativado uma vez por clone, e vale também para as worktrees do clone:

```sh
git config core.hooksPath .githooks
```

Nunca se contorna o hook com `--no-verify`; uma falha é corrigida ou relatada. Faz parte da Definition of Done de
[process.md](process.md).

## Versionamento

- Versionamento semântico.
- O histórico de mudanças (`CHANGELOG.md`) segue o formato Keep a Changelog, com uma ou duas linhas por mudança
  visível a quem usa ou integra e a especificação citada (`SPEC-xxx`) quando houver. Não copia textos de interface,
  detalhes de implementação nem listas de commits: o detalhe fica na especificação.
- O aviso de terceiros fica em `THIRD_PARTY_NOTICES.md`, na raiz, e é atualizado no commit de versão:
  - escopo: dependências distribuídas com o produto ou executadas em produção, diretas e transitivas; ferramentas
    de desenvolvimento, teste e build ficam de fora;
  - conteúdo mínimo: resumo por licença, tabela componente / versão / licença, e o comando e a data da geração;
  - gerado pelo comando "Aviso de terceiros" do [perfil do projeto](project-profile.md#comandos), nunca à mão;
  - licença desconhecida, copyleft forte ou que exige reproduzir texto ou arquivo NOTICE (por exemplo, Apache-2.0
    com NOTICE, MPL-2.0) vai para decisão do mantenedor antes da liberação da versão.
