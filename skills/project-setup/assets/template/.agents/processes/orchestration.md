# Workflow: orchestration

## Objetivo

Executar um plano com vários agentes ao mesmo tempo, mantendo um único responsável pela coerência do resultado e
sem afrouxar contratos nem gates.

## Início

Um plano aprovado com tarefas independentes o bastante para serem executadas em paralelo, ou um pedido do
mantenedor para dividir o trabalho.

## Pré-requisitos

- Plano `Approved`, ou pedido do mantenedor na trilha curta ou mínima.
- Contrato do [orquestrador](../roles/orchestrator.md) lido.

## Etapas

| # | Etapa | Responsável | Saída |
|---|---|---|---|
| 0 | Configurar a execução: escada de modelos dos agentes despachados e restrições | orchestrator, mantenedor | Escada confirmada |
| 1 | Decompor o plano em tarefas com arquivos disjuntos | orchestrator | Lista de tarefas com papel e classe de risco |
| 2 | Alocar cada tarefa a um degrau da escada, com modelo e esforço explícitos, e indicar as regras aplicáveis | orchestrator | Pedidos de tarefa |
| 3 | Executar cada tarefa em uma área de trabalho isolada; tarefa somente de leitura pode usar a do orquestrador | agente no papel indicado | Relatório de entrega |
| 4 | Conferir a diferença contra as permissões do papel e a evidência de verificação do relatório | orchestrator | Entrega aceita ou devolvida |
| 5 | Revisar com outro agente | reviewer | Relatório de revisão |
| 6 | Integrar, executar `scripts/verify.sh` quando houver mudança de código e fazer o commit | orchestrator | Commit na branch de trabalho |
| 7 | Encerrar as tarefas: remover as áreas de trabalho e registrar a escada usada no plano | orchestrator | Plano atualizado |
| 8 | Retrospectiva com a skill `retrospective`, revisada por agente de outro fornecedor | orchestrator, reviewer | Relatório de retrospectiva |
| 9 | Quando houver propostas aprovadas pelo mantenedor, aplicá-las pelo caminho de cada destino | orchestrator, mantenedor | Commit com as lições aprovadas |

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

## Conclusão

Todas as tarefas do plano integradas, testes passando, escada registrada no plano e retrospectiva entregue ao
mantenedor. As propostas aprovadas podem ser aplicadas depois do encerramento das tarefas.

## Retornos

Uma tarefa revela lacuna na especificação: pausar as tarefas dependentes e devolver a lacuna ao mantenedor pelo
workflow [`feature`](feature.md), etapa 6.
