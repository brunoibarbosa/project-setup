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
| Idioma dos textos visíveis | {{UI_LANGUAGE}} |

## Comandos

| Uso | Comando |
|---|---|
| Build | `{{BUILD_CMD}}` |
| Execução local | `{{RUN_CMD}}` |
| Formatação | `{{FMT_CMD}}` |
| Lint | `{{LINT_CMD}}` |
| Testes | `{{TEST_CMD}}` |
| Teste focado | `{{SCOPED_TEST_CMD}}` |
| Verificação completa | `scripts/verify.sh` |

## Branches

| Branch | Uso |
|---|---|
| `{{MAIN_BRANCH}}` | Versões publicadas |
| `{{WORK_BRANCH}}` | Trabalho do dia a dia |

## Domínio e riscos

- **O que o produto faz:** {{DOMAIN}}
- **Operações irreversíveis:** {{IRREVERSIBLE}}
- **Sistemas externos:** {{EXTERNAL_SYSTEMS}}
- **Dados do usuário:** {{USER_DATA}}
- **Ambientes que nunca podem ser tocados por teste:** {{FORBIDDEN_ENVIRONMENTS}}

## Interface

- **Tem interface?** {{HAS_UI}}
- **Tecnologia:** {{UI_TECH}}
- **Design aprovado em:** seção **Interface** da especificação correspondente.

## Adaptadores

| Ferramenta | Instruções | Skills |
|---|---|---|
| Codex | `AGENTS.md` | `.agents/skills/` |
| OpenCode | `AGENTS.md` | `.agents/skills/` |
| Antigravity CLI | `AGENTS.md` | `.agents/skills/` |
| Claude Code | `CLAUDE.md` | `.claude/skills/` |

<!-- Outras ferramentas: acrescente uma linha por ferramenta, com o arquivo de instruções e a pasta de skills. -->
