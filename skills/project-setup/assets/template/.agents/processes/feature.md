# Workflow: feature

Trilha completa para funcionalidade nova ou mudança de comportamento relevante.

## Objetivo

Levar uma necessidade do entendimento do problema até uma funcionalidade validada, com todos os artefatos
rastreáveis.

## Início

Pedido do mantenedor, problema observado ou resultado de validação que exige comportamento novo.

## Pré-requisitos

- Nenhum. Se o pedido já cabe em uma especificação existente, use o workflow [`fix`](fix.md).

## Etapas

| # | Etapa | Papel | Skill | Saída |
|---|---|---|---|---|
| 1 | Entender o problema | product | `discovery` | Escopo, fora do escopo, `RES` se houve investigação |
| 2 | Definir requisitos | product | `requirements` | `FR`, `NFR`, `RULE` em `Proposed` |
| 3 | Revisar e aprovar os requisitos | reviewer, mantenedor | `review` | Requisitos em `Approved` |
| 4 | Decidir estrutura, se necessário | architect | `architecture-decision` | ADR aceito (ver [`architecture-decision`](architecture-decision.md)) |
| 5 | Especificar | product e architect | `spec-writing` | `SPEC` em `Draft` |
| 6 | Desenhar, se houver interface | designer, mantenedor | `ui-design` | Design aprovado registrado na seção Interface da `SPEC` ([`ui-change`](ui-change.md), etapas 1 a 4) |
| 7 | Revisar e aprovar a especificação | reviewer, mantenedor | `review` | `SPEC` em `Approved` |
| 8 | Planejar | engineer | `planning` | `PLAN` em `Draft` |
| 9 | Revisar e aprovar o plano | reviewer, mantenedor | `review` | `PLAN` em `Approved` |
| 10 | Implementar tarefa a tarefa | engineer | `implementation`, `testing` | Código, testes, documentação; `PLAN` em `In Progress` |
| 11 | Revisar cada entrega | reviewer; designer na conferência visual | `review` | Relatório de revisão |
| 12 | Validar | engineer e reviewer; mantenedor quando há ambiente real | `testing` | Critérios de aceite verificados; `VAL` se houve ambiente real |
| 13 | Encerrar | mantenedor | — | `SPEC` em `Implemented`, `PLAN` em `Done`, requisitos em `Implemented` |

Quando o trabalho é dividido entre agentes, as etapas 10 a 12 seguem o workflow [`orchestration`](orchestration.md).

## Pontos de decisão

- Depois da etapa 3: o trabalho exige decisão estrutural? Se sim, etapa 4; se não, pular.
- Depois da etapa 5: há mudança visual? Se sim, etapa 6; se não, pular.
- Etapa 12: a validação exige ambiente real? Se sim, passar pelo gate de operação irreversível antes.

## Conclusão

Todos os critérios de aceite verificados e os artefatos nos estados finais da etapa 13.

## Retornos

- Revisão reprovada nas etapas 3, 7, 9 ou 11: o trabalho volta ao autor da etapa anterior, com o relatório.
- Validação reprovada na etapa 12: volta para a etapa 10, ou para a etapa 5 se o critério estiver errado.
- Comportamento não previsto descoberto na implementação volta para a etapa 5 antes de qualquer código.
- Os demais retornos seguem a tabela de [process.md](../../docs/governance/process.md#retornos).
