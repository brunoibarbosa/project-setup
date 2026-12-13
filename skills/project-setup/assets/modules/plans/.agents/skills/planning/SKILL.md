---
name: planning
description: Derivar um plano temporário de execução (PLAN) a partir de uma especificação aprovada, com estratégia, passos verificáveis, dependências e riscos. Use antes de implementar trabalho multi-etapa ou dividido entre agentes.
---

# Planejamento

## Objetivo

Transformar uma especificação aprovada em um plano de execução conciso e autocontido, em uma ordem que mantém o
projeto funcionando a cada passo.

## Quando usar

- Especificação aprovada com múltiplas etapas de implementação.
- Trabalho que precisa ser dividido entre agentes.

Na trilha curta ou em mudanças simples, o plano é dispensado.

## Entradas

- Especificação `Approved` e seus critérios de aceite.
- ADRs e arquitetura vigentes (`docs/architecture/overview.md`).
- Estado atual do código.

## Passos

1. Definir o escopo do plano: quais especificações (ou partes delas) ele entrega.
2. Escolher a estratégia e justificar a ordem.
3. Decompor em passos pequenos e verificáveis, mantendo o projeto compilando e testável a cada passo.
4. Mapear dependências entre passos e com outros trabalhos.
<!-- kit:if orchestration -->
   - Marcar os passos independentes que podem rodar em paralelo, com arquivos disjuntos.
<!-- kit:endif -->
5. Identificar riscos (impacto e mitigação) e gates aplicáveis.
<!-- kit:if plans_archive -->
6. Criar o arquivo `PLAN-NNN-<slug>.md` em `docs/plans/active/` usando `docs/templates/plan.md`, com estado `Draft` ou `Active`.
<!-- kit:else -->
6. Criar o arquivo `PLAN-NNN-<slug>.md` em `docs/plans/` usando `docs/templates/plan.md`, com estado `Draft` ou `Active`.
<!-- kit:endif -->

## Saídas

<!-- kit:if plans_archive -->
- `PLAN` em `docs/plans/active/`.
<!-- kit:else -->
- `PLAN` em `docs/plans/`.
<!-- kit:endif -->

## Encerramento

<!-- kit:if plans_archive -->
- Ao concluir a entrega e integrar o código, promover o que for permanente (da seção "Decisões e descobertas", se
  usada) para `ADR` ou `SPEC`, atualizar `status` para `Done` (ou `Cancelled` se abandonado) e mover o arquivo para
  `docs/plans/completed/`.
<!-- kit:else -->
- Ao concluir e integrar a entrega, promover o que for permanente (da seção "Decisões e descobertas", se usada) para
  `ADR` ou `SPEC` e remover o arquivo de `docs/plans/`.
<!-- kit:endif -->

## Critérios de qualidade

- Todo passo tem critério de verificação objetivo.
- O plano não acrescenta requisitos nem comportamento fora da especificação.
- Planos não são usados como documentação permanente nem como rastreador contínuo de projeto.
