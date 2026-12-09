# Guia de contribuição — {{PROJECT}}

A fonte oficial de verdade está em [`docs/README.md`](docs/README.md), que reúne princípios, processo, arquitetura,
especificações, planos e estratégia de testes para pessoas e agentes de IA.

## Antes de propor mudanças

Leia os [princípios](docs/governance/principles.md), o [processo](docs/governance/process.md) e a
[política de segurança](docs/governance/safety.md). Em resumo:

1. **Operação irreversível tem gate:** nenhuma ação que não pode ser desfeita com segurança acontece sem pergunta
   técnica, aviso, cópia/rollback e liberação do mantenedor.
2. **Mudança visual tem design aprovado antes do código.**
3. **Comportamento novo começa pela especificação.**
4. **Toda entrega é revisada por um contribuidor diferente do autor.**
5. **A documentação afetada é atualizada no mesmo trabalho.**

## Ambiente de desenvolvimento

Stack e comandos estão no [perfil do projeto](docs/governance/project-profile.md). O resumo:

```sh
{{BUILD_CMD}}
scripts/verify.sh
```

Ative o hook uma vez por clone:

```sh
git config core.hooksPath .githooks
```

## Estrutura do repositório

```text
docs/        Documentação oficial (governança, produto, arquitetura, specs, planos, qualidade)
.agents/     Contratos de papéis, skills e workflows para agentes de IA
scripts/     Verificação, checagem da documentação e sincronização de adaptadores
```

## Verificações obrigatórias

`scripts/verify.sh` executa formatação, lint e testes. Modos:

- `scripts/verify.sh`: verificação completa, antes de integrar;
- `scripts/verify.sh -- <argumentos>`: formatação, lint e testes focados;
- `scripts/verify.sh --staged`: formatação e lint, usado pelo hook.

Os comandos exatos vêm de `scripts/verify.conf`, criado a partir de `scripts/verify.conf.example`. Nunca contorne o
hook com `--no-verify`; corrija a falha ou relate.

## Branches e commits

| Branch | Uso |
|---|---|
| `{{WORK_BRANCH}}` | Trabalho do dia a dia |
| `{{MAIN_BRANCH}}` | Somente versões publicadas |

Commits seguem [Conventional Commits](https://www.conventionalcommits.org/pt-br/v1.0.0/), com descrição em
português e sem emoji:

```
<tipo>(<escopo opcional>): <descrição no imperativo ou no presente>

<corpo opcional>

Refs: <IDs relacionados, quando houver>
```

Tipos usados: `feat`, `fix`, `docs`, `refactor`, `test`, `perf`, `build`, `chore`.

## Revisão

Pull requests têm como destino a branch de trabalho, nunca a `{{MAIN_BRANCH}}`. O template de PR traz o checklist de validação.
Uma entrega só é integrada depois de revisão por um contribuidor diferente do autor.
