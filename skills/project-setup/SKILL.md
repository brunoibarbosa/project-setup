---
name: project-setup
description: Implanta ou atualiza em um projeto novo ou existente a estrutura de governança, artefatos, skills, verificações e CI para agentes de IA, com perfil configurável (lean ou multi-agente, segurança de domínio sensível, UI e política de planos), e preenche os fatos do projeto. Use ao iniciar um projeto, ao padronizar um repositório existente, ao atualizar a versão do kit ou ao alternar entre modo lean e multi-agente.
---

# Configuração de projeto

Esta skill instala ou atualiza uma base de trabalho verificável para agentes de IA. A parte mecânica é feita por
`scripts/scaffold.sh`; o seu trabalho é descobrir fatos, confirmar o perfil e os dados faltantes em uma única
rodada, rodar o script, preencher os fatos e validar.

## Regras

- Nunca commitar, nunca fazer push e nunca alterar a branch principal do destino.
- Não inventar fatos. O que não for descoberto no repositório nem confirmado pelo usuário fica marcado como
  pendência explícita no `docs/governance/project-profile.md`, com a pergunta que falta responder.
- Não perguntar o que o repositório já responde. Primeiro descubra, depois pergunte só o que restar.
- Fazer uma única rodada de perguntas, numeradas, cada uma com a resposta recomendada. O usuário pode aceitar
  todas de uma vez ou responder apenas às que discordar.
- Em repositório existente ou atualização, nunca sobrescrever customizações locais sem necessidade: usar `--into` ou
  `--diff` + `--upgrade` sem `--force` e levar cada conflito ao usuário.
- O script copia e renderiza a estrutura; não crie arquivos do template à mão e não copie a skill para dentro do
  projeto.

## Passo 1 - Identificar o destino, a operação e descobrir fatos

Pergunte o diretório de destino, caso não esteja claro. Identifique a operação:

- Diretório vazio ou ainda inexistente: `--new` (acrescente `--git-init` se o usuário quiser inicializar Git).
- Repositório existente sem estrutura do kit: `--into`. Antes, inspecione o que já existe e avise o que pode conflitar.
  Inventarie também documentos de padrões, processo, arquitetura e testes com qualquer nome (por exemplo,
  `engineering-standards.md`, `CONVENTIONS.md`, `docs/testing.md`): eles serão fundidos nos documentos do kit no
  Passo 4, para que cada fato tenha uma única fonte.
- Repositório já configurado (com `.agents/kit-manifest` ou kit legado da v0.1 sem manifesto): atualização ou troca
  de perfil com `--diff` seguido de `--upgrade`.

Leia apenas o necessário no repositório e registre de onde veio cada fato:

| Fato | Onde procurar |
|---|---|
| Nome, descrição e propósito | `README`, manifesto, descrição do repositório |
| Stack, linguagem e versões | manifesto (`Cargo.toml`, `package.json`, `pyproject.toml`, `go.mod`), arquivos de build |
| Plataformas | workflows de CI, empacotamento, pastas específicas de plataforma |
| Repositório remoto (`REPO_URL`) | `git remote get-url origin` |
| Comandos de build, execução, formatação, lint e teste | manifesto, `Makefile`, `justfile`, CI, contribuição |
| Branch principal e de trabalho | `git branch -a`, `git remote show origin`, convenções do repositório |
| Licença | `LICENSE`, campo do manifesto |
| Interface (`ui`) | pastas de UI, dependências de UI, capturas no README |
| Domínio sensível (`safety`) | hardware/firmware, escrita irreversível em produção/terceiros, docs existentes |
| Perfil do kit existente | `.agents/kit-manifest` (ou presença de `.agents/roles/`, `safety.md`/`device-safety.md`, `ui-standards.md`, `CLAUDE.md`, `GEMINI.md`) |

Nunca deduza um comando: copie o que o repositório declara. Se não houver declaração, trate como pendência.

Ao preencher o perfil, confira que nada nele contradiz `docs/governance/process.md`: estratégia de merge, nomes de
branches e regras de pull request ficam nos campos próprios, não em texto livre.

