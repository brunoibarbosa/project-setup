---
name: planning
description: Derivar um plano de implementação (PLAN) de uma especificação aprovada, com estratégia, tarefas pequenas, dependências e riscos. Use antes de implementar trabalho da trilha completa ou quando um trabalho precisar ser dividido entre agentes.
---

# Planejamento

## Objetivo

Transformar uma especificação aprovada em trabalho executável, em uma ordem que mantém o projeto funcionando a cada
passo.

## Quando usar

- Especificação aprovada pronta para implementação.
- Trabalho que precisa ser dividido entre agentes.

Na trilha curta, uma única tarefa basta e o plano pode ser dispensado.

## Entradas

- Especificação `Approved` e seus critérios de aceite.
- ADRs e arquitetura vigentes.
- Estado atual do código.

## Passos

1. Definir o escopo do plano: quais especificações, ou partes delas, ele entrega.
2. Escolher a estratégia e justificar a ordem.
3. Decompor em tarefas pequenas, cada uma com critério de conclusão e que deixe o projeto compilando e com os testes
   passando.
4. Mapear dependências entre tarefas e com outros trabalhos.
5. Marcar as tarefas independentes, que podem ser executadas em paralelo, e os arquivos que cada uma toca.
6. Identificar riscos, com impacto e mitigação.
7. Indicar as tarefas que passam por gate.
8. Criar o plano com o template e o próximo identificador livre, com estado `Draft`.

## Saídas

- `PLAN` em `docs/plans/`.

## Critérios de qualidade

- Toda tarefa tem critério de conclusão verificável.
- A ordem mantém o projeto funcional a cada tarefa concluída.
- O plano não acrescenta requisitos nem comportamento fora da especificação.
- Tarefas que passam por gate estão sinalizadas.
