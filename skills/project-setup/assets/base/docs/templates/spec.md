---
id: SPEC-000
title: <título em português>
status: Draft
created: AAAA-MM-DD
updated: AAAA-MM-DD
related: []
superseded_by:
---

# SPEC-000 — <título>

<!-- Esta especificação descreve o comportamento vigente. Uma mudança reescreve o trecho afetado no lugar, sem
marcadores de onda, lote, versão ou data no corpo. Decisões estruturais ficam em ADR, citado aqui e em `related`.
Regras em docs/governance/artifacts.md, seção "Evolução das especificações". -->

## Resumo

<!-- O que esta especificação cobre, em poucas frases. -->

## Escopo

<!-- O que está dentro e o que está fora desta especificação. -->

## Comportamento

<!-- kit:if safety -->
<!-- O comportamento esperado, do ponto de vista de quem usa ou de quem integra. Em integrações, inclua o contrato:
formato das mensagens, sequência e o que é confirmado ou apenas observado. -->
<!-- kit:else -->
<!-- O comportamento esperado, do ponto de vista de quem usa ou de quem integra. Em integrações, inclua contratos,
formatos de entrada/saída e sequência de operações. -->
<!-- kit:endif -->

## Cenários

<!-- Situações concretas de uso, no formato Dado / Quando / Então. -->

### Cenário 1 — <nome>

- **Dado**
- **Quando**
- **Então**

## Critérios de aceite

<!-- kit:if safety -->
<!-- Cada critério é verificável por teste ou por validação registrada. Testes de aceite citam "SPEC-000 AC-n". -->

| ID | Critério | Verificação |
|---|---|---|
| AC-1 | | teste / validação |
<!-- kit:else -->
<!-- Cada critério é verificável por teste automatizado ou conferência registrada. Testes de aceite citam "SPEC-000 AC-n". -->

| ID | Critério | Verificação |
|---|---|---|
| AC-1 | | teste |
<!-- kit:endif -->

## Casos-limite

-

## Erros

<!-- O que pode falhar, o que o usuário vê e em que estado o sistema e o ambiente ficam. -->

| Situação | Comportamento esperado |
|---|---|
| | |

<!-- kit:if ui -->
## Interface

<!-- Preencha quando houver mudança visual; caso contrário, registre apenas "Sem mudança visual." -->

- **Aprovação:** pendente (registrada pelo mantenedor com data `AAAA-MM-DD`)
- **Referência externa (opcional):** link para Figma ou protótipo, se houver (não versionar imagens no repositório)

### Estrutura e layout

<!-- Regiões da tela/componente, hierarquia visual e posicionamento das ações principais. -->

### Estados visíveis

| Estado | Comportamento visual e texto exibido |
|---|---|
| Normal | |
| Vazio | |
| Carregando | |
| Erro | |
| Desabilitado / somente leitura | |

### Textos visíveis principais

<!-- Rótulos, títulos, mensagens de ajuda, confirmações e textos de erro conforme os padrões de interface. -->

<!-- kit:endif -->
## Histórico

<!-- Uma linha por mudança de comportamento: "- AAAA-MM-DD — <seções alteradas> — <motivo curto>". Sem decisões,
aprovações nem o texto anterior: o texto anterior fica no histórico do git e as decisões estruturais, em ADR. -->
