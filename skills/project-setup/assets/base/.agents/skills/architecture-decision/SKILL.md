---
name: architecture-decision
description: Analisar alternativas e registrar uma decisão estrutural como ADR. Use quando uma escolha for difícil de reverter, condicionar a implementação ou contrariar uma decisão já aceita.
---

# Decisão arquitetural

## Objetivo

Registrar uma decisão estrutural com contexto, alternativas, justificativa e consequências, antes que o código
dependa dela.

## Quando usar

- Qualquer decisão difícil de reverter, inclusive as que surgem durante a escrita de uma especificação.
- Quando um trabalho precisa contrariar um ADR aceito.

Conta como decisão estrutural:

- contrato entre partes: API, eventos, formato de mensagem entre serviços ou com sistema externo;
- dado persistido: modelo, esquema, identificadores, retenção;
- tecnologia, dependência central ou estrutura de módulos;
- escopo do produto: o que entra ou sai de uma versão ou do MVP;
- política transversal: fuso horário, idioma, autenticação, tratamento comum de erros, limites globais.

Fica na especificação, sem ADR, o detalhe de comportamento de uma capacidade: textos, validações e limites locais,
ordem de telas, mensagens. Uma especificação nunca guarda tabela de decisões com alternativas; ela cita o ADR.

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
9. Quando a decisão for aceita, atualizar a visão geral da arquitetura e, se ela mudar o escopo do produto,
   `docs/product/vision.md` e `docs/product/roadmap.md`. As especificações afetadas citam o ADR.

## Saídas

- ADR em `docs/architecture/adr/`.
- Visão geral da arquitetura (e visão do produto e roadmap, quando o escopo muda) atualizada, após a aceitação.

## Critérios de qualidade

- As alternativas são reais, não espantalhos.
- As consequências negativas estão escritas.
- A decisão é afirmada de forma direta e verificável no código.
- Um ADR aceito nunca é editado para mudar a decisão.
