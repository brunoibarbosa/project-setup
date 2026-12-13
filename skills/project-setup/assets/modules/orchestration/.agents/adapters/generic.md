# Adaptador: genérico

Um adaptador descreve **como** operar em uma ferramenta de execução específica. Ele não define regras: o contrato do
papel ([orchestrator](../roles/orchestrator.md)) e [`docs/`](../../docs/README.md) prevalecem. Quando divergirem, a
diferença é um defeito no adaptador.

## Que conceitos o adaptador cobre

| Conceito | O que descrever |
|---|---|
| Execução | Como criar e identificar uma execução |
| Tarefa | Como criar uma tarefa, dependências e estado |
| Despacho | Como enviar uma tarefa a um agente, com modelo e esforço |
| Área de trabalho | Como isolar uma tarefa que altera arquivos |
| Gate | Como abrir uma decisão bloqueante ligada à tarefa |
| Agentes | Como listar agentes e modelos disponíveis |
| Histórico | Como consultar inbox, tarefas e sessões anteriores |
| Busca | Como procurar decisões e execuções passadas |

## Modelo

```markdown
# Adaptador: <ferramenta>

## Comandos

| Conceito | Comando |
|---|---|
| Execução | `<comando>` |
| Tarefa e dependências | `<comando>` |
| Despacho com área própria | `<comando>` |
| Despacho somente de leitura | `<comando>` |
| Gate | `<comando>` |
| Agentes disponíveis | `<comando>` |
| Inbox da execução | `<comando>` |
| Tarefas da execução | `<comando>` |
| Busca de sessões anteriores | `<comando>` |

## Peculiaridades

- <limitações, formatos de identificador, comportamento de retomada>
```

## Regras

- O adaptador não repete uma regra de `docs/` nem do contrato de papel.
- Um comando que não existe na ferramenta é registrado como limitação, não inventado.
- Quando a ferramenta não aceita esforço ou modelo no despacho, isso fica registrado no pedido de tarefa.
- O adaptador é operacional: pode ser atualizado sem mudar o processo.
