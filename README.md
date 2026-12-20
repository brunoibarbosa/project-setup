# project-setup

Uma skill para agentes de IA que implanta e evolui, em qualquer projeto, uma base de trabalho verificável:
governança enxuta, especificações, decisões arquiteturais, planos opcionais, skills reutilizáveis, verificações,
hooks e CI. Depois preenche os fatos do projeto com o que descobre no repositório e com o que o usuário confirma.

A parte mecânica é feita pelo script [`scaffold.sh`](skills/project-setup/scripts/scaffold.sh). A IA só descobre,
entrevista em uma única rodada, preenche e valida. Não há dependência de stack.

## Perfis configuráveis

Ao configurar ou atualizar um projeto, escolha as opções adequadas ao contexto:

| Opção | Valores | Padrão | Efeito |
|---|---|---|---|
| `--mode` | `lean` \| `orchestrated` | `lean` | `lean`: apenas agentes de código e skills core; `orchestrated`: adiciona papéis, workflows, templates de despacho e adaptadores (Orca/genérico) |
| `--safety` / `--no-safety` | ativo \| desativado | `--no-safety` | Ativa política rígida de operações irreversíveis (`safety.md`), gate real e skill `investigation`; o relatório `VAL` existe em todos os perfis |
| `--ui` / `--no-ui` | ativo \| desativado | `--ui` | Instala padrões de interface (`ui-standards.md`), skill `ui-design` (e `designer`/`ui-change` quando `orchestrated`) |
| `--plans` | `archive` \| `ephemeral` \| `external` | `external` | `external`: planos fora do repo; `ephemeral`: `docs/plans/` removido ao integrar; `archive`: `docs/plans/active/` -> `completed/` |
| `--adapters` | `none` \| `claude` \| `gemini` \| `claude,gemini` | `none` | `none`: apenas `AGENTS.md` e `.agents/skills/`; `claude` e/ou `gemini` geram `CLAUDE.md`/`.claude/skills/` e `GEMINI.md`/`.gemini/skills/` |

É possível **alternar entre `lean` e `orchestrated`** (ou ligar/desligar `--safety`, `--ui`, `--adapters` e mudar `--plans`)
a qualquer momento via `--diff` e `--upgrade`.

## O que é instalado

| Área | Conteúdo |
|---|---|
| Governança | princípios, processo enxuto com 3 trilhas (Completa, Curta, Mínima), catálogo de artefatos, padrões de código, perfil do projeto (+ `safety.md` e `ui-standards.md` opcionais) |
| Produto e arquitetura | `vision.md`, `requirements.md` (`FR`/`NFR` consolidados), `rules.md` (`RULE` consolidado), `roadmap.md`, `overview.md`, `ADR`, `SPEC`, `RES`, `VAL` (+ `PLAN` opcional) |
| Agentes | base com `.agents/skills/` (`spec-writing`, `architecture-decision`, `implementation`, `testing`, `review`) e sincronização opcional para `.claude/skills/` e `.gemini/skills/`; camada multi-agente opcional em `.agents/` |
| Verificações e GitHub | `scripts/verify.sh` (completo, focado e `--staged` com docs + adaptadores), `scripts/check-docs.sh` (links, cabeçalho YAML, status, referências, avisos de pasta e de SPEC e modo `--release`), `.githooks/pre-commit`, CI (`push` na branch de trabalho/tags e `pull_request` nas branches de trabalho e principal), templates de issue (`config.yml`, bug, feature), template de PR e `dependabot.yml` |

## Instalação e atualização da skill

Requer Node.js 22.20 ou superior para instalar via `npx`.

```sh
npx skills add brunoibarbosa/project-setup --skill project-setup -g
```

O `-g` instala a skill globalmente, fora do projeto, evitando versionar a ferramenta de setup dentro do repositório
configurado.

### Reinstalar / atualizar a skill global ou local

