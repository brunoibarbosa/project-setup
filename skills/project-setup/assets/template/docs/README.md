# Documentação de {{PROJECT}}

Esta pasta é a fonte oficial de verdade do projeto: princípios, processo, produto, arquitetura, especificações,
planos e qualidade. Pessoas e agentes de IA leem os mesmos documentos.

## Por onde começar

1. [Princípios de engenharia](governance/principles.md): o que orienta todas as decisões.
2. [Processo de desenvolvimento](governance/process.md): fases, trilhas, gates, Definition of Ready e Definition
   of Done.
3. [Artefatos](governance/artifacts.md): catálogo, identificadores, estados e rastreabilidade.
4. [Segurança](governance/safety.md): o que pode ser executado em ambiente real e como.
5. [Padrões de código](governance/coding-standards.md): arquitetura, tipos, erros, código inseguro e verificações.
6. [Padrões de interface](governance/ui-standards.md): textos, estados, ações, acessibilidade e limites.
7. [Perfil do projeto](governance/project-profile.md): stack, comandos, branches, riscos e interface.

## Organização

| Pasta | Conteúdo |
|---|---|
| [`governance/`](governance/) | Como o projeto funciona: princípios, processo, políticas e padrões |
| [`product/`](product/) | O que o produto é e deve fazer: visão, requisitos e regras |
| [`architecture/`](architecture/) | Estrutura técnica e decisões arquiteturais (ADRs) |
| `docs/specs/` | Especificações de funcionalidades e integrações (SPEC) |
| `docs/plans/` | Planos de implementação (PLAN) |
| `docs/knowledge/` | Pesquisas técnicas (RES) |
| [`quality/`](quality/) | Estratégia de testes e validações |
| [`templates/`](templates/) | Modelos de cada artefato |

As pastas de artefatos são criadas quando recebem o primeiro arquivo. Esta tabela acompanha o que existe.

## Idiomas

- Documentos em português.
- Nomes de pastas e arquivos, identificadores e estados dos artefatos em inglês.
- Código e comentários em inglês; textos visíveis do produto no idioma definido no
  [perfil do projeto](governance/project-profile.md).
