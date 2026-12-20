---
name: review
description: Revisar um trabalho feito por outro autor quanto à conformidade com a especificação, aos padrões do projeto e à documentação. Use antes de integrar qualquer entrega.
---

# Revisão

## Objetivo

Encontrar, antes da integração, o que impede o trabalho de cumprir a especificação, os padrões ou a segurança, com
problemas localizados e acionáveis.

## Quando usar

- Antes de integrar qualquer entrega de código ou de documentação.
<!-- kit:if ui -->
- Na conferência visual de uma mudança de interface.
<!-- kit:endif -->
<!-- kit:if safety -->
- Na revisão de segurança de mudanças que executam operação irreversível, alteram sua sequência ou adicionam comando a ambiente real.
<!-- kit:endif -->

## Entradas

<!-- kit:if orchestration -->
- A diferença do trabalho e o relatório de entrega.
<!-- kit:else -->
- A diferença do trabalho (diff/PR) e o resumo das verificações executadas.
<!-- kit:endif -->
<!-- kit:if plans_repo -->
- Especificação, plano, ADRs e padrões aplicáveis.
<!-- kit:else -->
- Especificação, ADRs e padrões aplicáveis.
<!-- kit:endif -->
- O catálogo de locais dos artefatos (`docs/governance/artifacts.md`, seção Catálogo): ADRs em
  `docs/architecture/adr/`, especificações em `docs/specs/`.

## Passos

1. Confirmar que o revisor não é o autor do trabalho e identificar a versão examinada (commit ou diff reproduzível).
<!-- kit:if orchestration -->
2. Verificar se a diferença ficou dentro dos arquivos permitidos e das permissões do papel do autor.
<!-- kit:endif -->
3. Para cada critério de aceite tocado, conferir se há implementação e verificação.
4. Procurar comportamento que não está na especificação.
<!-- kit:if ui -->
5. Conferir os padrões de código e de interface aplicáveis.
<!-- kit:else -->
5. Conferir os padrões de código aplicáveis.
<!-- kit:endif -->
6. Conferir se a documentação afetada foi atualizada, pela tabela de documentos vivos da Definition of Done
   (`docs/governance/process.md`, seção Documentos vivos): componente ou contrato novo sem `overview.md`, mudança de
   escopo sem `vision.md`/`roadmap.md` e camada de teste nova sem `test-strategy.md` são apontamentos. Rodar `sh scripts/check-docs.sh` e `sh scripts/sync-agent-adapters.sh --check`). Examinar responsabilidades duplicadas, ordem de eventos, concorrência, falhas parciais e recuperação de estado quando pertinente.
7. Quando a diferença altera uma especificação: o corpo descreve o comportamento vigente, sem marcadores de onda,
   lote, versão ou data; o Histórico tem uma linha por mudança; não há tabela de decisões com alternativas e cada
   decisão estrutural tem ADR; fora de `Draft`, não há seção de perguntas em aberto; uma especificação `Approved` ou
   `Implemented` alterada voltou para `In Review`.
<!-- kit:if safety -->
8. Quando a mudança executa operação irreversível: verificar a sequência de segurança, os formatos usados (apenas confirmados) e os caminhos de erro.
<!-- kit:endif -->
9. Registrar cada problema com local, gravidade (`bloqueia`, `deve corrigir`, `sugestão`) e o critério violado.

## Saídas

<!-- kit:if orchestration -->
<!-- kit:if safety -->
Relatório de revisão no modelo `.agents/templates/review-report.md`: resultado (`aprovado`, `aprovado com ressalvas`,
`reprovado`), problemas, conformidade com os critérios de aceite e resultado da revisão de segurança.
<!-- kit:else -->
Relatório de revisão no modelo `.agents/templates/review-report.md`: resultado (`aprovado`, `aprovado com ressalvas`,
`reprovado`), problemas e conformidade com os critérios de aceite.
<!-- kit:endif -->
<!-- kit:else -->
Parecer de revisão contendo resultado (`aprovado`, `aprovado com ressalvas`, `reprovado`), problemas localizados e
conformidade com os critérios de aceite.
<!-- kit:endif -->

## Critérios de qualidade

- Cada problema aponta um local e um critério, não uma preferência.
- O autor corrige os apontamentos antes da integração.
<!-- kit:if safety -->
- Risco ao domínio do usuário sempre bloqueia, mesmo fora do escopo revisado.
<!-- kit:endif -->
