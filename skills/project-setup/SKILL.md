---
name: project-setup
description: Implanta em um projeto novo ou existente a estrutura de governança, artefatos, papéis, skills e workflows para agentes de IA, e preenche os fatos do projeto. Use ao iniciar um projeto, ao padronizar um repositório que já existe, ou quando o usuário pedir "setup do projeto", "configurar governança", "criar AGENTS.md e docs" ou "padronizar o fluxo dos agentes".
---

# Configuração de projeto

Esta skill instala uma base de trabalho para agentes de IA: princípios, processo, catálogo de artefatos,
segurança, papéis, skills, workflows, templates, verificações e CI. A parte mecânica é feita pelo script
incluído; o seu trabalho é descobrir fatos, entrevistar o usuário e preencher o conteúdo.

## Regras

- Nunca commitar, nunca fazer push e nunca alterar a branch principal do destino.
- Não inventar fatos. O que não for descoberto no repositório nem confirmado pelo usuário fica marcado como
  pendência explícita no `docs/governance/project-profile.md`, com a pergunta que falta responder.
- Não perguntar o que o repositório já responde. Primeiro descubra, depois pergunte só o que restar.
- Fazer uma única rodada de perguntas, numeradas, cada uma com a resposta recomendada. O usuário pode aceitar
  todas de uma vez ou responder apenas as que discordar.
- Em repositório existente, nunca sobrescrever arquivos sem necessidade: usar `--into` sem `--force` e levar
  cada conflito ao usuário.
- O script copia a estrutura; não crie arquivos do template à mão e não copie a skill para dentro do projeto.

## Passo 1 - Identificar o destino e o modo

Pergunte o diretório de destino, caso não esteja claro.

- Diretório vazio ou ainda inexistente: modo `--new`. Se o usuário quiser repositório Git, acrescente
  `--git-init`.
- Repositório com conteúdo: modo `--into`. Antes, inspecione o que já existe e avise o que pode conflitar.

## Passo 2 - Copiar a estrutura

O script fica em `scripts/scaffold.sh` ao lado deste arquivo. Use o caminho absoluto do diretório desta skill.

```sh
sh <diretorio-da-skill>/scripts/scaffold.sh --new <destino> [--git-init]
sh <diretorio-da-skill>/scripts/scaffold.sh --into <destino> [--force] [--strict]
```

O script não copia a si mesmo nem a skill, sincroniza os adaptadores (`scripts/sync-agent-adapters.sh`), roda
`scripts/check-docs.sh` e informa quantos arquivos ainda têm placeholders. Leia a saída e resolva os conflitos
antes de continuar.

No Windows, execute com `sh` (Git Bash). Não use `cmd` nem o PowerShell para rodar o script.

## Passo 3 - Descobrir fatos no repositório

Leia apenas o necessário e registre de onde veio cada fato.

| Fato | Onde procurar |
|---|---|
| Nome, descrição e propósito | `README`, manifesto, descrição do repositório |
| Stack, linguagem e versões | manifesto (`Cargo.toml`, `package.json`, `pyproject.toml`, `go.mod`), arquivos de build |
| Plataformas | workflows de CI, empacotamento, pastas específicas de plataforma |
| Comandos de build, execução, formatação, lint e teste | manifesto, `Makefile`, `justfile`, CI, contribuição |
| Branch principal e de trabalho | `git branch -a`, `git remote show origin`, convenções do repositório |
| Licença | `LICENSE`, campo do manifesto |
| Interface | pastas de UI, dependências de UI, capturas no README |
| Domínio e riscos | README, documentação existente, issues |

Nunca deduza um comando: copie o que o repositório declara. Se não houver declaração, trate como pendência.

## Passo 4 - Entrevistar o usuário

Monte uma única rodada com as perguntas cujas respostas não estão no repositório. Use este formato:

```
1. <pergunta>?
   Recomendado: <resposta>
```

Cubra apenas os campos abaixo. Recomende com base no que foi descoberto, e não em suposição.