## Passo 2 - Entrevistar o usuário (uma única rodada)

Monte uma única rodada numerada com:
1. as opções de perfil do kit que ainda não estejam definidas pelo usuário (ou pelo manifesto atual, em upgrades sem troca de modo);
2. apenas os placeholders aplicáveis ao perfil escolhido cujas respostas não foram encontradas no repositório;
3. em `--into`, a proposta de fusão de cada documento de padrões ou processo pré-existente (para onde vai cada parte
   e o que é descartado por estar desatualizado ou não verificado).

Use este formato:

```
1. <pergunta>?
   Recomendado: <resposta>
```

### Opções de perfil do kit

| Opção | Escolhas | Quando recomendar |
|---|---|---|
| `--mode` | `lean` / `orchestrated` | `lean` para uso direto com agentes de código (sem papéis nem templates de despacho); `orchestrated` quando houver coordenação multi-agente (ex.: Orca) |
| `--safety` / `--no-safety` | ativo / desativado | `--safety` apenas se o produto tocar hardware, firmware, produção crítica ou operações irreversíveis de alto risco; `--no-safety` nos demais casos |
| `--ui` / `--no-ui` | ativo / desativado | Conforme o que foi descoberto no repositório (pastas/dependências de interface) |
| `--plans` | `archive` / `ephemeral` / `external` | `external` como padrão (planejamento fora do repo); `ephemeral` para `PLAN` temporário em `docs/plans/` removido ao integrar; `archive` para `docs/plans/active/` -> `completed/` (se `--mode orchestrated`, recomende `archive` ou `ephemeral`) |
| `--adapters` | `none` / `claude` / `gemini` / `claude,gemini` | `none` como padrão (apenas `AGENTS.md` e `.agents/skills/`); acrescente `claude` e/ou `gemini` se o time usar Claude Code ou Gemini CLI |

### Campos do projeto (somente os não descobertos)

| Campo | Condição | Pergunta quando não descoberto |
|---|---|---|
| `{{PROJECT}}` | Sempre | Nome do projeto |
| `{{PROJECT_SLUG}}` | Sempre | Slug para URLs e nomes de pacote |
| `{{DESCRIPTION}}` | Sempre | Uma frase sobre o que o projeto faz |
| `{{STACK}}` | Sempre | Linguagens e frameworks principais |
| `{{PLATFORMS}}` | Sempre | Onde roda (servidor, web, desktop, mobile, CLI) |
| `{{LICENSE}}` | Sempre | Licença |
| `{{REPO_URL}}` | Sempre | URL do repositório no GitHub (ou "ainda sem remoto") |
| `{{BUILD_CMD}}`, `{{RUN_CMD}}`, `{{FMT_CMD}}`, `{{LINT_CMD}}`, `{{TEST_CMD}}`, `{{SCOPED_TEST_CMD}}` | Sempre | Comandos reais, quando não declarados |
| `{{MAIN_BRANCH}}`, `{{WORK_BRANCH}}` | Sempre | Branches de publicação e de trabalho |
| `{{RELEASE_MERGE}}` | Sempre | Estratégia de merge da release: `merge` (recomendado, sem squash) ou `squash` (exige merge de volta depois da tag) |
| `{{NOTICES_CMD}}` | Sempre | Comando que gera `THIRD_PARTY_NOTICES.md` a partir das dependências de produção (ex.: `go-licenses report ./...`, `npx license-checker --production`, `cargo about generate`, `pip-licenses`); sem ferramenta definida, pendência explícita |
| `{{DOMAIN}}`, `{{EXTERNAL_SYSTEMS}}`, `{{USER_DATA}}` | Sempre | O que o produto faz, integrações externas e dados de usuário tratados |
| `{{IRREVERSIBLE}}`, `{{FORBIDDEN_ENVIRONMENTS}}` | Só `--safety` | Operações irreversíveis e ambientes onde teste nunca pode rodar |
| `{{UI_LANGUAGE}}`, `{{UI_TECH}}` | Só `--ui` | Idioma dos textos visíveis e tecnologia da interface |

