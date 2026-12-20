# Perfil do projeto

<!-- Preenchido na configuração inicial pela skill project-setup. Os demais documentos consultam este arquivo em vez de
repetir fatos do projeto. Substitua todos os placeholders {{...}}. -->

## Identidade

| Campo | Valor |
|---|---|
| Nome | {{PROJECT}} |
| Slug | {{PROJECT_SLUG}} |
| Descrição | {{DESCRIPTION}} |
| Stack | {{STACK}} |
| Plataformas | {{PLATFORMS}} |
| Licença | {{LICENSE}} |
| Repositório | {{REPO_URL}} |
<!-- kit:if ui -->
| Idioma dos textos visíveis | {{UI_LANGUAGE}} |
<!-- kit:endif -->

## Comandos

| Uso | Comando |
|---|---|
| Build | `{{BUILD_CMD}}` |
| Execução local | `{{RUN_CMD}}` |
| Formatação | `{{FMT_CMD}}` |
| Lint | `{{LINT_CMD}}` |
| Testes | `{{TEST_CMD}}` |
| Teste focado | `{{SCOPED_TEST_CMD}}` |
| Aviso de terceiros | `{{NOTICES_CMD}}` |
| Verificação completa | `sh scripts/verify.sh` |

## Branches

| Branch | Uso |
|---|---|
| `{{MAIN_BRANCH}}` | Versões publicadas |
| `{{WORK_BRANCH}}` | Trabalho do dia a dia |

Estratégia de merge da release: `{{RELEASE_MERGE}}` (`merge` ou `squash`, conforme
[process.md](process.md#versões)).

## Domínio e riscos

- **O que o produto faz:** {{DOMAIN}}
- **Sistemas externos:** {{EXTERNAL_SYSTEMS}}
- **Dados do usuário:** {{USER_DATA}}
<!-- kit:if safety -->
- **Operações irreversíveis:** {{IRREVERSIBLE}}
- **Ambientes que nunca podem ser tocados por teste:** {{FORBIDDEN_ENVIRONMENTS}}
<!-- kit:endif -->

<!-- kit:if ui -->
## Interface

- **Tem interface?** Sim
- **Tecnologia:** {{UI_TECH}}
- **Design aprovado em:** seção **Interface** da especificação correspondente.
<!-- kit:endif -->

## Perfil do kit

O perfil ativo do kit (`KIT_MODE`, `KIT_SAFETY`, `KIT_UI`, `KIT_PLANS`, `KIT_ADAPTERS`) fica registrado em
`.agents/kit-manifest` e é atualizado por `scaffold.sh`.

## Adaptadores

| Ferramenta | Instruções | Skills |
|---|---|---|
| Codex | `AGENTS.md` | `.agents/skills/` |
| OpenCode | `AGENTS.md` | `.agents/skills/` |
| Antigravity CLI | `AGENTS.md` | `.agents/skills/` |
<!-- kit:if adapter_claude -->
| Claude Code | `CLAUDE.md` | `.claude/skills/` |
<!-- kit:endif -->
<!-- kit:if adapter_gemini -->
| Gemini CLI | `GEMINI.md` | `.gemini/skills/` |
<!-- kit:endif -->

<!-- Outras ferramentas: acrescente uma linha por ferramenta, com o arquivo de instruções e a pasta de skills. -->
