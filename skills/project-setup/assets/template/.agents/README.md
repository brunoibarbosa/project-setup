# Recursos para agentes de IA

Esta pasta define **como** agentes trabalham no projeto. **O que** o produto deve fazer, as decisões e as regras
estão em [`docs/`](../docs/README.md), que é a fonte de verdade. Nada aqui repete uma regra de `docs/`: os recursos
apontam para ela.

Os recursos são independentes de ferramenta. Qualquer agente capaz de ler Markdown pode usá-los; adaptadores finos
ligam cada ferramenta a esta pasta.

## Conteúdo

| Pasta | O que define |
|---|---|
| [`roles/`](roles/) | Contratos dos papéis: responsabilidade, permissões, proibições, entradas, saídas e quando escalar |
| [`skills/`](skills/) | Procedimentos reutilizáveis, no formato aberto Agent Skills (`<nome>/SKILL.md`) |
| [`processes/`](processes/) | Workflows: processos completos, com etapas, papéis, pontos de decisão e retornos |
| [`templates/`](templates/) | Modelos de comunicação entre agentes: pedido de tarefa, relatório de entrega, relatório de revisão e relatório de retrospectiva |
| [`adapters/`](adapters/) | Comandos e peculiaridades de ferramentas de execução; não contêm regras |

## Papéis e alocação

Um papel é um contrato, não uma ferramenta nem um modelo. Qualquer agente pode exercer qualquer papel, desde que
cumpra o contrato. A escolha de qual agente, modelo e esforço exercem um papel em cada tarefa é feita pelo
orquestrador no início de cada execução, conforme o contrato [`orchestrator`](roles/orchestrator.md). O agente,
o modelo e o esforço do próprio orquestrador são escolhidos pelo mantenedor no início de cada execução.

| Papel | Resumo |
|---|---|
| [`product`](roles/product.md) | Descoberta, requisitos, regras de negócio e critérios de aceite |
| [`designer`](roles/designer.md) | Design de telas e componentes, padrões de interface e textos visíveis |
| [`architect`](roles/architect.md) | Decisões estruturais, visão da arquitetura e especificações técnicas e de integração |
| [`engineer`](roles/engineer.md) | Planos, código e testes |
| [`reviewer`](roles/reviewer.md) | Conformidade com a especificação, qualidade do código e segurança |
| [`orchestrator`](roles/orchestrator.md) | Decomposição, alocação, integração e aplicação dos gates |

## Regras comuns a todos os papéis

Valem para qualquer agente, em qualquer papel, sem exceção:

1. Ler as fontes de verdade antes de agir: [princípios](../docs/governance/principles.md),
   [processo](../docs/governance/process.md) e [artefatos](../docs/governance/artifacts.md). Quem trabalha com um
   [pedido de tarefa](templates/task-brief.md) lê as seções indicadas em "Regras aplicáveis" do pedido; a leitura
   completa vale para o orquestrador, para o revisor de tarefas R2 e para trabalho fora de uma orquestração. Em
   qualquer tarefa que envolva uma operação irreversível, a
   [política de segurança](../docs/governance/safety.md) é lida sempre por inteiro.
2. Nunca executar operação irreversível em ambiente real fora do gate definido na
   [política de segurança](../docs/governance/safety.md).
3. Nunca alterar a branch principal definida no
   [perfil do projeto](../docs/governance/project-profile.md).
4. Nunca aprovar o próprio trabalho nem mudar um artefato para um estado de aprovação.
5. Nunca inventar requisitos, decisões ou fatos para preencher uma lacuna: escalar.
6. Agir somente dentro das permissões do próprio contrato. Uma exceção é decidida pelo mantenedor.
7. Atualizar, no mesmo trabalho, a documentação afetada pelo que foi feito.
8. Propor, e não aplicar, mudanças em [princípios](../docs/governance/principles.md),
   [processo](../docs/governance/process.md), [artefatos](../docs/governance/artifacts.md) e
   [segurança](../docs/governance/safety.md): esses documentos só mudam pelo mantenedor.

## Nomes reservados

`.agents/` é a pasta que várias ferramentas leem por convenção. Algumas delas dão significado próprio a certos
nomes dentro dela, e um arquivo nosso com um desses nomes seria interpretado pela ferramenta. Por isso, dentro de
`.agents/` **não se usa**:

| Nome | Significado em ferramentas |
|---|---|
| `AGENTS.md`, `GEMINI.md` | Instruções carregadas automaticamente |
| `rules/`, `rules.json` | Regras com cabeçalho próprio |
| `agents/` | Definições de agentes |
| `workflows/` | Workflows em formato próprio de ferramenta (por isso os nossos ficam em `processes/`) |
| `plugins/` | Plugins |
| `hooks.json`, `mcp_config.json` | Ganchos e servidores de ferramentas |

O `scripts/sync-agent-adapters.sh --check` falha se algum desses nomes aparecer. Quando uma ferramenta passar a
reservar um nome que usamos, a pasta afetada é renomeada e a tabela acima é atualizada.

## Como evoluir

Contratos e recursos são artefatos de processo. Uma mudança acontece por commit, com o motivo na mensagem, e não
pode contradizer `docs/`. Se a mudança alterar o processo, o documento de processo é atualizado junto.

Lições de execução chegam como propostas da skill [`retrospective`](skills/retrospective/SKILL.md): revisadas por
um agente de outro fornecedor, aprovadas pelo mantenedor e só então aplicadas.
