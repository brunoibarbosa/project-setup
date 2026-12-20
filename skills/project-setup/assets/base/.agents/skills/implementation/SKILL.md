---
name: implementation
description: Implementar uma entrega cumprindo a especificação, os padrões de código e a Definition of Done, com a documentação atualizada no mesmo trabalho. Use ao executar uma especificação, um plano ou uma correção da trilha curta.
---

# Implementação

## Objetivo

Entregar código que cumpre exatamente a especificação, com testes e documentação atualizada, sem efeitos fora do
escopo da tarefa.

## Quando usar

<!-- kit:if plans_repo -->
- Tarefa de um plano de execução (`PLAN`).
<!-- kit:else -->
- Implementação de uma especificação aprovada (`SPEC`).
<!-- kit:endif -->
- Correção ou ajuste da trilha curta.
- Mudança da trilha mínima (refatoração, texto, dependência).

## Entradas

<!-- kit:if orchestration -->
- Pedido da tarefa e especificação relacionada.
<!-- kit:else -->
- Especificação relacionada (ou justificativa da trilha curta/mínima).
<!-- kit:endif -->
- [Padrões de código](../../../docs/governance/coding-standards.md).
- [Perfil do projeto](../../../docs/governance/project-profile.md) para stack e comandos.
- ADRs que afetam a área do código.

## Passos

1. Confirmar a Definition of Ready conforme a trilha escolhida, os gates aplicáveis e a ausência de dúvidas que
   impeçam o trabalho.
2. Ler o código da área antes de alterá-lo e seguir as convenções existentes.
3. Escrever primeiro o teste que demonstra o critério de aceite, quando a área do código permitir.
4. Implementar o mínimo necessário para cumprir o escopo.
5. Em área de trabalho nova, se o repositório principal tiver uma configuração local não versionada necessária para
   compilar (caminho de toolchain, variável de ambiente, credencial de leitura), copiá-la antes de compilar sem
   incluí-la no commit. Executar build, testes e verificações com `sh scripts/verify.sh` (ou
   `sh scripts/verify.sh -- <argumentos>` em tarefa isolada) e `sh scripts/check-docs.sh`.
6. Atualizar a documentação afetada no mesmo trabalho, conferindo a tabela de documentos vivos da Definition of Done
   (`docs/governance/process.md`, seção Documentos vivos).
7. Rever a própria diferença: nada fora do escopo, nada de código morto, nada de segredo ou dado pessoal.
<!-- kit:if orchestration -->
8. Entregar com o relatório de entrega, listando desvios e escalados.
<!-- kit:else -->
8. Submeter a entrega para revisão independente de outro contribuidor ou agente.
<!-- kit:endif -->

## Saídas

- Código, testes e documentação atualizada.
<!-- kit:if orchestration -->
- Relatório de entrega.
<!-- kit:endif -->

## Critérios de qualidade

- Atende à Definition of Done.
- Não altera comportamento fora da especificação.
<!-- kit:if safety -->
- Nenhuma operação irreversível fora do gate.
<!-- kit:endif -->
<!-- kit:if plans_repo -->
- Mensagem de commit segue o padrão do projeto e cita a especificação ou tarefa (`Refs: PLAN-xxx/Tn`).
<!-- kit:else -->
- Mensagem de commit segue o padrão do projeto e cita a especificação relacionada (`Refs: SPEC-xxx`).
<!-- kit:endif -->
