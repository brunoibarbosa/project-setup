# Processo de desenvolvimento

Este documento define como o trabalho acontece no projeto, do entendimento do problema até a evolução do que já foi
entregue. Vale igualmente para pessoas e agentes de IA. Os identificadores, estados e regras de cada artefato estão
em [artifacts.md](artifacts.md).

## Papéis humanos

| Papel | Responsabilidade |
|---|---|
| Mantenedor | Define prioridades, aprova artefatos, libera gates e decide em caso de conflito |
| Contribuidor | Qualquer pessoa ou agente que produz ou revisa artefatos seguindo este processo |

<!-- kit:if orchestration -->
Os papéis exercidos por agentes em orquestração são definidos em [`.agents/roles/`](../../.agents/README.md).
<!-- kit:else -->
Agentes de código atuam como contribuidores e revisores independentes seguindo este processo e as skills em [`.agents/skills/`](../../.agents/README.md).
<!-- kit:endif -->

## Ciclo de trabalho

```
Entendimento e Especificação -> [Arquitetura] -> [Planejamento] -> Implementação e Testes -> Revisão e Validação -> Evolução
```

O fluxo não é rígido nem linear: descobertas na implementação atualizam a especificação (ou geram um novo ADR) antes de
prosseguir, e o tamanho da cerimônia acompanha a trilha escolhida.

### 1. Entendimento e Especificação

