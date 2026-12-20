# Histórico de mudanças — project-setup

Todas as mudanças relevantes da skill `project-setup` são registradas aqui. O formato segue
[Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/) e o projeto usa
[versionamento semântico](https://semver.org/lang/pt-BR/).

## [0.3.1] - 2026-12-19

### Corrigido

- O aviso de seção pendente do `check-docs.sh` disparava em títulos com palavras que contêm "pendências", como
  "Dependências e ciclo de vida"; agora só a palavra isolada conta.

## [0.3.0] - 2026-12-19

### Adicionado

- Seção "Evolução das especificações" em `artifacts.md`: a SPEC descreve o comportamento vigente e muda por reescrita
  no lugar, sem marcadores de onda ou versão, com Histórico de uma linha; decisão estrutural vai para ADR.
- Relatório de verificação (`VAL`) em todos os perfis, com campo `type` (`manual` ou `real-environment`).
- Ciclo de `Implemented`: o autor ou o orquestrador propõe com a tabela critério -> evidência e o mantenedor aplica;
  etapa nova no workflow `orchestration`.
- `check-docs.sh --release`, que falha em SPEC ainda `Approved`, e avisos de artefato fora da pasta, seção pendente
  em SPEC aprovada e SPEC acima de `SPEC_MAX_LINES` (padrão 800, em `scripts/check-docs.conf` opcional).
- Seção "Versões" em `process.md`: estratégia de merge da release (sem squash por padrão), primeira versão, pull
  request de release e delegação explícita de integração, tag e publicação.
- Formato e escopo de `THIRD_PARTY_NOTICES.md` e regra de granularidade do `CHANGELOG.md` em `coding-standards.md`.
- Tabela de documentos vivos na Definition of Done, seção "Regras da stack" em `coding-standards.md` e tabela
  "Camadas deste projeto" em `test-strategy.md`.
- Perfil do projeto com os campos de estratégia de merge da release e de comando do aviso de terceiros.

### Alterado

- `spec-writing`, `architecture-decision` e `review` aplicam as regras de evolução da SPEC e a triagem de decisões;
  revisor e pedido de tarefa apontam o catálogo de locais dos artefatos.
- `SKILL.md` inventaria e funde documentos de padrões pré-existentes no `--into` e preenche `test-strategy.md` e
  `coding-standards.md` no Passo 4.
- Release, contribuição e template de PR preveem o pull request de release; regras comuns admitem a delegação do
  mantenedor na publicação de versão.
- "Onda" passa a "lote", definido como termo de execução que não entra em documentos permanentes.
- CI do kit roda em `push` na `main` e tags e em `pull_request` para a `main`, sem execução dupla.

### Corrigido

- `scripts/verify.sh --staged` exigia os comandos de formatação, lint e teste mesmo em commit só de documentação.
- Pré-requisito do workflow `orchestration` citava o estado inexistente `Approved` para planos.

### Notas de migração da 0.2.0 para a 0.3.0

1. Atualize a skill e rode `scaffold.sh --diff <destino>`; depois `--upgrade`.
2. Arquivos `hybrid` customizados que a 0.3.0 altera geram conflito para merge manual seguido de
   `--upgrade --accept-conflicts`: tipicamente `docs/quality/test-strategy.md`, `docs/README.md`,
   `docs/governance/process.md`, `docs/governance/artifacts.md`, `docs/governance/coding-standards.md`, `AGENTS.md`,
   `.agents/README.md`, `CONTRIBUTING.md` e `.github/pull_request_template.md`. `scripts/verify.sh` customizado com a mesma correção do
   `--staged` fica inalterado.
3. Projetos sem `--safety` recebem `docs/templates/validation.md`; projetos com `--safety` continuam com ele.
4. `docs/governance/project-profile.md` é `owned` e fica preservado: acrescente à mão a linha
   `| Aviso de terceiros | <comando> |` em Comandos e, em Branches, `Estratégia de merge da release: merge` (ou `squash`).
5. Roteiro manual no projeto, sem pressa e por trilha mínima:
   - SPECs `Approved` já entregues: montar a tabela critério -> evidência, registrar em `VAL` as conferências que
     estavam fora do repositório e propor `Implemented` ao mantenedor;
   - SPECs com seções de decisões por onda: levar as decisões estruturais para ADRs, reescrever o corpo no estado
     vigente, encurtar o Histórico para uma linha por mudança e dividir as que passam do limite de tamanho;
   - remover seções "em aberto" de SPECs aprovadas, levando as respostas ao corpo;
   - atualizar `docs/architecture/overview.md`, `vision.md` e `roadmap.md` pela tabela de documentos vivos;
   - fundir documentos de padrões paralelos em `coding-standards.md` e `test-strategy.md`, corrigindo os links (trocar
     só um link num ADR aceito é correção editorial);
   - se a primeira release foi feita com squash, trazer a branch principal de volta para a branch de trabalho por
     merge.
6. Lições de retrospectiva aplicadas em arquivos `managed` de `.agents/` aparecem como conflito. Se a versão nova já
   cobre a lição, atualize esses arquivos com `--upgrade --force-managed` (ou desfaça a edição local) antes de
   encerrar com `--accept-conflicts`, que mantém a cópia local; use `--accept-conflicts` direto só para lições que a
   versão nova não cobre.

## [0.2.0] - 2026-12-13

### Adicionado

- Perfis configuráveis na skill e no `scaffold.sh`:
  - `--mode lean | orchestrated` para escolher entre fluxo enxuto com agentes de código ou orquestração multi-agente completa;
  - `--safety` / `--no-safety` para tornar opcional a política de hardware e operações irreversíveis (`docs/governance/safety.md`, skill `investigation`, template `VAL`);
  - `--ui` / `--no-ui` para tornar opcionais os padrões de interface, skill `ui-design`, papel `designer` e workflow `ui-change`;
  - `--plans archive | ephemeral | external` (padrão `external`) para escolher entre planos em `docs/plans/active/` -> `completed/`, planos temporários em `docs/plans/` removidos ao integrar, ou planejamento fora do repositório;
  - `--adapters none | claude | gemini | claude,gemini` (padrão `none`) para gerar opcionalmente `CLAUDE.md` + `.claude/skills/` e/ou `GEMINI.md` + `.gemini/skills/` além de `AGENTS.md` + `.agents/skills/`.
- Manifesto instalado em `.agents/kit-manifest` (`VERSION` + perfil + hashes SHA-256 por arquivo) e modos `--diff`, `--upgrade`, `--prune`, `--force-managed` e `--accept-conflicts` no `scaffold.sh` para atualizações seguras, persistência de conflitos, encerramento de rastreamento de obsoletos modificados mantidos no projeto e alternância bidirecional entre `lean` e `orchestrated`.
- Catálogos consolidados em `docs/product/requirements.md` (`FR`, `NFR`) e `docs/product/rules.md` (`RULE`), substituindo arquivos individuais com status manual por item.
- `docs/product/roadmap.md` separado dos planos temporários de execução (`docs/plans/active/` e `completed/`).
- `.github/ISSUE_TEMPLATE/config.yml`, `.github/dependabot.yml` e campo `{{REPO_URL}}` no perfil do projeto.
- Suíte de testes automatizados do próprio kit em `scripts/test-kit.sh`.
- Mini-template estruturado na seção `Interface` de `docs/templates/spec.md` e `ui-design/SKILL.md` (layout, tabela de estados visíveis, textos principais e referência externa opcional).

### Alterado

- Fluxo de `docs/governance/process.md`, `docs/governance/artifacts.md` e `.agents/processes/feature.md` enxugado e alinhado às práticas de Spec Kit, Superpowers e ExecPlans, preservando trilhas (Completa, Curta, Mínima), gates e revisão independente.
- Metadados centralizados em `docs/governance/project-profile.md`, mantendo placeholders `{{...}}` apenas em 4 arquivos (`project-profile.md`, `README.md`, `.github/workflows/ci.yml` e `.github/ISSUE_TEMPLATE/config.yml`) e evitando duplicação nos arquivos `hybrid` de governança.
- Identificadores `ADR` padronizados em três dígitos (`ADR-001`) em `docs/governance/artifacts.md` e `docs/templates/adr.md`, mantendo retrocompatibilidade para quatro dígitos (`ADR-0001`) no `check-docs.sh`.
- `docs/governance/coding-standards.md`, `docs/governance/ui-standards.md` e `docs/quality/test-strategy.md` tornados agnósticos de linguagem e plataforma.
- Invocações documentadas de scripts padronizadas com `sh scripts/...` e nota para uso no Windows via Git Bash.
- `.github/workflows/ci.yml` atualizado para disparar `pull_request` também na branch de trabalho (`{{WORK_BRANCH}}`) e executar `scripts/sync-agent-adapters.sh --check` no CI.
- `scripts/verify.sh --staged` passa a executar `scripts/sync-agent-adapters.sh --check` quando `.agents/`, `.claude/` ou `.gemini/` têm alterações em stage.
- `scripts/check-docs.sh` endurecido para ignorar blocos de código e comentários HTML nos links, validar estrutura completa do cabeçalho YAML (`id`, `title`, `created`, `updated`, `status`, `superseded_by`), validar `docs/plans/active/` vs `completed/`, validar objetivos de `vision.md` (`## Objetivos` -> `## Métricas de sucesso` e `requirements.md`) e checar integridade referencial de `related:`, `superseded_by:` e da coluna `Especificações` (`requirements.md` e `rules.md`) contra artefatos e documentos consolidados.
- `SKILL.md` atualizado para descobrir fatos e entrevistar perfil + lacunas antes de rodar `scaffold.sh`.

### Notas de migração da 0.1.0 para a 0.2.0

1. Atualize a skill global (`npx skills update` ou `npx skills add ... -g`).
2. Rode `scaffold.sh --diff <destino> --mode orchestrated --safety --ui --plans archive` (ou ajuste as flags ao perfil desejado) para entrar no modo de adoção legado e revisar as diferenças.
3. Rode `scaffold.sh --upgrade <destino> ... --force-managed` para gerar `.agents/kit-manifest` e atualizar scripts, hooks, templates e skills (`managed`) sem sobrescrever customizações em arquivos `hybrid` e `owned`.
4. Resolva os conflitos `hybrid` restantes manualmente, finalize com `--upgrade ... --accept-conflicts` e migre quando aplicável no projeto destino:
   - consolide `docs/product/requirements/FR-*.md` / `NFR-*.md` em `docs/product/requirements.md` e `docs/product/rules/RULE-*.md` em `docs/product/rules.md` (ou mantenha os arquivos existentes temporariamente, pois `check-docs.sh` mantém retrocompatibilidade);
   - mova `docs/plans/roadmap.md` para `docs/product/roadmap.md` e separe planos em `docs/plans/active/` (`Draft`/`Active`) e `docs/plans/completed/` (`Done`/`Cancelled`);
   - atualize os links internos caso o projeto utilize `device-safety.md` em vez de `safety.md`.

## [0.1.0] - 2026-12-09

### Adicionado

- Versão inicial da skill `project-setup`, `scripts/scaffold.sh` (`--new`, `--into`) e template completo de governança, artefatos, papéis, skills, workflows, scripts e CI.
