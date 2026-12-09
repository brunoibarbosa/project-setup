---
name: architecture-decision
description: Analisar alternativas e registrar uma decisão estrutural como ADR. Use quando uma escolha for difícil de reverter, condicionar a implementação ou contrariar uma decisão já aceita.
---

# Decisão arquitetural

## Objetivo

Registrar uma decisão estrutural com contexto, alternativas, justificativa e consequências, antes que o código
dependa dela.

## Quando usar

- Escolha de tecnologia, estrutura de módulos, contratos entre partes, formato de dados persistidos.
- Qualquer decisão difícil de reverter.
- Quando um trabalho precisa contrariar um ADR aceito.

Não use para decisões locais que cabem em uma especificação ou em um plano.

## Entradas

- Requisitos e restrições envolvidos.
- Visão geral da arquitetura e ADRs existentes em `docs/architecture/`.

## Passos

1. Escrever o problema como uma pergunta.
2. Listar as forças: requisitos, restrições, riscos e o que já foi decidido.
3. Levantar pelo menos duas alternativas reais, incluindo manter o estado atual quando fizer sentido.
4. Avaliar cada alternativa contra as forças, com vantagens e desvantagens concretas.
5. Escolher e justificar.
6. Descrever as consequências, inclusive as negativas e o que precisará ser feito.
7. Criar o ADR com o template e o próximo identificador livre, com estado `Proposed`.
8. Se substitui outro ADR, indicar a relação; o ADR antigo só muda de estado após a aprovação do novo.
9. Atualizar a visão geral da arquitetura quando a decisão for aceita.

## Saídas

- ADR em `docs/architecture/adr/`.
- Visão geral da arquitetura atualizada, após a aceitação.

## Critérios de qualidade

- As alternativas são reais, não espantalhos.
- As consequências negativas estão escritas.
- A decisão é afirmada de forma direta e verificável no código.
- Um ADR aceito nunca é editado para mudar a decisão.
