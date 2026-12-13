---
name: requirements
description: Registrar requisitos funcionais (FR), não funcionais (NFR) e regras de negócio (RULE) verificáveis nos documentos consolidados do produto, sem conflito com os existentes. Use depois da descoberta ou quando um comportamento esperado precisa ser formalizado.
---

# Requisitos

## Objetivo

Transformar o entendimento do problema em itens verificáveis nos catálogos consolidados (`requirements.md` e
`rules.md`) que dizem o que precisa ser verdade, sem descrever implementação.

## Quando usar

- Depois da skill `discovery`.
- Quando uma especificação depende de um requisito ou regra que ainda não existe.
- Quando uma regra de produto é decidida pelo mantenedor.

## Entradas

- Saídas da descoberta.
- `docs/product/requirements.md`, `docs/product/rules.md` e `docs/product/vision.md`.
- [Política de artefatos](../../../docs/governance/artifacts.md).

## Passos

1. Classificar cada item: funcional (`FR`), não funcional (`NFR` com métrica e limite) ou regra de negócio (`RULE`).
2. Procurar itens existentes que já cobrem, contradizem ou se sobrepõem ao novo.
3. Acrescentar cada item com o próximo identificador livre no documento correspondente (`docs/product/requirements.md`
   ou `docs/product/rules.md`), sem criar arquivos individuais nem status manual por item.
4. Ligar a motivação a um objetivo da visão (`O1`, `O2`...).
5. Em `NFR`, registrar métrica, condição de medição e limite aceitável.

## Saídas

- `docs/product/requirements.md` e `docs/product/rules.md` atualizados.
- Termos novos no glossário (`docs/product/glossary.md`), quando surgirem.

## Critérios de qualidade

- Cada item é verificável e não ambíguo.
- Nenhum item descreve implementação, tela específica ou tecnologia.
- Nenhum conflito com itens existentes; conflitos encontrados foram escalados.
- Identificadores sequenciais únicos e nunca reaproveitados.
