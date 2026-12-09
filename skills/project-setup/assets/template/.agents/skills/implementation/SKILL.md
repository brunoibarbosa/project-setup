---
name: implementation
description: Implementar uma tarefa cumprindo a especificação, os padrões de código e a Definition of Done, com a documentação atualizada no mesmo trabalho. Use ao executar uma tarefa de um plano ou uma correção da trilha curta.
---

# Implementação

## Objetivo

Entregar código que cumpre exatamente a especificação, com testes e documentação atualizada, sem efeitos fora do
escopo da tarefa.

## Quando usar

- Tarefa de um plano aprovado.
- Correção ou ajuste da trilha curta.
- Mudança da trilha mínima (refatoração, texto, dependência).

## Entradas

- Pedido da tarefa e especificação relacionada.
- [Padrões de código](../../../docs/governance/coding-standards.md).
- [Perfil do projeto](../../../docs/governance/project-profile.md) para stack e comandos.
- ADRs que afetam a área do código.

## Passos

1. Confirmar a Definition of Ready conforme a trilha escolhida, os gates aplicáveis e a ausência de dúvidas que
   impeçam o trabalho.
2. Ler o código da área antes de alterá-lo e seguir as convenções existentes.
3. Escrever primeiro o teste que demonstra o critério de aceite, quando a área do código permitir.
4. Implementar o mínimo necessário para cumprir a tarefa.
5. Em área de trabalho nova, se o repositório principal tiver uma configuração local não versionada necessária para
   compilar (caminho de toolchain, variável de ambiente, credencial de leitura), copiá-la antes de compilar sem
   incluí-la no commit. Executar build, testes e verificações de padrão de código com `scripts/verify.sh` (ou
   `scripts/verify.sh -- <argumentos>` quando a tarefa alterar apenas um módulo isolado) e guardar o resultado para o
   relatório de entrega.
6. Atualizar a documentação afetada no mesmo trabalho.
7. Rever a própria diferença: nada fora do escopo, nada de código morto, nada de segredo ou dado pessoal.
8. Entregar com o relatório de entrega, listando desvios e escalados.

## Saídas

- Código, testes e documentação atualizada.
- Relatório de entrega.

## Critérios de qualidade

- Atende à Definition of Done.
- Não altera comportamento fora da especificação.
- Nenhuma operação irreversível fora do gate.
- Mensagem de commit segue o padrão do projeto e cita a tarefa quando houver.
