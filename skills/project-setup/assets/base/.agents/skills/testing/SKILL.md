---
name: testing
description: Escrever e executar testes que verificam critérios de aceite com isolamento e sem tocar dados reais ou produção. Use ao implementar uma tarefa, ao corrigir um defeito e ao validar uma especificação.
---

# Testes

## Objetivo

Demonstrar que cada critério de aceite é cumprido, de forma repetível e isolada, sem risco para dados do usuário ou
ambientes de produção.

## Quando usar

- Em toda tarefa de implementação.
- Ao corrigir um defeito: primeiro o teste que reproduz o defeito.
- Ao validar uma especificação.

## Entradas

- Critérios de aceite da especificação.
- [Estratégia de testes](../../../docs/quality/test-strategy.md).
<!-- kit:if safety -->
- [Política de segurança](../../../docs/governance/safety.md).
<!-- kit:endif -->

## Passos

<!-- kit:if ui and safety -->
1. Escolher o nível adequado para cada critério: unidade, contrato, integração, adaptador, interface, verificação registrada (`VAL`) ou validação em ambiente real.
<!-- kit:endif -->
<!-- kit:if ui and !safety -->
1. Escolher o nível adequado para cada critério: unidade, contrato, integração, adaptador, interface ou verificação registrada (`VAL`).
<!-- kit:endif -->
<!-- kit:if !ui and safety -->
1. Escolher o nível adequado para cada critério: unidade, contrato, integração, adaptador, verificação registrada (`VAL`) ou validação em ambiente real.
<!-- kit:endif -->
<!-- kit:if !ui and !safety -->
1. Escolher o nível adequado para cada critério: unidade, contrato, integração, adaptador ou verificação registrada (`VAL`).
<!-- kit:endif -->
2. Para formatos e contratos, usar fixtures gravadas como referência conforme a estratégia de testes; separar casos
   sintéticos derivados da especificação. Para sistemas externos, usar dublês, gravações ou estado em memória.
<!-- kit:if ui -->
3. Para interface, testar estados relevantes e textos esperados; em desktop, evitar testes que sequestram foco ou periféricos do usuário.
<!-- kit:endif -->
4. Para arquivos ou dados do usuário, usar diretórios temporários isolados e limpar ao final; os dados reais nunca são tocados.
5. Nomear ou comentar os testes de aceite com `SPEC-xxx AC-n`.
6. Executar a suíte inteira (`sh scripts/verify.sh`), não só os testes novos.
<!-- kit:if safety -->
7. Quando um critério não for automatizável, conferi-lo e registrar um relatório de verificação (`VAL`) em
   `docs/quality/validations/`, com `type: manual`; se a conferência exigir ambiente real, `type: real-environment` e
   passagem pelo gate antes.
<!-- kit:else -->
7. Quando um critério não for automatizável, conferi-lo e registrar um relatório de verificação (`VAL`) em
   `docs/quality/validations/`, com `type: manual` (ou `real-environment`, se feito em ambiente real).
<!-- kit:endif -->
8. Ao concluir a especificação, montar a tabela critério -> evidência (nome do teste ou `VAL-xxx`) para a proposta de
   `Implemented`.

## Saídas

- Testes automatizados.
- Relatório de verificação (`VAL`), quando algum critério foi conferido sem teste automatizado.
- Tabela critério -> evidência, ao concluir a especificação.

## Critérios de qualidade

- Nenhum teste automatizado toca ambiente real, dados reais ou serviço de produção.
- Dados de referência gravados nunca são regenerados automaticamente a partir do código que verificam.
- Compilar não é suficiente: o comportamento foi observado nos testes.
- Cada critério de aceite tocado tem ao menos uma verificação.