- Entender o problema, escopo, fora de escopo e riscos. Se houver dúvida técnica relevante, registrar uma pesquisa (`RES`).
- Atualizar os documentos vivos de produto quando surgirem novos objetivos, requisitos ou regras (`docs/product/vision.md`, `requirements.md`, `rules.md`).
- Escrever ou atualizar a especificação (`SPEC`) com comportamento esperado, cenários e critérios de aceite verificáveis (`AC-n`). Uma atualização reescreve o trecho afetado no lugar ([evolução das especificações](artifacts.md#evolução-das-especificações)).
<!-- kit:if ui -->
- Se houver mudança visual, desenhar e registrar a aprovação do mantenedor na seção **Interface** da `SPEC` antes de implementar.
<!-- kit:endif -->

### 2. Arquitetura (quando aplicável)

- Necessária apenas quando a mudança exige decisão estrutural difícil de reverter ou contraria uma decisão existente.
- Conta como estrutural: contrato entre partes, dado persistido, tecnologia ou estrutura de módulos, escopo do produto
  (o que entra ou sai de uma versão) e política transversal (fuso, idioma, autenticação, tratamento comum de erros).
  Uma decisão desse tipo tomada durante a escrita de uma `SPEC` também vira `ADR`, e a `SPEC` só o cita.
- Registrar alternativas, decisão e consequências em um `ADR` e atualizar `docs/architecture/overview.md`.

### 3. Planejamento de execução

<!-- kit:if plans_archive -->
- Para entregas com múltiplas etapas ou divisão de tarefas, criar um `PLAN` em `docs/plans/active/` (estilo ExecPlan: escopo, estratégia, passos verificáveis, riscos e critério de conclusão).
- Planos não são rastreadores ao vivo permanentes nem fonte de verdade do produto. Ao encerrar a entrega, o conhecimento durável fica em `SPEC`/`ADR`/código e o plano é movido para `docs/plans/completed/` (`Done` ou `Cancelled`).
<!-- kit:endif -->
<!-- kit:if plans_ephemeral -->
- Para entregas com múltiplas etapas ou divisão de tarefas, criar um `PLAN` em `docs/plans/` (estilo ExecPlan: escopo, estratégia, passos verificáveis, riscos e critério de conclusão).
- Planos são temporários de execução: servem para coordenar e revisar o trabalho e são removidos do repositório ao integrar a entrega, mantendo apenas `SPEC`, `ADR` e commits como documentação permanente.
<!-- kit:endif -->
<!-- kit:if plans_external -->
- O planejamento detalhado das etapas de código é efêmero e fica fora do repositório (na ferramenta do agente, na conversa ou na descrição do PR/issue).
- Apenas decisões permanentes (`ADR`), comportamento (`SPEC`) e código/testes ficam versionados no repositório.
<!-- kit:endif -->

### 4. Implementação e Testes

- Implementar de forma incremental, escrevendo testes automatizados (preferencialmente teste primeiro para regras e contratos) ligados aos critérios de aceite da `SPEC`.
- Rodar `sh scripts/verify.sh` e atualizar a documentação afetada no mesmo trabalho.
- Se a implementação revelar comportamento não previsto, atualizar a `SPEC` antes de consolidar o código.

### 5. Revisão e Validação

- Toda entrega é revisada por um contribuidor diferente do autor (pessoa ou agente de outro fornecedor/modelo quando aplicável).
- Critério de aceite que não é verificável por teste automatizado é conferido e registrado em um relatório de verificação (`VAL`), no repositório.
<!-- kit:if safety -->
- Quando a conferência exigir ambiente real, passar pelo gate de operação irreversível e registrar o `VAL` com `type: real-environment`.
<!-- kit:endif -->
- Com todos os critérios verificados, o autor (ou o orquestrador) propõe `Implemented` com a tabela critério -> evidência (teste ou `VAL`); o mantenedor aprova alterando o estado ([estados das especificações](artifacts.md#especificações-spec)).

### 6. Evolução

- Registrar dívida técnica, prioridades e próximos passos em [`docs/product/roadmap.md`](../product/roadmap.md).

## Trilhas

Nem todo trabalho precisa passar por todas as etapas. A trilha é escolhida pelo risco e pelo tamanho da mudança.

| Trilha | Quando usar | Exigências |
|---|---|---|
<!-- kit:if plans_repo -->
| Completa | Funcionalidade nova, integração nova, mudança de comportamento relevante | `SPEC` aprovada (`ADR` se estrutural, `PLAN` quando multi-etapa), testes, revisão e atualização de docs |
<!-- kit:else -->
| Completa | Funcionalidade nova, integração nova, mudança de comportamento relevante | `SPEC` aprovada (`ADR` se estrutural), testes, revisão e atualização de docs |
<!-- kit:endif -->
| Curta | Correção ou ajuste dentro de uma especificação existente | Reprodução com teste, correção, revisão e atualização da `SPEC` se algum detalhe mudar |
| Mínima | Texto, refatoração sem mudança de comportamento, atualização de dependência | Apenas a Definition of Done |

Na dúvida entre duas trilhas, usar a mais completa.

## Gates

Gates são pontos que exigem liberação explícita do mantenedor, independentemente da trilha.

| Gate | Quando | Exige |
|---|---|---|
<!-- kit:if safety -->
| Operação irreversível | Ação que não pode ser desfeita com segurança (gravação em equipamento, produção, migração, exclusão, envio externo) | Pergunta técnica específica, aviso do que vai mudar, cópia/rollback e liberação do mantenedor ([safety.md](safety.md)) |
<!-- kit:endif -->
<!-- kit:if ui -->
| Mudança visual | Qualquer alteração de tela, componente, ícone, cor ou texto da interface | Design aprovado antes do código, registrado na especificação |
<!-- kit:endif -->
| Decisão estrutural | Decisão difícil de reverter ou que contraria um ADR | ADR aceito |
| Versão | Publicação de uma versão | Definition of Done geral, especificações da versão em `Implemented` (`sh scripts/check-docs.sh --release`) e aprovação do mantenedor |

## Definition of Ready

Uma tarefa está pronta para implementação quando:

<!-- kit:if plans_repo -->
- na trilha completa, a especificação relacionada está `Approved` (e o plano está definido quando multi-etapa);
<!-- kit:else -->
- na trilha completa, a especificação relacionada está `Approved`;
<!-- kit:endif -->
- nas trilhas curta e mínima, o escopo está claro e sem mudança de requisito não combinada;
- os gates aplicáveis foram liberados;
- não há dúvida aberta que impeça o trabalho.

## Definition of Done

Uma entrega está concluída quando:

- o comportamento atende aos critérios de aceite da especificação (quando aplicável);
- o código compila e `sh scripts/verify.sh` passa (formatação, lint e testes);
- `sh scripts/check-docs.sh` e `sh scripts/sync-agent-adapters.sh --check` passam;
- a documentação afetada foi atualizada no mesmo trabalho, conforme a tabela de [documentos vivos](#documentos-vivos);
<!-- kit:if safety -->
- nenhuma operação irreversível aconteceu sem o gate correspondente;
<!-- kit:endif -->
- o trabalho foi revisado por um contribuidor diferente do autor.

### Documentos vivos

Cada tipo de mudança arrasta os documentos abaixo, no mesmo trabalho:

| Mudança | Documento a atualizar |
|---|---|
| Componente, adaptador, contrato entre partes ou tecnologia novo, removido ou trocado | `docs/architecture/overview.md` |
| Escopo do produto (o que entra ou sai de uma versão) ou objetivo novo | `docs/product/vision.md` e `docs/product/roadmap.md` |
| Requisito ou regra de negócio novo ou alterado | `docs/product/requirements.md` ou `docs/product/rules.md` |
| Camada, ambiente ou comando de teste novo, ou mudança relevante no tempo da suíte | `docs/quality/test-strategy.md` e o perfil do projeto |
| Comando de build, execução, formatação, lint ou teste novo ou alterado | Perfil do projeto (Comandos) e `scripts/verify.conf` |
| Regra de código própria da stack | `docs/governance/coding-standards.md` (Regras da stack) |
| Mudança visível a quem usa ou integra | `CHANGELOG.md`, na seção da próxima versão |

## Aprovação

O mantenedor aprova um artefato alterando o seu estado em um commit (ou aprovando o PR que contém essa mudança), depois
da revisão por um contribuidor diferente do autor.

Uma mudança em artefato já aprovado (por exemplo, uma `SPEC` `Approved` ou `Implemented`) volta o estado para
`In Review` e passa pela mesma revisão e aprovação. A aprovação do estado fica no cabeçalho e no commit, nunca no
corpo nem no Histórico do artefato.
<!-- kit:if ui -->
A exceção é o registro da aprovação do design na seção **Interface** da `SPEC`, exigido pelo gate de mudança visual.
<!-- kit:endif -->

## Branches e commits

Os nomes exatos e a estratégia de merge da release ficam no [perfil do projeto](project-profile.md#branches):

| Papel | Uso |
|---|---|
| Branch de trabalho | Trabalho do dia a dia |
| Branch principal | Somente versões publicadas: recebe o merge da branch de trabalho e a tag `vX.Y.Z` |

Mensagens de commit seguem [Conventional Commits](https://www.conventionalcommits.org/pt-br/v1.0.0/), com a
descrição em português e sem emoji:

```
<tipo>(<escopo opcional>): <descrição no imperativo ou no presente>

<corpo opcional>

Refs: <IDs relacionados, quando houver>
```

Tipos usados: `feat`, `fix`, `docs`, `refactor`, `test`, `perf`, `build`, `chore`.

## Versões

Uma versão sai da branch de trabalho. O detalhe do histórico de mudanças e do aviso de terceiros está em
[coding-standards.md](coding-standards.md#versionamento).

- **Pré-condições:** Definition of Done geral, especificações da versão em `Implemented`
  (`sh scripts/check-docs.sh --release`), histórico de mudanças e `THIRD_PARTY_NOTICES.md` atualizados no commit de
  versão, revisão por outro contribuidor e liberação do mantenedor (gate Versão).
- **Estratégia de merge:** definida no [perfil do projeto](project-profile.md#branches).
  - `merge` (padrão): a branch de trabalho entra na principal sem squash (merge commit ou fast-forward), e as duas
    mantêm o histórico ligado.
  - `squash`: logo depois da tag, a principal volta para a branch de trabalho por merge, antes de qualquer outro
    commit nela; sem isso, as duas branches perdem a base comum.
- **Primeira versão:** se a branch principal não existe, ela nasce da branch de trabalho no commit de versão. Se já
  existe com outro histórico (por exemplo, só um commit inicial), o primeiro merge usa
  `--allow-unrelated-histories`, com confirmação do mantenedor; a principal nunca é reescrita.
- **Pull request de release:** é a única exceção à regra de pull request para a branch de trabalho; vai da branch de
  trabalho para a principal.
- **Tag:** `vX.Y.Z`, criada no commit que a principal recebeu.
- **Quem executa:** liberar a versão, integrar na principal, criar a tag e publicar cabem ao mantenedor. A liberação
  nunca é delegada. Integrar, criar a tag e publicar podem ser delegados a um agente por registro explícito do
  mantenedor (no pull request de release ou na ferramenta de orquestração), com os comandos exatos; o agente executa
  só esses comandos e relata o resultado (commit integrado, tag e publicação).
