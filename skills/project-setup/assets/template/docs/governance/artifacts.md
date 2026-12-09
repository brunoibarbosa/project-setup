# Artefatos

Este documento define quais artefatos o projeto usa, onde cada um vive, como é identificado, quais estados pode ter
e como os artefatos se relacionam. O momento em que cada artefato é produzido está em [process.md](process.md).

## Catálogo

| Artefato | Prefixo | Local | Granularidade |
|---|---|---|---|
| Visão do produto | — | `docs/product/vision.md` | Um documento vivo |
| Glossário | — | `docs/product/glossary.md` | Um documento vivo |
| Requisito funcional | `FR` | `docs/product/requirements/` | Um arquivo por requisito |
| Requisito não funcional | `NFR` | `docs/product/requirements/` | Um arquivo por requisito |
| Regra de negócio | `RULE` | `docs/product/rules/` | Um arquivo por regra |
| Visão geral da arquitetura | — | `docs/architecture/overview.md` | Um documento vivo |
| Architecture Decision Record | `ADR` | `docs/architecture/adr/` | Um arquivo por decisão |
| Especificação | `SPEC` | `docs/specs/` | Um arquivo por funcionalidade ou integração |
| Roadmap | — | `docs/plans/roadmap.md` | Um documento vivo |
| Plano de implementação | `PLAN` | `docs/plans/` | Um arquivo por especificação ou grupo pequeno de especificações |
| Tarefa | `PLAN-xxx/Tn` | Dentro do plano | Um item do plano |
| Pesquisa | `RES` | `docs/knowledge/research/` | Um arquivo por investigação |
| Relatório de validação | `VAL` | `docs/quality/validations/` | Um arquivo por conferência |
| Design | — | Não versionado; decisão visual e textos ficam na seção Interface da especificação | Um por mudança visual |

Documentos de governança, qualidade e operação não têm identificador: são políticas vivas, versionadas pelo git.

Uma pasta só é criada quando recebe o seu primeiro artefato.

## Identificação

- O identificador é o prefixo seguido de um número sequencial: `FR-001`, `RULE-012`, `SPEC-003`, `PLAN-003`,
  `RES-002`, `VAL-001`. ADRs usam quatro dígitos: `ADR-0001`.
- O nome do arquivo é o identificador seguido de um título curto em inglês, em minúsculas e separado por hífens:
  `SPEC-003-verified-write.md`.
- O número nunca é reaproveitado, mesmo quando o artefato é descontinuado.
- O título dentro do documento é escrito em português.

## Cabeçalho

Todo artefato com identificador começa com um cabeçalho YAML:

```yaml
---
id: SPEC-003
title: Gravação conferida
status: Draft
created: 2026-11-15
updated: 2026-11-15
related: [FR-004, RULE-002, ADR-0003]
---
```

| Campo | Regra |
|---|---|
| `id` | Igual ao prefixo do nome do arquivo |
| `title` | Título em português |
| `status` | Um dos estados válidos para o tipo do artefato; ausente apenas em `VAL`, que não tem estado |
| `created` | Data de criação, no formato `AAAA-MM-DD` |
| `updated` | Data da última mudança de conteúdo ou de estado |
| `related` | Identificadores com relação real e verificável; pode ser vazio |

Campos adicionais podem existir quando o template do artefato os define (por exemplo, `superseded_by` em ADRs).

## Estados

Os estados são escritos em inglês porque são valores de campo, lidos por pessoas e por ferramentas.

### Requisitos e regras (`FR`, `NFR`, `RULE`)

```
Proposed -> Approved -> Implemented
     \           \            \
      +-----------+------------+--> Deprecated
```

| Estado | Significado |
|---|---|
| `Proposed` | Escrito, aguardando aprovação |
| `Approved` | Aceito pelo mantenedor; pode ser especificado e implementado |
| `Implemented` | Atendido pelo produto e verificado |
| `Deprecated` | Não vale mais; o motivo é registrado no próprio arquivo |

