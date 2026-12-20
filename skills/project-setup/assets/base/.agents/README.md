# Recursos para agentes de IA

Esta pasta define **como** agentes trabalham no projeto. **O que** o produto deve fazer, as decisões e as regras
estão em [`docs/`](../docs/README.md), que é a fonte de verdade. Nada aqui repete uma regra de `docs/`: os recursos
apontam para ela.

Os recursos são independentes de ferramenta. Qualquer agente capaz de ler Markdown pode usá-los; adaptadores finos
ligam cada ferramenta a esta pasta.

## Conteúdo

| Pasta | O que define |
|---|---|
<!-- kit:if orchestration -->
| [`roles/`](roles/) | Contratos dos papéis: responsabilidade, permissões, proibições, entradas, saídas e quando escalar |
| [`skills/`](skills/) | Procedimentos reutilizáveis, no formato aberto Agent Skills (`<nome>/SKILL.md`) |
| [`processes/`](processes/) | Workflows: processos completos, com etapas, papéis, pontos de decisão e retornos |
| [`templates/`](templates/) | Modelos de comunicação entre agentes: pedido de tarefa, relatório de entrega, relatório de revisão e relatório de retrospectiva |
| [`adapters/`](adapters/) | Comandos e peculiaridades de ferramentas de execução; não contêm regras |
<!-- kit:else -->
| [`skills/`](skills/) | Procedimentos reutilizáveis, no formato aberto Agent Skills (`<nome>/SKILL.md`) |
<!-- kit:endif -->

<!-- kit:if orchestration -->
## Papéis e alocação

Um papel é um contrato, não uma ferramenta nem um modelo. Qualquer agente pode exercer qualquer papel, desde que
cumpra o contrato. A escolha de qual agente, modelo e esforço exercem um papel em cada tarefa é feita pelo
orquestrador no início de cada execução, conforme o contrato [`orchestrator`](roles/orchestrator.md). O agente,
o modelo e o esforço do próprio orquestrador são escolhidos pelo mantenedor no início de cada execução.

| Papel | Resumo |
|---|---|
| [`product`](roles/product.md) | Descoberta, requisitos, regras de negócio e critérios de aceite |
<!-- kit:if ui -->
| [`designer`](roles/designer.md) | Design de telas e componentes, padrões de interface e textos visíveis |
<!-- kit:endif -->
| [`architect`](roles/architect.md) | Decisões estruturais, visão da arquitetura e especificações técnicas e de integração |
<!-- kit:if plans_repo -->
| [`engineer`](roles/engineer.md) | Planos, código e testes |
<!-- kit:else -->
| [`engineer`](roles/engineer.md) | Código e testes |
<!-- kit:endif -->
<!-- kit:if safety -->
| [`reviewer`](roles/reviewer.md) | Conformidade com a especificação, qualidade do código e segurança |
<!-- kit:else -->
| [`reviewer`](roles/reviewer.md) | Conformidade com a especificação e qualidade do código |
<!-- kit:endif -->
| [`orchestrator`](roles/orchestrator.md) | Decomposição, alocação, integração e aplicação dos gates |

<!-- kit:endif -->
## Regras comuns

<!-- kit:if orchestration -->
Valem para qualquer agente, em qualquer papel, sem exceção:
<!-- kit:else -->
Valem para qualquer agente que trabalha neste repositório, sem exceção:
<!-- kit:endif -->

- Ler as fontes de verdade antes de agir: [princípios](../docs/governance/principles.md),
  [processo](../docs/governance/process.md) e [artefatos](../docs/governance/artifacts.md).
<!-- kit:if orchestration -->
- Quem trabalha com um [pedido de tarefa](templates/task-brief.md) lê as seções indicadas em "Regras aplicáveis" do
  pedido; a leitura completa vale para o orquestrador, para o revisor de tarefas R2 e para trabalho fora de uma
  orquestração.
<!-- kit:endif -->
<!-- kit:if safety -->
- Em qualquer tarefa que envolva uma operação irreversível, a [política de segurança](../docs/governance/safety.md) é
  lida sempre por inteiro, e nenhuma operação irreversível acontece fora do gate.
<!-- kit:endif -->
- Nunca alterar a branch principal definida no [perfil do projeto](../docs/governance/project-profile.md), salvo por
  delegação explícita do mantenedor na publicação de uma versão ([versões](../docs/governance/process.md#versões)).
- Nunca aprovar o próprio trabalho nem mudar um artefato para um estado de aprovação (`Approved`, `Accepted`,
  `Implemented`): propor a mudança, com as evidências, e deixar a aplicação ao mantenedor.
- Nunca inventar requisitos, decisões ou fatos para preencher uma lacuna: escalar.
<!-- kit:if orchestration -->
- Agir somente dentro das permissões do próprio contrato. Uma exceção é decidida pelo mantenedor.
<!-- kit:endif -->
- Atualizar, no mesmo trabalho, a documentação afetada pelo que foi feito.
<!-- kit:if safety -->
- Propor, e não aplicar, mudanças em [princípios](../docs/governance/principles.md),
  [processo](../docs/governance/process.md), [artefatos](../docs/governance/artifacts.md) e
  [segurança](../docs/governance/safety.md): esses documentos só mudam pelo mantenedor.
<!-- kit:else -->
- Propor, e não aplicar, mudanças em [princípios](../docs/governance/principles.md),
  [processo](../docs/governance/process.md) e [artefatos](../docs/governance/artifacts.md): esses documentos só mudam
  pelo mantenedor.
<!-- kit:endif -->

## Nomes reservados

`.agents/` é a pasta que várias ferramentas leem por convenção. Algumas delas dão significado próprio a certos
nomes dentro dela, e um arquivo nosso com um desses nomes seria interpretado pela ferramenta. Por isso, dentro de
`.agents/` **não se usa**:

| Nome | Significado em ferramentas |
|---|---|
| `AGENTS.md`, `GEMINI.md` | Instruções carregadas automaticamente |
| `rules/`, `rules.json` | Regras com cabeçalho próprio |
| `agents/` | Definições de agentes |
| `workflows/` | Workflows em formato próprio de ferramenta (por isso processos ficam em `processes/`) |
| `plugins/` | Plugins |
| `hooks.json`, `mcp_config.json` | Ganchos e servidores de ferramentas |

O `sh scripts/sync-agent-adapters.sh --check` falha se algum desses nomes aparecer. Quando uma ferramenta passar a
reservar um nome que usamos, a pasta afetada é renomeada e a tabela acima é atualizada.

## Como evoluir

Contratos e recursos são artefatos de processo. Uma mudança acontece por commit, com o motivo na mensagem, e não
pode contradizer `docs/`. Se a mudança alterar o processo, o documento de processo é atualizado junto.
<!-- kit:if orchestration -->

Lições de execução chegam como propostas da skill [`retrospective`](skills/retrospective/SKILL.md): revisadas por
um agente de outro fornecedor, aprovadas pelo mantenedor e só então aplicadas.
<!-- kit:endif -->
