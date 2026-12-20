---
name: spec-writing
description: Escrever ou atualizar uma especificação (SPEC) com comportamento, cenários, critérios de aceite, casos-limite e erros verificáveis. Use antes de implementar uma funcionalidade ou integração, ou quando um comportamento existente precisa mudar.
---

# Escrita de especificação

## Objetivo

Descrever o comportamento esperado de forma que qualquer pessoa ou agente consiga implementá-lo e verificá-lo sem
precisar adivinhar.

## Quando usar

- Funcionalidade ou integração nova (trilha completa).
- Mudança de comportamento em uma especificação existente.
<!-- kit:if safety -->
- Integração com sistema externo, depois que a investigação confirmou o mecanismo.
<!-- kit:else -->
- Integração com sistema ou API externa.
<!-- kit:endif -->

## Entradas

- Requisitos (`docs/product/requirements.md`) e regras de negócio (`docs/product/rules.md`) aplicáveis.
- ADRs relacionados.
- Pesquisas (`RES`), quando houver investigação técnica.
<!-- kit:if ui -->
- Design aprovado, no caso de mudança visual.
<!-- kit:endif -->

## Passos

1. Definir escopo e fora do escopo.
2. Se surgirem novos requisitos ou regras, registrá-los em `docs/product/requirements.md` ou `docs/product/rules.md`.
3. Descrever o comportamento do ponto de vista de quem usa ou de quem integra.
4. Escrever cenários concretos no formato Dado / Quando / Então.
5. Derivar critérios de aceite numerados (`AC-n`), cada um verificável por teste automatizado ou, quando não
   automatizável, por relatório de verificação (`VAL`).
6. Listar casos-limite e erros, com o estado em que o sistema e o ambiente ficam em cada erro.
<!-- kit:if safety -->
7. Em integrações, descrever o contrato e marcar o que é confirmado e o que é apenas observado.
<!-- kit:else -->
7. Em integrações, descrever o contrato, formatos e tratamento de falhas.
<!-- kit:endif -->
<!-- kit:if ui -->
8. Quando houver mudança visual, estruturar a seção **Interface** no formato mínimo do template (layout, tabela de
   estados visíveis, textos principais, referência externa opcional e registro da aprovação); caso contrário, registrar
   "Sem mudança visual.".
<!-- kit:endif -->
9. Triar cada decisão tomada durante a escrita. Decisão estrutural (contrato entre partes, dado persistido,
   tecnologia, escopo do produto, política transversal; lista na skill `architecture-decision`) vira ADR por essa
   skill, e a especificação só cita o ADR no corpo e em `related`. Detalhe de comportamento fica no corpo, sem
   tabela de decisões nem alternativas descartadas.
10. Perguntas em aberto ficam numa seção própria apenas enquanto a especificação está `Draft`. Antes de `In Review`,
    cada resposta vai para o corpo (ou para um ADR) e a seção é removida.
11. Preencher `related` com os IDs reais e deixar o estado `Draft` ou `In Review`.
12. Ao mudar uma especificação existente, reescrever o trecho afetado no lugar, para que o corpo continue
    descrevendo o comportamento vigente; acrescentar uma linha ao Histórico (data, seções e motivo curto). Uma
    especificação `Approved` ou `Implemented` volta para `In Review` e é aprovada de novo.
13. Manter uma especificação por capacidade. Quando ela passar do limite de tamanho (padrão de 800 linhas, ver
    `docs/governance/artifacts.md`), dividir por área em especificações ligadas por `related`.

## Saídas

- `SPEC` em `docs/specs/`.
- `docs/product/requirements.md` e `docs/product/rules.md` atualizados, quando aplicável.

## Critérios de qualidade

- Nenhum critério de aceite depende de interpretação.
- Erros e casos-limite estão cobertos, não só o caminho feliz.
- A especificação não contém ordem de trabalho nem tarefas.
- O corpo descreve o comportamento vigente: sem marcadores de onda, lote, versão ou data ("desde a onda 3",
  "Decisões da versão 0.2"); onda e lote são termos de execução e não entram em especificação, ADR nem changelog.
- O Histórico tem uma linha por mudança, sem aprovações nem decisões.
- Não há tabela de decisões com alternativas; cada decisão estrutural tem ADR citado.
- Fora de `Draft`, não há seção de perguntas em aberto ou pendentes.
<!-- kit:if safety -->
- Nenhuma operação irreversível usa formato que não esteja confirmado.
<!-- kit:endif -->
