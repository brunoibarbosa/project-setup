# Artefatos

Este documento define quais artefatos o projeto usa, onde cada um vive, como é identificado, quais estados pode ter
e como se relacionam. O fluxo de trabalho está em [process.md](process.md).

## Catálogo

### Documentos vivos (sem cabeçalho YAML)

| Artefato | Local | Conteúdo |
|---|---|---|
| Visão do produto | `docs/product/vision.md` | Problema, visão, objetivos (`O1`, `O2`...), escopo e métricas |
| Requisitos | `docs/product/requirements.md` | Catálogo consolidado de `FR-xxx` e `NFR-xxx`, sem status manual por item |
| Regras de negócio | `docs/product/rules.md` | Catálogo consolidado de `RULE-xxx`, sem status manual por item |
| Roadmap | `docs/product/roadmap.md` | Prioridades e próximos passos |
| Glossário | `docs/product/glossary.md` | Termos de domínio (criado sob demanda) |
| Visão da arquitetura | `docs/architecture/overview.md` | Contexto, componentes, contratos e decisões aceitas |

### Artefatos numerados (com cabeçalho YAML)

| Artefato | Prefixo | Local | Finalidade |
|---|---|---|---|
| Architecture Decision Record | `ADR` | `docs/architecture/adr/` | Decisões estruturais duráveis (`ADR-001`) |
| Especificação | `SPEC` | `docs/specs/` | Comportamento esperado, cenários e critérios de aceite (`SPEC-001`) |
| Pesquisa | `RES` | `docs/knowledge/research/` | Investigações técnicas e evidências (`RES-001`) |
<!-- kit:if plans_archive -->
| Plano de execução | `PLAN` | `docs/plans/active/` -> `completed/` | Plano temporário de execução (`PLAN-001`), arquivado ao concluir |
<!-- kit:endif -->
<!-- kit:if plans_ephemeral -->
| Plano de execução | `PLAN` | `docs/plans/` | Plano temporário de execução (`PLAN-001`), removido ao integrar |
<!-- kit:endif -->
| Relatório de verificação | `VAL` | `docs/quality/validations/` | Conferência registrada de critérios de aceite não automatizáveis, manual ou em ambiente real (`VAL-001`) |

Uma pasta de artefatos só é criada quando recebe o seu primeiro arquivo.

## Identificação

- Prefixos numerados por arquivo: `ADR-001`, `SPEC-001` e `RES-001` (três dígitos; projetos existentes com quatro dígitos como `ADR-0001` continuam aceitos). Referências (`related`, `superseded_by`, `Especificações`) devem usar o identificador literal do arquivo (por exemplo, `ADR-001` e `ADR-0001` são tratados como IDs distintos).
<!-- kit:if plans_repo -->
- Planos de execução usam `PLAN-001`.
<!-- kit:endif -->
- Relatórios de verificação usam `VAL-001`.
- Requisitos e regras usam `FR-001`, `NFR-001` e `RULE-001` dentro de `docs/product/requirements.md` e `docs/product/rules.md`.
- O nome do arquivo numerado é `<ID>-<titulo-curto-em-ingles>.md` (ex.: `SPEC-001-user-login.md`), em minúsculas e separado por hífens.
- O número nunca é reaproveitado, mesmo quando o artefato é descontinuado.
- O título dentro do documento é escrito em português.

## Cabeçalho

Todo artefato numerado começa na linha 1 com um cabeçalho YAML delimitado por `---`:

```yaml
---
id: SPEC-001
title: Título em português
status: Draft
created: 2026-11-15
updated: 2026-11-15
related: [FR-001, ADR-001]
---
```

| Campo | Regra |
|---|---|
| `id` | Obrigatório; igual ao prefixo do nome do arquivo e único no repositório |
| `title` | Obrigatório; título em português, sem placeholder |
| `status` | Obrigatório nos tipos com estado (ausente apenas em `VAL`); um dos valores válidos abaixo |
| `type` | Apenas em `VAL`: `manual` ou `real-environment` |
| `created` | Obrigatório; data de criação no formato `AAAA-MM-DD` |
| `updated` | Obrigatório; data da última mudança no formato `AAAA-MM-DD` |
| `related` | Identificadores citados em `related:` devem existir no repositório (pode ser `[]`) |
| `superseded_by` | Obrigatório quando `status` for `Superseded`; deve apontar para um identificador existente |

O script `sh scripts/check-docs.sh` valida automaticamente esses campos, formatos, estados e referências.

## Estados válidos

Os valores são escritos em inglês porque são validados por ferramentas.

### Decisões (`ADR`)

