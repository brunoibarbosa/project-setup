# Workflow: architecture-decision

## Objetivo

Registrar uma decisão estrutural antes que o código dependa dela.

## Início

Escolha difícil de reverter, que condiciona a implementação ou que contraria um ADR aceito.

## Pré-requisitos

- Requisitos e restrições envolvidos estão identificados.

## Etapas

| # | Etapa | Papel | Skill | Saída |
|---|---|---|---|---|
| 1 | Formular o problema e as forças | architect | `architecture-decision` | Pergunta e contexto |
| 2 | Levantar e avaliar alternativas | architect | `architecture-decision` | Alternativas com vantagens e desvantagens |
| 3 | Escrever o ADR e a atualização da visão da arquitetura | architect | `architecture-decision` | ADR em `Proposed` e `docs/architecture/overview.md` atualizado no mesmo trabalho |
| 4 | Revisar | reviewer | `review` | Relatório de revisão |
| 5 | Aprovar | mantenedor | — | ADR em `Accepted`; o ADR substituído em `Superseded` |

## Pontos de decisão

- Etapa 2: faltam informações para escolher? Abrir uma pesquisa (`RES`) e voltar depois.
- Etapa 5: o mantenedor rejeita? O ADR fica em `Proposed` com o motivo registrado, ou passa a `Deprecated`.

## Conclusão

ADR aceito e visão da arquitetura coerente com ele.

## Retornos

- Revisão reprovada na etapa 4: volta para a etapa 3, ou para a etapa 2 se as alternativas forem insuficientes.
- Uma decisão aceita nunca é editada. Se a implementação mostrar que ela estava errada, este workflow recomeça com
  um novo ADR.
