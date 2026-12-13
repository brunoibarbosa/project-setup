# Workflow: ui-change

## Objetivo

Garantir que toda mudança visual seja desenhada e aprovada antes do código, e que a implementação corresponda ao
design aprovado.

## Início

Qualquer mudança de tela, layout, componente, controle, ícone, cor ou texto visível da interface.

## Pré-requisitos

- Requisito ou especificação que motiva a mudança. Se não existir, começar por [`feature`](feature.md) ou
  [`fix`](fix.md).

## Etapas

| # | Etapa | Papel | Skill | Saída |
|---|---|---|---|---|
| 1 | Descrever a necessidade | product | `requirements` | Requisito ou trecho da especificação |
| 2 | Desenhar | designer | `ui-design` | Design com estados e textos |
| 3 | Revisar o design contra o requisito | product | `review` | Ressalvas ou aceite |
| 4 | Aprovar o design | mantenedor | — | Aprovação registrada pelo mantenedor na seção Interface da especificação |
| 5 | Implementar | engineer | `implementation`, `testing` | Código e capturas ou testes visuais |
| 6 | Conferir visualmente | designer | `review`, `ui-design` | Relatório de conferência visual |
| 7 | Revisar o código | reviewer | `review` | Relatório de revisão |

No workflow [`feature`](feature.md), as etapas 1 a 4 acontecem junto com a especificação, e as etapas 5 a 7 durante
a implementação.

## Pontos de decisão

- Etapa 4: sem aprovação, nada vai para o código. Um pedido de mudança visual que chega direto à implementação
  volta para a etapa 2.
- Etapa 6: divergência do design volta para a etapa 5; mudança desejada no design volta para a etapa 2.

## Conclusão

Conferência visual sem divergências e revisão de código aprovada.

## Retornos

- Design recusado na etapa 3 ou 4: volta para a etapa 2.
- Revisão de código reprovada na etapa 7: volta para a etapa 5.
- Limitação técnica que impede o design aprovado: o designer ajusta o design com o papel `architect` e o mantenedor
  aprova de novo.
