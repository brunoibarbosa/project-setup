# Workflow: release

## Objetivo

Publicar uma versão a partir da branch de trabalho, com histórico de mudanças, atribuições de terceiros e tag.

## Início

O mantenedor decide publicar uma versão.

## Pré-requisitos

- A branch de trabalho compila, passa em todos os testes e atende à Definition of Done.
- Toda especificação incluída na versão está `Implemented`, com cada critério de aceite ligado a um teste ou a um
  `VAL`. `sh scripts/check-docs.sh --release` falha se alguma especificação continua `Approved`; uma especificação
  `Approved` que fica de fora da versão, por decisão do mantenedor, é listada em `CHECK_DOCS_RELEASE_ALLOW`.

## Etapas

| # | Etapa | Papel | Saída |
|---|---|---|---|
| 1 | Definir o número da versão, seguindo versionamento semântico | mantenedor | Número da versão |
| 2 | Atualizar o histórico de mudanças, a versão nos arquivos de build e o aviso de terceiros | engineer | Commit de versão na branch de trabalho |
| 3 | Conferir licenças das dependências e as atribuições exigidas | engineer | Relatório da conferência |
| 4 | Revisar a Definition of Done geral, o estado dos artefatos (`sh scripts/check-docs.sh --release`) e o commit de versão | reviewer | Relatório de revisão |
| 5 | Liberar a versão (gate) | mantenedor | Aprovação |
| 6 | Fazer o merge da branch de trabalho na branch principal e criar a tag `vX.Y.Z` | mantenedor | Merge e tag na branch principal |
| 7 | Publicar o artefato com o aviso de terceiros e as notas de versão | mantenedor | Versão publicada |

As etapas 5 a 7 são exclusivas do mantenedor. Agentes preparam, mas não executam.

## Pontos de decisão

- Etapas 3 e 4: qualquer problema bloqueante volta para correção na branch de trabalho antes de seguir.

## Conclusão

Tag publicada na branch principal e versão disponível com as atribuições de terceiros.

## Retornos

- Revisão reprovada na etapa 4: volta para a etapa 2.
- Defeito encontrado depois da publicação: corrigir pelo workflow [`fix`](fix.md) na branch de trabalho e publicar
  uma nova versão.