## Passo 3 - Executar `scaffold.sh`

O script fica em `scripts/scaffold.sh` ao lado deste arquivo. Use o caminho absoluto do diretório desta skill.
No Windows, execute com `sh` (Git Bash). Não use `cmd` nem o PowerShell para rodar o script.

Para instalação nova ou em repositório sem kit:

```sh
sh <diretorio-da-skill>/scripts/scaffold.sh --new <destino> --mode <lean|orchestrated> [--safety|--no-safety] [--ui|--no-ui] --plans <archive|ephemeral|external> --adapters <none|claude|gemini|claude,gemini> [--git-init]
sh <diretorio-da-skill>/scripts/scaffold.sh --into <destino> --mode <lean|orchestrated> [--safety|--no-safety] [--ui|--no-ui] --plans <archive|ephemeral|external> --adapters <none|claude|gemini|claude,gemini> [--force] [--strict]
```

Para atualizar a versão do kit ou alternar opções do perfil (`lean <-> orchestrated`, ligar/desligar `--safety` ou `--ui`, mudar `--plans` ou `--adapters`):

1. Rode primeiro `--diff` (somente leitura) com os overrides desejados e apresente o resumo ao usuário:

```sh
sh <diretorio-da-skill>/scripts/scaffold.sh --diff <destino> [--mode ...] [--safety|--no-safety] [--ui|--no-ui] [--plans ...] [--adapters ...]
```

2. Com a aprovação do usuário, rode `--upgrade` (acrescente `--prune` para remover arquivos obsoletos não modificados, `--force-managed` em migrações v0.1 ou para sobrescrever apenas `managed`, e `--accept-conflicts` após resolver merges manuais em `hybrid`):

```sh
sh <diretorio-da-skill>/scripts/scaffold.sh --upgrade <destino> [--mode ...] [--safety|--no-safety] [--ui|--no-ui] [--plans ...] [--adapters ...] [--prune] [--force-managed] [--accept-conflicts]
```

3. Trate conflitos relatados (`hybrid` alterados dos dois lados ou arquivos obsoletos modificados localmente) em conjunto com o usuário, sem usar `--force` cegamente. Após concluir o merge manual de `hybrid` (ou decidir manter um arquivo obsoleto modificado como arquivo próprio do projeto), rode `--upgrade ... --accept-conflicts` para atualizar os hashes e encerrar o rastreamento desses obsoletos no `.agents/kit-manifest`.
4. Conflito em arquivo `managed` de `.agents/` costuma vir de lição de retrospectiva aplicada no projeto. Mostre ao
   usuário a diferença local e a nova versão do kit. Se a versão nova já cobre a lição, atualize com
   `--upgrade --force-managed` (ou desfaça a edição local) antes de qualquer `--accept-conflicts`, que mantém a cópia
   local; use `--accept-conflicts` só se a lição ainda valer e não estiver coberta, e sugira levá-la ao repositório
   do kit.
5. Em upgrades que alteram `--ui` ou `--adapters`, revise `docs/governance/project-profile.md` (seções `## Identidade`, `## Interface` e `## Adaptadores`), pois arquivos `owned` já preenchidos são preservados pelo script.
6. Em upgrade de 0.2.x para 0.3.x, siga também as notas de migração do `CHANGELOG.md` do kit: acrescentar ao perfil
   (arquivo `owned`, preservado) as linhas de estratégia de merge da release e de comando do aviso de terceiros,
   revisar especificações `Approved` já entregues e propor `Implemented` com evidências.
7. Em migração de projeto legado v0.1 (sem `.agents/kit-manifest`): use `--upgrade ... --force-managed` para atualizar scripts/templates/skills `managed`, e ajude o usuário a migrar `FR-xxx`/`NFR-xxx`/`RULE-xxx` individuais para `docs/product/requirements.md` e `rules.md`, mover `docs/plans/roadmap.md` para `docs/product/roadmap.md`, organizar `PLAN-*` em `docs/plans/active/` ou `completed/`, consolidar `device-safety.md` (se houver) e remover templates legados após confirmar.

