# Workflow: orchestration

## Objetivo

Executar um trabalho dividido com vários agentes ao mesmo tempo, mantendo um único responsável pela coerência do
resultado e sem afrouxar contratos nem gates.

## Início

<!-- kit:if plans_archive -->
Um plano em `docs/plans/active/` (ou especificação aprovada) com tarefas independentes o bastante para execução em paralelo, ou um pedido do mantenedor para dividir o trabalho.
<!-- kit:endif -->
<!-- kit:if plans_ephemeral -->
Um plano em `docs/plans/` (ou especificação aprovada) com tarefas independentes o bastante para execução em paralelo, ou um pedido do mantenedor para dividir o trabalho.
<!-- kit:endif -->
<!-- kit:if plans_external -->
Uma especificação aprovada com tarefas independentes o bastante para execução em paralelo, ou um pedido do mantenedor para dividir o trabalho.
<!-- kit:endif -->

## Pré-requisitos

<!-- kit:if plans_repo -->
- Plano `Active` / `Approved` ou especificação `Approved` (ou pedido na trilha curta ou mínima).
<!-- kit:else -->
- Especificação `Approved` ou pedido do mantenedor na trilha curta ou mínima.
<!-- kit:endif -->
- Contrato do [orquestrador](../roles/orchestrator.md) lido.

## Etapas

| # | Etapa | Responsável | Saída |
|---|---|---|---|
| 0 | Configurar a execução: escada de modelos dos agentes despachados e restrições | orchestrator, mantenedor | Escada confirmada |
| 1 | Decompor o trabalho em tarefas com arquivos disjuntos | orchestrator | Lista de tarefas com papel e classe de risco |
| 2 | Alocar cada tarefa a um degrau da escada, com modelo e esforço explícitos, e indicar as regras aplicáveis | orchestrator | Pedidos de tarefa |
| 3 | Executar cada tarefa em uma área de trabalho isolada; tarefa somente de leitura pode usar a do orquestrador | agente no papel indicado | Relatório de entrega |
| 4 | Conferir a diferença contra as permissões do papel e a evidência de verificação do relatório | orchestrator | Entrega aceita ou devolvida |
| 5 | Revisar com outro agente | reviewer | Relatório de revisão |
| 6 | Integrar, executar `sh scripts/verify.sh` quando houver mudança de código e fazer o commit | orchestrator | Commit na branch de trabalho |
| 7 | Ao integrar a última tarefa de uma especificação, montar a tabela critério -> evidência (teste ou `VAL`) e propor `Implemented`, ou registrar os critérios que faltam; o mantenedor aprova alterando o estado | orchestrator, mantenedor | Proposta de `Implemented` ou lista de critérios pendentes |
<!-- kit:if plans_archive -->
| 8 | Encerrar as tarefas: remover as áreas de trabalho e mover o plano para `docs/plans/completed/` (`Done`) quando concluído | orchestrator | Plano concluído |
<!-- kit:endif -->
<!-- kit:if plans_ephemeral -->
| 8 | Encerrar as tarefas: remover as áreas de trabalho e remover o plano temporário ao concluir a integração | orchestrator | Áreas limpas |
<!-- kit:endif -->
<!-- kit:if plans_external -->
| 8 | Encerrar as tarefas e remover as áreas de trabalho | orchestrator | Áreas limpas |
<!-- kit:endif -->
| 9 | Retrospectiva com a skill `retrospective`, revisada por agente de outro fornecedor | orchestrator, reviewer | Relatório de retrospectiva |
| 10 | Quando houver propostas aprovadas pelo mantenedor, aplicá-las pelo caminho de cada destino | orchestrator, mantenedor | Commit com as lições aprovadas |

As etapas 3 a 6 se repetem para cada tarefa e podem acontecer em paralelo entre tarefas independentes.

## Pontos de decisão

- Etapa 2: a tarefa passa por um gate? Abrir o gate na ferramenta de orquestração, ligado à tarefa, e despachar
  apenas depois da liberação do mantenedor.
- Etapa 4: a entrega saiu das permissões do papel? Devolver ao agente; nunca integrar.
- Etapa 4: falta evidência de verificação, ou ela mostra falha? Devolver ao agente; a devolução conta como falha da
  tarefa.
- Etapa 5: reprovada? Devolver ao autor com o relatório.
- Etapas 4 e 5: duas falhas seguidas da mesma tarefa, somando as devoluções das duas etapas: subir um degrau uma
  vez; depois, escalar ao mantenedor.
- Etapa 6: conflito entre entregas? Resolver se for mecânico; se exigir decisão, escalar.
- Etapa 7: algum critério sem evidência? Não propor `Implemented`; registrar o que falta e devolver ao mantenedor
  como trabalho pendente.

## Conclusão

Todas as tarefas integradas, testes passando, `Implemented` proposto (ou critérios pendentes registrados) para cada
especificação concluída e retrospectiva entregue ao mantenedor. As propostas aprovadas podem ser
aplicadas depois do encerramento das tarefas.

## Retornos

Uma tarefa revela lacuna na especificação: pausar as tarefas dependentes e devolver a lacuna ao mantenedor pelo
workflow [`feature`](feature.md), etapa 3.