- `Proposed`: em discussão
- `Accepted`: decisão em vigor (após aceito, o conteúdo não muda; nova decisão gera novo ADR)
- `Superseded`: substituída por outro ADR (`superseded_by` obrigatório)
- `Deprecated`: deixou de se aplicar sem substituta

### Especificações (`SPEC`)

- `Draft`: em escrita
- `In Review`: completa, aguardando revisão e aprovação
- `Approved`: aprovada para implementação
- `Implemented`: todos os critérios de aceite verificados (estado de aprovação, ver abaixo)
- `Deprecated`: comportamento removido do produto
- `Superseded`: substituída por outra especificação (`superseded_by` obrigatório)

Uma especificação `Approved` ou `Implemented` cujo comportamento precisa mudar volta para `In Review` e é aprovada
de novo ([Aprovação](process.md#aprovação)).

`Approved` e `Implemented` são estados de aprovação: quem os aplica é o mantenedor. Para `Implemented`, o autor da
entrega (ou o orquestrador, quando o trabalho foi dividido) propõe a mudança com uma tabela que liga cada critério de
aceite à sua evidência (nome do teste ou `VAL-xxx`) e lista os critérios que faltam, se houver.

<!-- kit:if plans_repo -->
### Planos de execução (`PLAN`)

<!-- kit:if plans_archive -->
- Em `docs/plans/active/`: `Draft` (em elaboração) ou `Active` (em execução).
- Em `docs/plans/completed/`: `Done` (entrega concluída) ou `Cancelled` (abandonado com motivo registrado).
<!-- kit:else -->
- Em `docs/plans/`: `Draft` (em elaboração) ou `Active` (em execução). Ao integrar a entrega, o arquivo é removido do repositório (ou, se cancelado antes de iniciar, descartado).
<!-- kit:endif -->

Planos não substituem especificações nem ADRs e não devem ser mantidos como documentação permanente de produto.
<!-- kit:endif -->

### Pesquisas (`RES`)

- `In Progress`: investigação em andamento
- `Done`: concluída, com resultados registrados

### Relatórios de verificação (`VAL`)

Relatórios de verificação (`VAL`) não possuem campo `status`: registram uma conferência feita em uma data. O campo
`type` diz se ela foi `manual` ou em ambiente real (`real-environment`).
<!-- kit:if safety -->
Uma conferência `real-environment` só acontece depois da liberação do gate de operação irreversível.
<!-- kit:endif -->

## Evolução das especificações

- A especificação descreve o comportamento vigente. Uma mudança reescreve o trecho afetado no lugar; o texto anterior
  fica no histórico do git.
- O corpo não tem marcadores de onda, lote, versão, data ou tarefa ("desde a onda 3", "Decisões da versão 0.2").
- O Histórico tem uma linha por mudança: data, seções alteradas e motivo curto. Não registra aprovações nem decisões.
- Decisão estrutural (contrato entre partes, dado persistido, tecnologia, escopo do produto, política transversal) é
  registrada em `ADR`; a especificação cita o ADR e não guarda tabela de decisões com alternativas.
- Perguntas em aberto só existem enquanto a especificação está `Draft`; antes de `In Review`, a resposta vai para o
  corpo ou para um ADR.
- Uma especificação por capacidade. Acima do limite de tamanho (padrão de 800 linhas, ajustável em
  `scripts/check-docs.conf` com `SPEC_MAX_LINES`), ela é dividida por área em especificações ligadas por `related`.
  `sh scripts/check-docs.sh` avisa sobre especificação acima do limite, seção de perguntas em aberto em especificação
  aprovada e artefato fora da pasta do catálogo.

## Rastreabilidade

```
Visão -> FR / NFR / RULE -> ADR -> SPEC -> Commit / Teste / VAL
```

| Relação | Onde é registrada |
|---|---|
| Requisito -> objetivo da visão | Coluna Objetivo em `docs/product/requirements.md` |
| Especificação -> requisitos, regras e ADRs | Campo `related` da `SPEC` |
| ADR -> especificações e requisitos afetados | Campo `related` do `ADR` |
<!-- kit:if plans_repo -->
| Plano -> especificações entregues | Campo `related` do `PLAN` |
| Commit -> tarefa ou artefato | Rodapé `Refs: SPEC-xxx` ou `Refs: PLAN-xxx` |
<!-- kit:else -->
| Commit -> artefato | Rodapé `Refs: SPEC-xxx` |
<!-- kit:endif -->
| Teste -> critério de aceite | Comentário ou nome no teste de aceite: `SPEC-xxx AC-n` |
| Verificação -> especificação | Campo `related` do `VAL` e coluna Verificação do critério de aceite |

Código de produção não carrega identificadores de artefatos; a relação fica nos testes e nos commits.
