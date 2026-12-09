---
name: testing
description: Escrever e executar testes que verificam critérios de aceite sem atrapalhar o usuário e sem tocar ambiente real. Use ao implementar uma tarefa, ao corrigir um defeito e ao validar uma especificação.
---

# Testes

## Objetivo

Demonstrar que cada critério de aceite é cumprido, de forma repetível, sem risco para o domínio do usuário e sem
interferir no uso do computador.

## Quando usar

- Em toda tarefa de implementação.
- Ao corrigir um defeito: primeiro o teste que reproduz o defeito.
- Ao validar uma especificação.

## Entradas

- Critérios de aceite da especificação.
- [Estratégia de testes](../../../docs/quality/test-strategy.md).
- [Política de segurança](../../../docs/governance/safety.md).

## Passos

1. Escolher o nível adequado para cada critério: unidade, contrato, integração, adaptador, interface ou validação
   em ambiente real.
2. Para formatos e contratos, usar dados gravados como referência conforme a estratégia de testes; separar casos
   sintéticos derivados da especificação. Para sequências com sistemas externos, usar simuladores baseados em
   conversas gravadas ou estado de memória. Registrar a validação real pendente quando a evidência exigir ambiente
   real.
3. Para interface, executar de forma que não tome o foco, não mova o cursor e não clique de verdade, e conferir as
   capturas.
4. Para dados do usuário, usar uma pasta temporária; os arquivos reais nunca são tocados.
5. Nomear ou comentar os testes de aceite com `SPEC-xxx AC-n`.
6. Executar a suíte inteira, não só os testes novos.
7. Quando a verificação exigir ambiente real, preparar um relatório de validação (`VAL`) e passar pelo gate.

## Saídas

- Testes automatizados.
- Relatório de validação, quando houve conferência em ambiente real.

## Critérios de qualidade

- Nenhum teste automatizado toca ambiente real, dados reais ou serviço de produção.
- Dados de referência gravados nunca são gerados novamente a partir do código que verificam.
- Compilar não é suficiente: o comportamento foi observado.
- Cada critério de aceite tocado tem ao menos uma verificação.
