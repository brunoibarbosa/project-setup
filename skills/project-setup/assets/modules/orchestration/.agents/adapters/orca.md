# Adaptador: Orca

Comandos e peculiaridades do Orca como ambiente de execução do mantenedor. Este arquivo é operacional: não
define regras. O contrato do papel ([orchestrator](../roles/orchestrator.md)) e [`docs/`](../../docs/README.md)
prevalecem; quando divergirem, a diferença é um defeito aqui.

## Comandos

| Conceito | Comando |
|---|---|
| Execução | `orca orchestration run-create --objective "<objetivo>"` |
| Tarefa e dependências | `orca orchestration task-create --spec-file <pedido> --deps '["<id>"]'` (dependências opcionais) |
| Configurar base do repositório | `orca repo set-base-ref --repo <id> --ref <branch-de-trabalho>` (uma vez por clone registrado no Orca) |
| Despacho com área própria | `orca orchestration worker-start --task <id> --agent <agente> --model <modelo> --effort <esforço> --worktree new-child --base-branch <branch-pai> --name <nome>` |
| Despacho somente de leitura | `orca orchestration worker-start --task <id> --agent <agente> --model <modelo> --effort <esforço> --worktree <current ou path:area-parada>`, sem `--name` |
| Gate | `orca orchestration gate-create --task <id> --question "<decisão>"` |
| Agentes disponíveis | `orca agent installed` e `orca account list` |
| Inbox da execução | `orca orchestration inbox --run <id>` |
| Tarefas da execução | `orca orchestration task-list --run <id>` |
| Busca de sessões anteriores | `orca search "<tema>"` |

## Peculiaridades

- `new-child` e `new-top-level` definem apenas a linhagem entre áreas, não a referência Git de partida: passe
  sempre `--base-branch <branch-pai>` (em geral a branch de trabalho definida em [`docs/governance/project-profile.md`](../../docs/governance/project-profile.md#branches)) ao criar áreas novas.
- No OpenCode, o esforço não é aceito e o modelo só pode ser escolhido em uma área de trabalho que já existe: em
  tarefa somente de leitura, usa-se `--worktree current` (ou `--worktree path:<area-parada>` da entrega revisada);
  nas demais, a área é criada antes com `orca worktree create --base-branch <branch-pai>` e passada em
  `--worktree`.
- Em alguns agentes o esforço faz parte do identificador do modelo, e então `--effort` não é passado.
- Uma mensagem a um agente que ainda trabalha vira uma nova tarefa quando o turno dele termina. Para pedir a
  revisão de uma versão nova, espere o relatório da rodada em andamento e envie um único pedido com a versão
  atual, ou pare a rodada antes com `orca orchestration worker-stop --dispatch <id>`.
