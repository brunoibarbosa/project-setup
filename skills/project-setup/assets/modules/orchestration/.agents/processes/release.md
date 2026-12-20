# Workflow: release

## Objetivo

Publicar uma versão a partir da branch de trabalho, com histórico de mudanças, aviso de terceiros e tag, mantendo a
branch principal e a de trabalho com o histórico ligado. As regras estão em
[process.md](../../docs/governance/process.md#versões) e em
[coding-standards.md](../../docs/governance/coding-standards.md#versionamento); este workflow define a sequência.

## Início

O mantenedor decide publicar uma versão.

## Pré-requisitos

- A branch de trabalho compila, passa em todos os testes e atende à Definition of Done.
- Toda especificação incluída na versão está `Implemented`, com cada critério de aceite ligado a um teste ou a um
  `VAL`. `sh scripts/check-docs.sh --release` falha se alguma especificação continua `Approved`; uma especificação
  `Approved` que fica de fora da versão, por decisão do mantenedor, é listada em `CHECK_DOCS_RELEASE_ALLOW`.
  Especificações em `Draft` ou `In Review` são apenas listadas, porque não entram na versão; o revisor confere que
  nenhuma delas é uma emenda de comportamento que a versão já entrega.
- O perfil do projeto define a estratégia de merge da release e o comando do aviso de terceiros.

## Etapas

| # | Etapa | Papel | Saída |
|---|---|---|---|
| 1 | Definir o número da versão, seguindo versionamento semântico | mantenedor | Número da versão |
| 2 | Atualizar `CHANGELOG.md`, a versão nos arquivos de build e `THIRD_PARTY_NOTICES.md` (gerado pelo comando do perfil) | engineer | Commit de versão na branch de trabalho |
| 3 | Conferir as licenças do aviso e sinalizar as que exigem decisão do mantenedor | engineer | Relatório da conferência |
| 4 | Revisar a Definition of Done geral, o estado dos artefatos (`sh scripts/check-docs.sh --release`), o commit de versão e o aviso | reviewer | Relatório de revisão |
| 5 | Liberar a versão (gate) | mantenedor | Aprovação |
| 6 | Integrar a branch de trabalho na principal pela estratégia do perfil, criar a tag `vX.Y.Z` e, com `squash`, fazer o merge de volta na branch de trabalho | mantenedor, ou agente por delegação | Merge e tag na principal; branches com histórico ligado |
| 7 | Publicar o artefato com o aviso de terceiros e as notas de versão | mantenedor, ou agente por delegação | Versão publicada |

A etapa 5 nunca é delegada. As etapas 6 e 7 só são executadas por agente com delegação explícita do mantenedor,
registrada no pull request de release ou na ferramenta de orquestração, com os comandos exatos; o agente executa
apenas esses comandos e relata o commit integrado, a tag e a publicação.

## Pontos de decisão

- Etapas 3 e 4: qualquer problema bloqueante volta para correção na branch de trabalho antes de seguir.
- Etapa 2: o perfil não tem comando de aviso de terceiros? Parar e levar ao mantenedor; o aviso não é escrito à mão.
- Etapa 3: licença desconhecida, copyleft forte ou que exige reproduzir texto ou NOTICE? Decisão do mantenedor antes
  do gate.
- Etapa 6: primeira versão? Se a principal não existe, ela nasce da branch de trabalho no commit de versão; se existe
  com outro histórico, o merge com `--allow-unrelated-histories` só acontece com confirmação do mantenedor.

## Conclusão

Tag publicada na branch principal, branch principal e branch de trabalho com o histórico ligado e versão disponível
com o aviso de terceiros.

## Retornos

- Revisão reprovada na etapa 4: volta para a etapa 2.
- Defeito encontrado depois da publicação: corrigir pelo workflow [`fix`](fix.md) na branch de trabalho e publicar
  uma nova versão.
