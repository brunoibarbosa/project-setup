# Processo de desenvolvimento

Este documento define como o trabalho acontece no projeto, do entendimento do problema até a evolução do que já foi
entregue. Vale igualmente para pessoas e agentes de IA. Os identificadores, estados e regras de cada artefato estão
em [artifacts.md](artifacts.md).

## Papéis humanos

| Papel | Responsabilidade |
|---|---|
| Mantenedor | Define prioridades, aprova artefatos, libera gates e decide em caso de conflito |
| Contribuidor | Qualquer pessoa ou agente que produz ou revisa artefatos seguindo este processo |

Os papéis exercidos por agentes são definidos em contratos próprios, junto aos recursos de IA do projeto.

## Ciclo de vida

```
Descoberta -> Requisitos -> Arquitetura -> Especificação -> Planejamento -> Implementação -> Validação -> Evolução
     ^            ^              ^               ^                                                |
     +------------+--------------+---------------+------------- retorno quando surge algo novo ---+
```

O ciclo não é linear. Qualquer fase pode devolver o trabalho a uma fase anterior quando encontra uma lacuna, um
conflito ou um comportamento não previsto.

### 1. Descoberta

| | |
|---|---|
| Objetivo | Entender o problema ou a oportunidade antes de decidir o que construir |
| Atividades | Levantar contexto, usuários afetados, restrições, alternativas e riscos; investigar quando necessário |
| Entradas | Pedido, problema observado, ideia, resultado de validação ou da evolução |
| Saídas | Visão do produto atualizada; pesquisa (`RES`) quando houve investigação |
| Concluída quando | O problema, o escopo e o que está fora do escopo estão claros |
| Aprovação | Mantenedor |

### 2. Requisitos

| | |
|---|---|
| Objetivo | Definir o que precisa ser verdade para o problema estar resolvido |
| Atividades | Escrever requisitos funcionais, não funcionais e regras de negócio; resolver conflitos com os existentes |
| Entradas | Saídas da descoberta |
| Saídas | `FR`, `NFR`, `RULE` |
| Qualidade | Cada item é verificável, não ambíguo e não descreve implementação |
| Concluída quando | Os itens foram revisados, aprovados e estão sem conflito com os existentes |
| Aprovação | Mantenedor |

### 3. Arquitetura

| | |
|---|---|
| Objetivo | Tomar as decisões estruturais que condicionam a implementação |
| Atividades | Analisar alternativas, avaliar consequências, registrar a decisão |
| Entradas | Requisitos, restrições, arquitetura atual |
| Saídas | `ADR`; visão geral da arquitetura atualizada |
| Concluída quando | A decisão foi revisada e aceita, com alternativas e consequências registradas |
| Aprovação | Mantenedor |

Só é necessária quando o trabalho exige uma decisão estrutural nova ou contraria uma decisão existente.

### 4. Especificação

| | |
|---|---|
| Objetivo | Descrever em detalhe o comportamento esperado, de forma verificável |
| Atividades | Escrever cenários, critérios de aceite, casos-limite, tratamento de erros e contratos |
| Entradas | Requisitos e decisões relacionadas; design aprovado quando houver interface |
| Saídas | `SPEC` |
| Qualidade | Todo critério de aceite pode ser verificado por teste ou por validação registrada |
| Concluída quando | A especificação foi revisada e aprovada |
| Aprovação | Mantenedor |

A especificação descreve **o quê**. Ordem de trabalho, estratégia e tarefas pertencem ao plano.

### 5. Planejamento

| | |
|---|---|
| Objetivo | Transformar a especificação em trabalho executável |
| Atividades | Definir estratégia, decompor em tarefas pequenas, mapear dependências e riscos |
| Entradas | Especificação aprovada |
| Saídas | `PLAN`, com as tarefas dentro dele |
| Concluída quando | O plano foi revisado e aprovado, com tarefas ordenadas e com critério de conclusão |
| Aprovação | Mantenedor |

Quem inicia a primeira tarefa de um plano muda o estado dele para `In Progress`.

### 6. Implementação

| | |
|---|---|
| Objetivo | Produzir código e testes que atendem à especificação |
| Atividades | Implementar tarefa a tarefa, escrever testes, atualizar documentação afetada |
| Entradas | Plano aprovado, ou tarefa da trilha curta ou mínima |
| Saídas | Código, testes, documentação atualizada |
| Concluída quando | Cada tarefa atende à Definition of Done |

Se a implementação revelar comportamento não previsto, a especificação é atualizada antes do código.

### 7. Validação

| | |
|---|---|
| Objetivo | Confirmar que o que foi entregue atende aos critérios de aceite |
| Atividades | Executar testes, revisar conformidade com a especificação, validar no ambiente real quando aplicável |
| Entradas | Implementação concluída |
| Saídas | Testes aprovados; relatório de validação (`VAL`) quando houve conferência manual ou em ambiente real |
| Concluída quando | Todos os critérios de aceite foram verificados |
| Aprovação | Mantenedor (a especificação passa a `Implemented`) |