| Campo | Pergunta quando não descoberto |
|---|---|
| `{{PROJECT}}` | Nome do projeto |
| `{{PROJECT_SLUG}}` | Slug para URLs e nomes de pacote |
| `{{DESCRIPTION}}` | Uma frase sobre o que o projeto faz |
| `{{STACK}}` | Linguagens e frameworks principais |
| `{{PLATFORMS}}` | Onde roda (servidor, web, desktop, mobile, CLI) |
| `{{LICENSE}}` | Licença |
| `{{UI_LANGUAGE}}` | Idioma dos textos visíveis |
| `{{BUILD_CMD}}`, `{{RUN_CMD}}`, `{{FMT_CMD}}`, `{{LINT_CMD}}`, `{{TEST_CMD}}`, `{{SCOPED_TEST_CMD}}` | Comandos reais, quando não declarados |
| `{{MAIN_BRANCH}}`, `{{WORK_BRANCH}}` | Branches de publicação e de trabalho |
| `{{DOMAIN}}` | O que o produto faz em uma frase |
| `{{IRREVERSIBLE}}` | Operações que não podem ser desfeitas |
| `{{EXTERNAL_SYSTEMS}}` | Serviços, aparelhos e APIs externas |
| `{{USER_DATA}}` | Dados de usuário tratados |
| `{{FORBIDDEN_ENVIRONMENTS}}` | Ambientes onde teste nunca pode rodar |
| `{{HAS_UI}}`, `{{UI_TECH}}` | Se tem interface e com qual tecnologia |

Pare quando todos os campos tiverem resposta ou pendência registrada. Não insista em campos que não mudam o
resultado agora.

## Passo 5 - Preencher

Substitua os placeholders nos arquivos abaixo. Mantenha o texto em português e os identificadores em inglês.

- `docs/governance/project-profile.md`: todos os fatos do projeto. É a fonte única; os demais documentos
  consultam este arquivo.
- `README.md`: nome, descrição, stack, plataformas, licença e comandos.
- `AGENTS.md`, `CONTRIBUTING.md`, `SECURITY.md`, `CHANGELOG.md`, `docs/README.md`: apenas os placeholders
  indicados.
- `docs/governance/process.md` e `.agents/adapters/orca.md`: nomes das branches.
- `.github/workflows/ci.yml`: branches e o `TODO` de stack, que deve virar os passos reais de CI.
- `docs/product/vision.md` e `docs/architecture/overview.md`: preencha a partir das respostas e do
  repositório. Onde não houver informação, escreva o que falta saber em vez de inventar.

Crie `scripts/verify.conf` a partir de `scripts/verify.conf.example`, com `FMT_CMD`, `LINT_CMD`, `TEST_CMD`,
`SCOPED_TEST_CMD` e `CODE_PATHS` reais. Não deixe valor de exemplo nem marcador `<...>`.

Se o projeto não tiver interface, registre `HAS_UI` como negativo e `UI_TECH` como "não se aplica". O workflow
`ui-change` e o `docs/governance/ui-standards.md` permanecem disponíveis para quando a interface existir.

## Passo 6 - Validar

Execute, na raiz do destino:

```sh
sh scripts/check-docs.sh
sh scripts/sync-agent-adapters.sh --check
sh scripts/verify.sh
```

Se `verify.sh` falhar por causa do projeto (e não da configuração), registre o resultado e informe o usuário;
não mascare a falha nem altere comandos para passar.

Confirme que não restou placeholder:

```sh
grep -rn -E '\{\{[A-Z_][A-Z0-9_]*\}\}' . --exclude-dir=.git --exclude-dir=.claude
```

O resultado deve ser vazio. Se algum placeholder for intencional, ele não deveria existir: substitua por
texto real ou por pendência explícita.

## Passo 7 - Entregar

Resuma:

- o que foi descoberto no repositório e o que veio do usuário;
- o que foi copiado, criado e o que conflitou;
- as pendências, cada uma com a pergunta que falta;
- o resultado de `check-docs`, `sync --check` e `verify`;
- os próximos passos (primeira especificação, primeiro ADR), sem commitar por conta própria.

Nunca faça commit, push ou merge. Se o usuário pedir, siga o processo do projeto destino.
