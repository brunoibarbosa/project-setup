# Documentação do projeto

<!-- kit:if plans_repo -->
Esta pasta é a fonte oficial de verdade do projeto: princípios, processo, produto, arquitetura, especificações,
planos e qualidade. Pessoas e agentes de IA leem os mesmos documentos.
<!-- kit:else -->
Esta pasta é a fonte oficial de verdade do projeto: princípios, processo, produto, arquitetura, especificações e
qualidade. Pessoas e agentes de IA leem os mesmos documentos.
<!-- kit:endif -->

## Por onde começar

- [Princípios de engenharia](governance/principles.md): o que orienta todas as decisões.
- [Processo de desenvolvimento](governance/process.md): fluxo, trilhas, gates, Definition of Ready e Definition of Done.
- [Artefatos](governance/artifacts.md): catálogo, identificadores, estados e rastreabilidade.
<!-- kit:if safety -->
- [Segurança](governance/safety.md): o que pode ser executado em ambiente real e como.
<!-- kit:endif -->
- [Padrões de código](governance/coding-standards.md): arquitetura, erros, testes e verificações.
<!-- kit:if ui -->
- [Padrões de interface](governance/ui-standards.md): textos, estados, ações, acessibilidade e limites.
<!-- kit:endif -->
- [Perfil do projeto](governance/project-profile.md): stack, comandos, branches e características deste projeto.

## Organização

| Pasta | Conteúdo |
|---|---|
| [`governance/`](governance/) | Como o projeto funciona: princípios, processo, políticas e padrões |
| [`product/`](product/) | O que o produto é e deve fazer: visão, requisitos, regras e roadmap |
| [`architecture/`](architecture/) | Estrutura técnica e decisões arquiteturais (`ADR`) |
| `docs/specs/` | Especificações de funcionalidades e integrações (`SPEC`) |
<!-- kit:if plans_archive -->
| `docs/plans/` | Planos temporários de execução (`PLAN`) em `active/` e `completed/` |
<!-- kit:endif -->
<!-- kit:if plans_ephemeral -->
| `docs/plans/` | Planos temporários de execução (`PLAN`) em andamento (removidos ao integrar) |
<!-- kit:endif -->
| `docs/knowledge/` | Pesquisas técnicas (`RES`) |
| [`quality/`](quality/) | Estratégia de testes e relatórios de verificação (`VAL`, em `docs/quality/validations/`) |
| [`templates/`](templates/) | Modelos dos artefatos numerados |

<!-- kit:if plans_repo -->
As pastas de artefatos (`docs/specs/`, `docs/architecture/adr/`, `docs/knowledge/research/`, `docs/quality/validations/`,
`docs/plans/`) são criadas quando recebem o primeiro arquivo.
<!-- kit:else -->
As pastas de artefatos (`docs/specs/`, `docs/architecture/adr/`, `docs/knowledge/research/`, `docs/quality/validations/`)
são criadas quando recebem o primeiro arquivo.
<!-- kit:endif -->

## Idiomas

- Documentos em português.
- Nomes de pastas e arquivos, identificadores e estados dos artefatos em inglês.
- Código e comentários em inglês; textos visíveis do produto no idioma definido no
  [perfil do projeto](governance/project-profile.md).