## Passo 4 - Preencher

Substitua os placeholders apenas nos arquivos aplicáveis abaixo (os arquivos `hybrid` de governança já apontam para o
perfil sem duplicar fatos). Mantenha o texto em português e os identificadores em inglês:

- `docs/governance/project-profile.md`: fonte única dos fatos do projeto (identidade, comandos, branches, domínio/riscos, UI e adaptadores).
- `README.md`: apresentação pública, stack, plataformas, comandos de início e licença.
- `.github/workflows/ci.yml`: branches (`{{WORK_BRANCH}}`, `{{MAIN_BRANCH}}`) e o `# TODO` de stack convertido nos passos reais de CI.
- `.github/ISSUE_TEMPLATE/config.yml`: preencha `{{REPO_URL}}` ou, se o projeto ainda não tiver remoto no GitHub, remova o bloco `contact_links` mantendo `blank_issues_enabled: false`.
- `.github/dependabot.yml`: descomente e ajuste o ecossistema da stack quando aplicável.
- `docs/product/vision.md` e `docs/architecture/overview.md`: preencha com o que foi descoberto/confirmado e registre explicitamente o que faltar saber, sem inventar.
- `docs/quality/test-strategy.md`: preencha a tabela "Camadas deste projeto" com as camadas reais, o comando de cada
  uma, o ambiente necessário, o tempo esperado e o que roda no CI. Camadas lentas ou de integração que estourariam o
  job único do CI ganham job próprio em `.github/workflows/ci.yml`, com `timeout-minutes` e limite explícito no
  comando.
- `docs/governance/coding-standards.md`: registre na seção "Regras da stack" as regras próprias da stack que o
  repositório já segue ou que o usuário confirmou.
- Em `--into`, funda os documentos de padrões e processo pré-existentes aprovados no Passo 2: cada fato verificado vai
  para o documento do kit correspondente (`coding-standards.md`, `test-strategy.md`, perfil ou `overview.md`), o que
  não for verificável fica como pendência, e o documento antigo é removido depois da confirmação do usuário, com os
  links atualizados. Um documento paralelo de padrões não fica no repositório.
- Crie `scripts/verify.conf` a partir de `scripts/verify.conf.example`, com `FMT_CMD`, `LINT_CMD`, `TEST_CMD`, `SCOPED_TEST_CMD` e `CODE_PATHS` reais (sem valores de exemplo).

Em upgrades de projetos já preenchidos, preserve as seções preenchidas e substitua apenas novos placeholders surgidos em arquivos atualizados.

## Passo 5 - Validar

Execute na raiz do destino:

```sh
sh scripts/check-docs.sh
sh scripts/sync-agent-adapters.sh --check
sh scripts/verify.sh
```

Se `verify.sh` falhar por causa do projeto (e não da configuração), registre o resultado e informe o usuário;
não mascare a falha nem altere comandos para passar.

Confirme que não restaram placeholders nem diretivas condicionais não resolvidas:

```sh
grep -rn -E '\{\{[A-Z_][A-Z0-9_]*\}\}' . --exclude-dir=.git --exclude-dir=.claude --exclude-dir=.gemini
grep -rn -E 'kit:(if|else|endif)' . --exclude-dir=.git --exclude-dir=.claude --exclude-dir=.gemini
```

Ambos os comandos devem retornar vazio.

## Passo 6 - Entregar

Resuma:

- o perfil aplicado (`mode`, `safety`, `ui`, `plans`, `adapters`) e os fatos descobertos vs. confirmados pelo usuário;
- o que foi criado, atualizado, preservado, removido ou conflitou;
- as pendências, cada uma com a pergunta que falta;
- o resultado de `check-docs.sh`, `sync-agent-adapters.sh --check` e `verify.sh`;
- os próximos passos (primeira especificação, primeiro ADR), sem commitar por conta própria.

Nunca faça commit, push ou merge. Se o usuário pedir, siga o processo do projeto destino.
