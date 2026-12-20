# Workflow: fix

Trilha curta para correção ou ajuste dentro de uma especificação existente.

## Objetivo

Corrigir um defeito ou fazer um ajuste pequeno, com um teste que comprove a correção, sem abrir a trilha completa.

## Início

Defeito relatado ou ajuste pedido que não muda o comportamento especificado.

## Pré-requisitos

- A especificação que cobre o comportamento existe. Se não existe, use o workflow [`feature`](feature.md).

## Etapas

| # | Etapa | Papel | Skill | Saída |
|---|---|---|---|---|
| 1 | Reproduzir o defeito e localizar a especificação | engineer | `testing` | Passos de reprodução e `SPEC` relacionada |
| 2 | Conferir se o código diverge da especificação | engineer | — | Conclusão registrada no relatório de entrega |
| 3 | Escrever o teste que falha | engineer | `testing` | Teste que reproduz o defeito |
| 4 | Corrigir | engineer | `implementation` | Código e documentação afetada |
| 5 | Revisar | reviewer | `review` | Relatório de revisão |

## Pontos de decisão

- Etapa 2: se o código segue a especificação e o erro está nela, o engineer escala. A especificação é corrigida
  pelos papéis `product` ou `architect`, revisada e aprovada pelo mantenedor (voltando a `In Review` se estava
  `Approved` ou `Implemented`), e só então a correção continua.
<!-- kit:if ui -->
- A correção exige mudança visual: seguir [`ui-change`](ui-change.md).
<!-- kit:endif -->
- A correção exige decisão estrutural: sair desta trilha e seguir [`feature`](feature.md).

## Conclusão

Teste novo passando, suíte inteira passando, revisão aprovada.

## Retornos

- Revisão reprovada na etapa 5: volta para a etapa 4, com o relatório.
- A correção cresce além de um ajuste: interromper e reabrir como [`feature`](feature.md).
