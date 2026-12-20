# Instruções para agentes

Este é o ponto de entrada para qualquer agente de IA que trabalha no projeto, independentemente da ferramenta. Ele
não contém regras próprias: resume e aponta para as fontes de verdade.

## Fontes de verdade

<!-- kit:if plans_repo -->
- [`docs/`](docs/README.md): princípios, processo, produto, arquitetura, especificações, planos e qualidade. Leia antes de agir; em caso de dúvida, o documento prevalece sobre qualquer instrução de ferramenta.
<!-- kit:else -->
- [`docs/`](docs/README.md): princípios, processo, produto, arquitetura, especificações e qualidade. Leia antes de agir; em caso de dúvida, o documento prevalece sobre qualquer instrução de ferramenta.
<!-- kit:endif -->
<!-- kit:if orchestration -->
- [`.agents/`](.agents/README.md): contratos dos papéis, skills e workflows (em `.agents/processes/`). Dizem **como** trabalhar.
<!-- kit:else -->
- [`.agents/`](.agents/README.md): skills reutilizáveis e regras operacionais comuns para agentes de código.
<!-- kit:endif -->
<!-- kit:if ui -->
- [`docs/governance/project-profile.md`](docs/governance/project-profile.md): stack, comandos, branches, riscos de domínio e interface deste projeto.
<!-- kit:else -->
- [`docs/governance/project-profile.md`](docs/governance/project-profile.md): stack, comandos, branches e riscos de domínio deste projeto.
<!-- kit:endif -->

Leitura obrigatória antes do primeiro trabalho:

1. [Princípios](docs/governance/principles.md)
2. [Processo](docs/governance/process.md)
3. [Artefatos](docs/governance/artifacts.md)
<!-- kit:if safety -->
4. [Segurança](docs/governance/safety.md)
<!-- kit:endif -->

<!-- kit:if orchestration -->
Um agente que trabalha com um [pedido de tarefa](.agents/templates/task-brief.md) do orquestrador lê, desses
documentos, as seções indicadas em "Regras aplicáveis" do pedido, além do contrato do seu papel. A leitura completa
continua obrigatória para o orquestrador, para o revisor de tarefas R2 e para qualquer trabalho fora de uma
orquestração.
<!-- kit:if safety -->
Em qualquer tarefa que envolva uma operação irreversível, a [política de segurança](docs/governance/safety.md) é lida sempre por inteiro.
<!-- kit:endif -->
<!-- kit:endif -->

## Regras que nunca podem ser esquecidas

Resumo; o detalhe está no documento indicado.

