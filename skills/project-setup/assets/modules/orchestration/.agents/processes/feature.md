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
| 1 | Entender o problema e atualizar requisitos/regras | product | `discovery`, `requirements` | Visão, `requirements.md`, `rules.md`, `RES` se houve investigação |
| 2 | Decidir estrutura, se necessário | architect | `architecture-decision` | `ADR` aceito (ver [`architecture-decision`](architecture-decision.md)) |
| 3 | Especificar comportamento e cenários | product e architect | `spec-writing` | `SPEC` em `Draft` ou `In Review` |
<!-- kit:if ui -->
| 4 | Desenhar, se houver interface | designer, mantenedor | `ui-design` | Design aprovado na seção Interface da `SPEC` ([`ui-change`](ui-change.md), etapas 1 a 4) |
<!-- kit:endif -->
| 5 | Revisar e aprovar a especificação | reviewer, mantenedor | `review` | `SPEC` em `Approved` |
<!-- kit:if plans_archive -->
| 6 | Planejar entrega multi-etapa (quando aplicável) | engineer | `planning` | `PLAN` em `docs/plans/active/` |
<!-- kit:endif -->
<!-- kit:if plans_ephemeral -->
| 6 | Planejar entrega multi-etapa (quando aplicável) | engineer | `planning` | `PLAN` em `docs/plans/` |
<!-- kit:endif -->
| 7 | Implementar | engineer | `implementation`, `testing` | Código, testes e documentação atualizada |
<!-- kit:if ui -->
| 8 | Revisar cada entrega | reviewer; designer na conferência visual | `review` | Relatório de revisão |
<!-- kit:else -->
| 8 | Revisar cada entrega | reviewer | `review` | Relatório de revisão |
<!-- kit:endif -->
| 9 | Validar e propor o encerramento; o mantenedor aprova | engineer (ou orchestrator), reviewer, mantenedor | `testing` | Tabela critério -> evidência (teste ou `VAL`); `SPEC` em `Implemented`, aplicado pelo mantenedor |

Quando o trabalho é dividido entre vários agentes, as etapas 7 e 8 seguem o workflow
[`orchestration`](orchestration.md), e a etapa 9 corresponde à etapa 7 dele: o orquestrador propõe `Implemented`.

## Pontos de decisão

- Depois da etapa 1: o trabalho exige decisão estrutural? Se sim, etapa 2; se não, pular.
<!-- kit:if ui -->
- Depois da etapa 3: há mudança visual? Se sim, etapa 4; se não, pular.
<!-- kit:endif -->
<!-- kit:if plans_archive -->
- Etapa 9: ao concluir um plano em `docs/plans/active/`, alterar status para `Done` e mover para `docs/plans/completed/`.
<!-- kit:endif -->
<!-- kit:if plans_ephemeral -->
- Etapa 9: ao integrar todas as entregas, remover o `PLAN` temporário de `docs/plans/`.
<!-- kit:endif -->
<!-- kit:if safety -->
- Etapa 9: a validação exige ambiente real? Se sim, passar pelo gate de operação irreversível antes e registrar `VAL`
  com `type: real-environment`.
<!-- kit:endif -->

## Conclusão

Todos os critérios de aceite verificados, com evidência no repositório (teste ou `VAL`), revisão aprovada e `SPEC` em
`Implemented`, aplicado pelo mantenedor.

## Retornos

- Revisão reprovada na etapa 5 ou 8: o trabalho volta ao autor da etapa anterior, com o relatório.
- Validação reprovada na etapa 9: volta para a etapa 7, ou para a etapa 3 se o critério estiver errado.
- Comportamento não previsto descoberto na implementação volta para a etapa 3 antes de consolidar o código.
- Os demais retornos seguem [process.md](../../docs/governance/process.md).
