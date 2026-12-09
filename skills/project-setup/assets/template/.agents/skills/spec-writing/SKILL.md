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
- Integração com sistema externo, depois que a investigação confirmou o mecanismo.

## Entradas

- Requisitos e regras aprovados.
- ADRs relacionados.
- Pesquisas, no caso de integrações.
- Design aprovado, no caso de mudança visual.

## Passos

1. Definir escopo e fora do escopo.
2. Descrever o comportamento do ponto de vista de quem usa ou de quem integra.
3. Escrever cenários concretos no formato Dado / Quando / Então.
4. Derivar critérios de aceite numerados (`AC-n`), cada um verificável por teste ou por validação registrada.
5. Listar casos-limite e erros, com o estado em que o sistema e o ambiente ficam em cada erro.
6. Em integrações, descrever o contrato e marcar o que é confirmado e o que é apenas observado.
7. Referenciar o design aprovado quando houver mudança visual.
8. Preencher `related` e deixar o estado `Draft` ou `In Review`.
9. Ao mudar uma especificação `Implemented`, voltar o estado para `In Review` e registrar a mudança no Histórico.

## Saídas

- `SPEC` em `docs/specs/`.

## Critérios de qualidade

- Nenhum critério de aceite depende de interpretação.
- Erros e casos-limite estão cobertos, não só o caminho feliz.
- A especificação não contém ordem de trabalho nem tarefas.
- Nenhuma operação irreversível usa formato que não esteja confirmado.