### Decisões (`ADR`)

| Estado | Significado |
|---|---|
| `Proposed` | Em discussão |
| `Accepted` | Decisão em vigor |
| `Superseded` | Substituída por outro ADR, indicado em `superseded_by` |
| `Deprecated` | Deixou de se aplicar sem substituta |

Depois de aceito, o conteúdo de um ADR não muda; apenas o estado. Uma nova decisão gera um novo ADR.

### Especificações (`SPEC`)

```
Draft -> In Review -> Approved -> Implemented
             ^                          |
             +---- mudança de comportamento

De qualquer estado: -> Deprecated  |  -> Superseded (com superseded_by)
```

| Estado | Significado |
|---|---|
| `Draft` | Em escrita |
| `In Review` | Completa, aguardando revisão e aprovação |
| `Approved` | Pode ser planejada e implementada |
| `Implemented` | Todos os critérios de aceite verificados |
| `Deprecated` | O comportamento deixou de existir no produto |
| `Superseded` | Substituída por outra especificação, indicada em `superseded_by` |

Uma especificação `Implemented` que precisa mudar de comportamento volta para `In Review`.

### Planos (`PLAN`)

| Estado | Significado |
|---|---|
| `Draft` | Em escrita |
| `Approved` | Pode ser executado |
| `In Progress` | Execução iniciada |
| `Done` | Todas as tarefas concluídas |
| `Cancelled` | Abandonado; o motivo é registrado no próprio arquivo |

### Pesquisas (`RES`)

| Estado | Significado |
|---|---|
| `In Progress` | Investigação em andamento |
| `Done` | Concluída; as conclusões estão registradas |

Relatórios de validação (`VAL`) não têm estado: registram uma conferência feita em uma data.

## Versionamento e mudanças

- O git é o versionamento de todos os artefatos. Não há número de versão dentro dos documentos.
- O campo `updated` muda a cada alteração de conteúdo ou de estado.
- Especificações mantêm uma seção **Histórico** apenas para mudanças de comportamento, com data e motivo.
- Quando o produto muda, todos os artefatos afetados são atualizados no mesmo trabalho; um artefato desatualizado é
  tratado como defeito.
- Artefatos descontinuados ou substituídos permanecem no repositório. Eles registram por que algo deixou de valer.

## Revisão e aprovação

- Todo artefato é revisado por um contribuidor diferente do autor antes de mudar para um estado de aprovação.
- A aprovação é feita pelo mantenedor, alterando o estado em um commit (ver [process.md](process.md#aprovação)).
- Revisões que encontram problemas registram o que precisa mudar; o artefato permanece no estado anterior até a
  correção.

## Rastreabilidade

A cadeia de rastreabilidade do projeto é:

```
Visão -> FR / NFR / RULE -> ADR -> SPEC -> PLAN / Tarefa -> Commit -> Teste -> VAL
```

| Relação | Onde é registrada |
|---|---|
| Requisito -> objetivo da visão | Corpo do requisito |
| Especificação -> requisitos, regras e ADRs | Campo `related` da especificação |
| ADR -> requisitos e especificações afetados | Campo `related` do ADR |
| Plano -> especificações | Campo `related` do plano |
| Commit -> tarefa | Rodapé `Refs: PLAN-xxx/Tn` da mensagem de commit |
| Teste -> critério de aceite | Comentário no teste de aceite, no formato `SPEC-xxx AC-n` |
| Validação -> especificação | Campo `related` do relatório de validação |

Regras:

- Registrar apenas relações reais e verificáveis. Nem todo artefato precisa de todos os elos da cadeia.
- O identificador citado deve existir.
- Uma especificação `Implemented` precisa de pelo menos um teste ou relatório de validação para cada critério de
  aceite.
- Código de produção não carrega identificadores de artefatos; a relação fica nos testes e nos commits.