Para atualizar a skill após novas versões publicadas no repositório:

```sh
npx skills update
```

Ou reinstalar explicitamente (globalmente com `-g`, ou em um único projeto omitindo `-g`):

```sh
npx skills add brunoibarbosa/project-setup --skill project-setup -g
```

Para testar alterações locais deste repositório antes de publicar na `main`, aponte para o diretório local do clone:

```sh
npx skills add /caminho/para/o/clone --skill project-setup -g
```

## Uso via skill

Peça a configuração ou atualização em linguagem natural:

```
Configure este projeto com a skill project-setup
```

Ou invoque pelo nome, se a sua ferramenta suportar:

```
/project-setup
```

## Uso direto do script (`scaffold.sh`)

```sh
# Projeto novo
sh skills/project-setup/scripts/scaffold.sh --new ../meu-projeto --mode lean --no-safety --ui --plans external --adapters none --git-init

# Repositório existente sem kit
sh skills/project-setup/scripts/scaffold.sh --into ../repositorio-existente --mode orchestrated --safety --ui --plans archive --adapters claude

# Inspecionar diferenças antes de atualizar ou trocar perfil
sh skills/project-setup/scripts/scaffold.sh --diff ../meu-projeto --mode orchestrated

# Atualizar preservando customizações locais (use --prune para remover obsoletos intocados,
# --force-managed para atualizar managed em migração v0.1, --accept-conflicts após merge manual)
sh skills/project-setup/scripts/scaffold.sh --upgrade ../meu-projeto --mode orchestrated --prune
```

O script registra em `.agents/kit-manifest` a versão instalada (`VERSION`), as opções do perfil e o hash de cada
arquivo gerado, classificando em:

- `managed`: scripts, hooks, templates e skills — atualizados automaticamente se não editados localmente (ou com `--force-managed`);
- `hybrid`: governança e CI — atualizados se intocados ou preservados se o kit não mudou; conflitos persistem no manifesto até merge manual (`--accept-conflicts`, que também encerra o rastreamento de obsoletos modificados mantidos no projeto) ou `--force`;
- `owned`: `README.md`, `CHANGELOG.md`, `project-profile.md`, docs de produto e visão da arquitetura — atualizados se ainda intocados pelo projeto e sempre preservados após edição local.

Projetos criados antes da `0.2.0` (sem `.agents/kit-manifest`) entram automaticamente em **modo de
adoção legado** no `--diff` e `--upgrade`, preservando arquivos existentes e reportando diferenças para revisão
assistida. Veja o guia de migração em [`CHANGELOG.md`](CHANGELOG.md).

## Estrutura do repositório

```text
CHANGELOG.md                      histórico de versões e notas de migração
scripts/test-kit.sh               suíte automatizada de testes das combinações do kit
skills/project-setup/
  VERSION                         versão empacotada com a skill
  SKILL.md                        instruções da skill
  scripts/scaffold.sh             instalador, inspetor (--diff) e atualizador (--upgrade)
  assets/
    manifest.tsv                  catálogo de camadas e propriedade dos arquivos
    base/                         arquivos instalados em todos os perfis
    modules/                      módulos opcionais (plans, ui, safety, orchestration, orchestration-ui, adapter-claude, adapter-gemini)
```

## Verificação do kit

Execute a suíte de testes do próprio repositório (exige `sh` / Git Bash e `git`):

```sh
sh scripts/test-kit.sh
```

## Fluxo deste repositório

O kit usa só a branch `main`: cada mudança chega por pull request de uma branch de tópico, com a suíte
`sh scripts/test-kit.sh` verde no CI e entrada no `CHANGELOG.md`. Toda mudança de comportamento atualiza
`skills/project-setup/VERSION`, e o topo do `CHANGELOG.md` acompanha essa versão (conferido pela suíte). As versões
são publicadas como tags `vX.Y.Z`.

## Licença

[MIT](LICENSE).