<!-- kit:if safety -->
- Nenhuma operação irreversível fora do gate. ([safety](docs/governance/safety.md))
- Nenhum comando ou formato desconhecido em ambiente real; o produto só usa mecanismos confirmados. ([safety](docs/governance/safety.md))
<!-- kit:endif -->
<!-- kit:if ui -->
- Mudança visual só com design aprovado antes do código. ([process](docs/governance/process.md#gates))
<!-- kit:endif -->
- Comportamento novo começa pela especificação. ([principles](docs/governance/principles.md))
- Nunca aprovar o próprio trabalho; toda entrega é revisada por outro contribuidor, pessoa ou agente. ([.agents](.agents/README.md#regras-comuns))
- Nunca alterar a branch principal (definida em [project-profile.md](docs/governance/project-profile.md#branches)), salvo delegação explícita do mantenedor na publicação de versão. ([process](docs/governance/process.md#versões))
- Nunca inventar requisitos, decisões ou fatos: escalar. ([.agents](.agents/README.md#regras-comuns))
- Documentação afetada é atualizada no mesmo trabalho. ([process](docs/governance/process.md#definition-of-done))
- Nenhum segredo, dado pessoal ou configuração local versionado. ([coding-standards](docs/governance/coding-standards.md#segurança))

<!-- kit:if orchestration -->
## Qual workflow usar

| Pedido | Workflow |
|---|---|
| Funcionalidade nova ou mudança de comportamento relevante | [`feature`](.agents/processes/feature.md) |
| Correção ou ajuste dentro de uma especificação existente | [`fix`](.agents/processes/fix.md) |
| Decisão estrutural | [`architecture-decision`](.agents/processes/architecture-decision.md) |
<!-- kit:if ui -->
| Qualquer mudança visual | [`ui-change`](.agents/processes/ui-change.md) |
<!-- kit:endif -->
| Publicação de versão | [`release`](.agents/processes/release.md) |
| Trabalho dividido entre vários agentes | [`orchestration`](.agents/processes/orchestration.md) |

Texto, refatoração sem mudança de comportamento ou atualização de dependência seguem a trilha mínima: apenas a
Definition of Done.
<!-- kit:else -->
## Qual trilha usar

| Pedido | Trilha |
|---|---|
| Funcionalidade nova ou mudança de comportamento relevante | [Trilha completa](docs/governance/process.md#trilhas) |
| Correção ou ajuste dentro de uma especificação existente | [Trilha curta](docs/governance/process.md#trilhas) |
| Texto, refatoração sem mudança de comportamento ou atualização de dependência | [Trilha mínima](docs/governance/process.md#trilhas) |
| Decisão estrutural difícil de reverter | [ADR](docs/governance/process.md#gates) (`docs/architecture/adr/`) |
| Publicação de versão | [Versões](docs/governance/process.md#versões) |
<!-- kit:if ui -->
| Qualquer mudança visual | [Gate visual](docs/governance/process.md#gates) |
<!-- kit:endif -->
<!-- kit:endif -->

## Código

- Organização, stack e comandos estão no [perfil do projeto](docs/governance/project-profile.md).
- Antes de cada commit que toca código, formatação e lint; antes de entregar ou integrar, também os testes, com
  `sh scripts/verify.sh`. Detalhes nas [verificações](docs/governance/coding-standards.md#verificações).
- Nenhum segredo, dado pessoal ou configuração local versionado.

## Convenções

- Documentos em português; nomes de pastas, arquivos, identificadores e estados em inglês.
- Cada artefato tem local fixo: ADRs em `docs/architecture/adr/`, especificações em `docs/specs/`; os demais no
  [catálogo](docs/governance/artifacts.md#catálogo).
- Commits em [Conventional Commits](docs/governance/process.md#branches-e-commits), descrição em português, sem
  emoji.
- Trabalho na branch de trabalho; a branch principal só recebe versões publicadas (nomes em [project-profile.md](docs/governance/project-profile.md#branches)).

## Adaptadores

Cada ferramenta chega a este arquivo e a [`.agents/`](.agents/README.md) por um adaptador fino. Nenhum adaptador
contém regras.

| Ferramenta | Instruções | Skills |
|---|---|---|
| Codex | Lê este arquivo | Lê `.agents/skills/` |
| Antigravity CLI | Lê este arquivo | Lê `.agents/skills/` |
| OpenCode | Lê este arquivo | Lê `.agents/skills/` |
<!-- kit:if adapter_claude -->
| Claude Code | `CLAUDE.md` importa este arquivo | `.claude/skills/`, gerado a partir de `.agents/skills/` |
<!-- kit:endif -->
<!-- kit:if adapter_gemini -->
| Gemini CLI | `GEMINI.md` importa este arquivo | `.gemini/skills/`, gerado a partir de `.agents/skills/` |
<!-- kit:endif -->

<!-- kit:if has_skill_copies -->
Depois de alterar qualquer skill em `.agents/skills/`, execute `sh scripts/sync-agent-adapters.sh` (nunca edite as pastas
geradas diretamente). Antes de criar uma pasta ou arquivo em `.agents/`, confira os
[nomes reservados](.agents/README.md#nomes-reservados).
<!-- kit:else -->
Antes de criar uma pasta ou arquivo em `.agents/`, confira os [nomes reservados](.agents/README.md#nomes-reservados).
<!-- kit:endif -->