### 8. Evolução

| | |
|---|---|
| Objetivo | Manter, corrigir e melhorar o que já foi entregue |
| Atividades | Registrar dívida técnica, defeitos, lições aprendidas e oportunidades; reavaliar prioridades |
| Entradas | Uso do produto, validações, revisões, defeitos relatados |
| Saídas | Itens no roadmap (`docs/plans/roadmap.md`) ou em pesquisas; novas entradas para a descoberta; correções pela trilha curta |
| Concluída quando | É contínua: cada item registrado segue para a fase adequada |
| Aprovação | Mantenedor, ao priorizar |

### Retornos

| Situação encontrada | Volta para |
|---|---|
| O problema não está claro ou o escopo mudou | Descoberta |
| Um requisito é ambíguo, conflitante ou está faltando | Requisitos |
| A solução exige uma decisão estrutural nova ou contraria um ADR | Arquitetura (novo ADR; o antigo nunca é editado para mudar a decisão) |
| A implementação revela comportamento não previsto | Especificação |
| Uma tarefa é maior que o planejado ou depende de algo não previsto | Planejamento |
| A revisão reprova uma entrega | O autor da entrega, na mesma fase |
| A validação reprova um critério de aceite | Implementação, ou Especificação se o critério estiver errado |

## Trilhas

Nem todo trabalho precisa passar por todas as fases. A trilha é escolhida pelo risco e pelo tamanho da mudança.

| Trilha | Quando usar | Fases |
|---|---|---|
| Completa | Funcionalidade nova, integração nova, mudança de comportamento relevante | Todas, com Arquitetura quando houver decisão estrutural |
| Curta | Correção ou ajuste dentro de uma especificação existente | Tarefa, implementação e validação; a especificação é atualizada se o comportamento mudar |
| Mínima | Texto, refatoração sem mudança de comportamento, atualização de dependência | Apenas a Definition of Done |

Na dúvida entre duas trilhas, usar a mais completa.

## Gates

Gates são pontos que exigem liberação explícita do mantenedor, independentemente da trilha.

| Gate | Quando | Exige |
|---|---|---|
| Operação irreversível | Qualquer ação que não pode ser desfeita com segurança: gravação em equipamento, escrita em produção, migração, exclusão, envio externo | Pergunta técnica específica, aviso do que vai mudar, cópia ou caminho de rollback e liberação do mantenedor |
| Mudança visual | Qualquer alteração de tela, componente, ícone, cor ou texto da interface | Design aprovado antes do código, registrado na especificação |
| Decisão estrutural | Decisão difícil de reverter ou que contraria um ADR | ADR aceito |
| Versão | Publicação de uma versão | Definition of Done geral e aprovação do mantenedor |

A política completa da operação irreversível está em [safety.md](safety.md).

## Definition of Ready

Uma tarefa está pronta para implementação quando:

- na trilha completa, a especificação relacionada está `Approved` e a tarefa pertence a um plano aprovado;
- nas trilhas curta e mínima, a escolha da trilha está justificada na tarefa;
- a tarefa tem critério de conclusão;
- os gates aplicáveis foram liberados;
- não há dúvida aberta que impeça o trabalho.

## Definition of Done

Uma tarefa está concluída quando:

- o comportamento atende aos critérios de aceite da especificação, quando a tarefa implementa uma (a trilha mínima
  não altera comportamento);
- o código compila e os testes passam;
- os [padrões de código](coding-standards.md) foram seguidos, incluindo as verificações de formatação, lint e testes;
- a documentação afetada foi atualizada no mesmo trabalho;
- nenhuma operação irreversível aconteceu sem o gate correspondente;
- o trabalho foi revisado por um contribuidor diferente do autor.

## Aprovação

O mantenedor aprova um artefato alterando o seu estado em um commit, depois da revisão por um contribuidor diferente
do autor. Não há etapa de aprovação fora do repositório: o histórico registra quem aprovou e quando.

## Branches e commits

| Branch | Uso |
|---|---|
| `{{WORK_BRANCH}}` | Trabalho do dia a dia; recebe os commits diretamente |
| `{{MAIN_BRANCH}}` | Somente versões publicadas: recebe o merge da branch de trabalho e a tag `vX.Y.Z` |

Mensagens de commit seguem [Conventional Commits](https://www.conventionalcommits.org/pt-br/v1.0.0/), com a
descrição em português e sem emoji:

```
<tipo>(<escopo opcional>): <descrição no imperativo ou no presente>

<corpo opcional>

Refs: <IDs relacionados, quando houver>
```

Tipos usados: `feat`, `fix`, `docs`, `refactor`, `test`, `perf`, `build`, `chore`.
