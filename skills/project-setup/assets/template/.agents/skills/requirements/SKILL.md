---
name: requirements
description: Escrever requisitos funcionais (FR), não funcionais (NFR) e regras de negócio (RULE) verificáveis e sem conflito com os existentes. Use depois da descoberta ou quando um comportamento esperado precisa ser formalizado.
---

# Requisitos

## Objetivo

Transformar o entendimento do problema em itens verificáveis que dizem o que precisa ser verdade, sem dizer como.

## Quando usar

- Depois da skill `discovery`.
- Quando uma especificação depende de um requisito ou regra que ainda não existe.
- Quando uma regra de produto é decidida pelo mantenedor.

## Entradas

- Saídas da descoberta.
- Requisitos e regras existentes em `docs/product/`.
- [Política de artefatos](../../../docs/governance/artifacts.md) e templates em
  [`docs/templates/`](../../../docs/templates/README.md).

## Passos

1. Classificar cada item: funcional (o que o produto faz), não funcional (qualidade medida) ou regra de negócio (o
   que sempre ou nunca acontece).
2. Procurar itens existentes que já cobrem, contradizem ou se sobrepõem ao novo.
3. Escrever cada item em um arquivo próprio, com o template do tipo e o próximo identificador livre.
4. Ligar a motivação a um objetivo da visão.
5. Escrever critérios de verificação; em `NFR`, uma medida com limite.
6. Registrar no campo `related` apenas relações reais.
7. Deixar o estado como `Proposed` para aprovação do mantenedor.

## Saídas

- Arquivos `FR`, `NFR` e `RULE` em `docs/product/`.
- Termos novos no glossário, quando surgirem.

## Critérios de qualidade

- Cada item é verificável e não ambíguo.
- Nenhum item descreve implementação, tela específica ou tecnologia.
- Nenhum conflito com itens existentes; conflitos encontrados foram escalados.
- Um item por arquivo, com identificador único e nunca reaproveitado.
