---
name: retrospective
description: Extrair lições de uma execução e transformá-las em propostas verificáveis de mudança em skills, contratos, templates ou artefatos, para revisão por um agente de outro fornecedor e aprovação do mantenedor. Use ao encerrar uma orquestração ou quando o mantenedor pedir uma retrospectiva.
---

# Retrospectiva

## Objetivo

Evitar que o mesmo problema seja redescoberto: registrar o que a execução ensinou como proposta concreta de mudança
no lugar certo, sem aplicar nada antes da revisão e da aprovação.

## Quando usar

- Ao encerrar uma execução do workflow `orchestration`.
- Quando o mantenedor pedir uma retrospectiva de um trabalho.

## Entradas

<!-- kit:if plans_repo -->
- Plano ou pedido que originou a execução.
<!-- kit:else -->
- Especificação ou pedido que originou a execução.
<!-- kit:endif -->
- Relatórios de entrega, inclusive as seções "Desvios", "Itens escalados" e "Dificuldades operacionais".
- Relatórios de revisão e devoluções da execução.
- Histórico da execução na ferramenta de orquestração: inbox, lista de tarefas e falhas ou novas tentativas dos
  despachos (comandos do ambiente vigente em `.agents/adapters/`).
- Sessões anteriores sobre os mesmos temas, pela busca da ferramenta.

## Passos

1. Listar as observações da execução, cada uma com a evidência de onde apareceu: tarefa, relatório, mensagem ou
   commit. Interessam falhas, devoluções, novas tentativas, escaladas, dúvidas repetidas, desvios, dificuldades de
   ferramenta e procedimentos que tiveram de ser reconstruídos.
2. Procurar a mesma observação em execuções e sessões anteriores e registrar a recorrência encontrada.
3. Descartar o que não gera lição: falha pontual sem recorrência e sem custo relevante, preferência sem efeito
   verificável ou algo que já está coberto por um documento que não foi seguido. Neste último caso, a lição é sobre
   por que o documento não foi seguido.
4. Para cada lição restante, escolher um único destino:
   - passo ou critério de uma skill existente em `.agents/skills/`;
   - skill nova, apenas para um procedimento que se repetiu e que nenhuma skill cobre;
   - contrato de papel, workflow ou template em `.agents/`;
   - artefato de produto ou de conhecimento já previsto em `docs/` (pesquisa, ADR, especificação), pelo workflow correspondente;
<!-- kit:if safety -->
   - proposta ao mantenedor, quando o destino for princípios, processo, artefatos ou segurança, que só o mantenedor muda.
<!-- kit:else -->
   - proposta ao mantenedor, quando o destino for princípios, processo ou artefatos, que só o mantenedor muda.
<!-- kit:endif -->
5. Redigir cada proposta como mudança concreta: arquivo, texto atual e texto proposto, motivo e evidência, e como
   saber na próxima execução que a lição funcionou.
<!-- kit:if safety -->
6. Conferir que nenhuma proposta contradiz `docs/`, enfraquece a política de segurança ou fixa agentes e modelos no repositório.
<!-- kit:else -->
6. Conferir que nenhuma proposta contradiz `docs/` ou fixa agentes e modelos no repositório.
<!-- kit:endif -->
7. Entregar o relatório para revisão por um agente de outro fornecedor e depois para aprovação do mantenedor, item
   por item.
8. Aplicar apenas as propostas aprovadas, cada uma pelo caminho do seu destino. Uma lição que muda arquivo
   instalado pelo kit `project-setup` (skills, papéis, workflows e templates de `.agents/`) vira customização local e
   gera conflito no próximo upgrade do kit: registre-a também como proposta ao repositório do kit.
   - em `.agents/`, o orquestrador aplica, em commit com o motivo e a execução de origem na mensagem; se uma skill
     mudou, executar `sh scripts/sync-agent-adapters.sh`;
   - em artefatos de `docs/`, pelo workflow correspondente;
<!-- kit:if safety -->
   - em princípios, processo, artefatos e segurança, apenas o mantenedor aplica.
<!-- kit:else -->
   - em princípios, processo e artefatos, apenas o mantenedor aplica.
<!-- kit:endif -->

## Saídas

Relatório de retrospectiva no modelo `.agents/templates/retrospective-report.md` e, depois da aprovação, o commit com
as propostas aprovadas.

## Critérios de qualidade

- Toda proposta aponta a evidência e um único destino.
- Nada é aplicado antes da revisão e da aprovação do mantenedor.
- Nenhum tipo novo de artefato é criado: a lição vai para um lugar que já existe ou volta ao mantenedor.
- Uma execução sem lições gera um relatório curto que diz isso; não se inventa lição.
