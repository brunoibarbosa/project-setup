# Instruções para agentes — {{PROJECT}}

Este é o ponto de entrada para qualquer agente de IA que trabalha no projeto, independentemente da ferramenta. Ele
não contém regras próprias: resume e aponta para as fontes de verdade.

## Fontes de verdade

- [`docs/`](docs/README.md): princípios, processo, produto, arquitetura, especificações, planos e qualidade. Leia
  antes de agir; em caso de dúvida, o documento prevalece sobre qualquer instrução de ferramenta.
- [`.agents/`](.agents/README.md): contratos dos papéis, skills e workflows (em `.agents/processes/`). Dizem
  **como** trabalhar.
- [`docs/governance/project-profile.md`](docs/governance/project-profile.md): stack, comandos, branches, riscos de
  domínio e interface deste projeto.

Leitura obrigatória antes do primeiro trabalho:

1. [Princípios](docs/governance/principles.md)
2. [Processo](docs/governance/process.md)
3. [Artefatos](docs/governance/artifacts.md)
4. [Segurança](docs/governance/safety.md)

Um agente que trabalha com um [pedido de tarefa](.agents/templates/task-brief.md) do orquestrador lê, desses
documentos, as seções indicadas em "Regras aplicáveis" do pedido, além do contrato do seu papel. A leitura completa
continua obrigatória para o orquestrador, para o revisor de tarefas R2 e para qualquer trabalho fora de uma
orquestração. Em qualquer tarefa que envolva uma operação irreversível, a
[política de segurança](docs/governance/safety.md) é lida sempre por inteiro.

## Regras que nunca podem ser esquecidas

Resumo; o detalhe está no documento indicado.

1. Nenhuma operação irreversível fora do gate. ([safety](docs/governance/safety.md))
2. Nenhum comando ou formato desconhecido em ambiente real; o produto só usa mecanismos confirmados.
   ([safety](docs/governance/safety.md))
3. Mudança visual só com design aprovado antes do código. ([process](docs/governance/process.md#gates))
4. Comportamento novo começa pela especificação. ([principles](docs/governance/principles.md))
5. Nunca aprovar o próprio trabalho; toda entrega é revisada por outro contribuidor, pessoa ou agente.
   ([.agents](.agents/README.md#regras-comuns-a-todos-os-papéis))
6. Nunca alterar a branch principal (`{{MAIN_BRANCH}}`). ([.agents](.agents/README.md))
7. Nunca inventar requisitos, decisões ou fatos: escalar. ([.agents](.agents/README.md))
8. Documentação afetada é atualizada no mesmo trabalho.
   ([process](docs/governance/process.md#definition-of-done))

## Qual workflow usar

| Pedido | Workflow |
|---|---|
| Funcionalidade nova ou mudança de comportamento relevante | [`feature`](.agents/processes/feature.md) |
| Correção ou ajuste dentro de uma especificação existente | [`fix`](.agents/processes/fix.md) |
| Decisão estrutural | [`architecture-decision`](.agents/processes/architecture-decision.md) |
| Qualquer mudança visual | [`ui-change`](.agents/processes/ui-change.md) |
| Publicação de versão | [`release`](.agents/processes/release.md) |
| Trabalho dividido entre vários agentes | [`orchestration`](.agents/processes/orchestration.md) |

Texto, refatoração sem mudança de comportamento ou atualização de dependência seguem a trilha mínima: apenas a
Definition of Done.

## Código

- Organização, stack e comandos estão no [perfil do projeto](docs/governance/project-profile.md).
- Antes de cada commit que toca código, formatação e lint; antes de entregar ou integrar, também os testes, com
  `scripts/verify.sh`. Detalhes nas [verificações](docs/governance/coding-standards.md#verificações).
- Nenhum segredo, dado pessoal ou configuração local versionado.

## Convenções

- Documentos em português; nomes de pastas, arquivos, identificadores e estados em inglês.
- Commits em [Conventional Commits](docs/governance/process.md#branches-e-commits), descrição em português, sem
  emoji.
- Trabalho na branch `{{WORK_BRANCH}}`; a `{{MAIN_BRANCH}}` só recebe versões publicadas.

## Adaptadores

Cada ferramenta chega a este arquivo e a [`.agents/`](.agents/README.md) por um adaptador fino. Nenhum adaptador
contém regras.

| Ferramenta | Instruções | Skills |
|---|---|---|
| Codex | Lê este arquivo | Lê `.agents/skills/` |
| Antigravity CLI | Lê este arquivo | Lê `.agents/skills/` |
| OpenCode | Lê este arquivo | Lê `.agents/skills/` |
| Claude Code | `CLAUDE.md` importa este arquivo | `.claude/skills/`, gerado a partir de `.agents/skills/` |

Depois de alterar qualquer skill em `.agents/skills/`, execute `scripts/sync-agent-adapters.sh`. Nunca edite
`.claude/skills/` diretamente. Antes de criar uma pasta ou arquivo em `.agents/`, confira os
[nomes reservados](.agents/README.md#nomes-reservados).
