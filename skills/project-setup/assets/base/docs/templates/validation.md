---
id: VAL-000
title: <título em português>
type: manual
created: AAAA-MM-DD
updated: AAAA-MM-DD
related: []
---

# VAL-000 — <título>

<!-- kit:if safety -->
<!-- Relatório de verificação: registra a conferência de critérios de aceite que não são verificáveis por teste
automatizado. `type` é `manual` (conferência sem ambiente real) ou `real-environment` (conferência em ambiente real,
que só acontece depois da liberação do gate de operação irreversível). -->
<!-- kit:else -->
<!-- Relatório de verificação: registra a conferência de critérios de aceite que não são verificáveis por teste
automatizado. `type` é `manual` (conferência feita por uma pessoa ou agente) ou `real-environment` (conferência em
ambiente real, como homologação ou produção). -->
<!-- kit:endif -->

## Objetivo

<!-- O que foi conferido e contra quais critérios de aceite. -->

## Ambiente

<!-- kit:if safety -->
<!-- Versão do produto (commit), sistema, configuração, dados e qualquer condição relevante. Em `real-environment`,
cite a liberação do gate. -->
<!-- kit:else -->
<!-- Versão do produto (commit), sistema, configuração, dados e qualquer condição relevante. -->
<!-- kit:endif -->

## Procedimento

1.

## Resultados

| Critério | Resultado | Observação |
|---|---|---|
| SPEC-000 AC-1 | aprovado / reprovado | |

## Conclusão

<!-- Se a conferência aprova os critérios e o que ficou pendente. -->
