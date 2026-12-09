# project-setup

Uma skill para agentes de IA que instala, em qualquer projeto, uma base de trabalho verificável: princípios,
processo, catálogo de artefatos, política de segurança, papéis, skills, workflows, templates, verificações e CI.
Depois preenche os fatos do projeto com o que descobre no repositório e com o que o usuário confirma.

A parte mecânica é feita por um script (`scaffold.sh`). A IA só entrevista, preenche e valida. Não há
dependência de stack: o mesmo template serve para Rust, Node, Python, Go ou qualquer outra linguagem.

## O que é instalado

| Área | Conteúdo |
|---|---|
| Governança | princípios, processo por fases, trilhas, gates, DoR/DoD, catálogo de artefatos, segurança, padrões de código e de UI |
| Perfil do projeto | um único arquivo com stack, comandos, branches, riscos de domínio, dados e interface |
| Artefatos | visão, requisitos funcionais e não funcionais, regras de negócio, ADR, especificação, plano, pesquisa e validação |
| Agentes | seis papéis, onze skills e seis workflows, com templates de pedido, entrega, revisão e retrospectiva |
| Verificações | `scripts/verify.sh` (completo, focado e staged), hook de pre-commit e `scripts/check-docs.sh` |
| CI | workflow de formatação, lint, testes e checagem de documentação |

## Instalação

Requer Node.js 22.20 ou superior para instalar via `npx`.

```sh
npx skills add brunoibarbosa/project-setup --skill project-setup -g
```

O `-g` instala a skill globalmente, fora do projeto. Assim ela não vira parte do repositório configurado: é uma
ferramenta de setup, não um arquivo do projeto.

## Uso

Peça a configuração em linguagem natural:

```
Configure este projeto com a skill project-setup
```

Ou invoque a skill pelo nome, se a sua ferramenta suportar:

```
/project-setup
```

O agente vai:

1. identificar o destino e escolher entre projeto novo (`--new`) e repositório existente (`--into`);
2. copiar a estrutura com o script, sem sobrescrever trabalho existente;
3. descobrir no repositório tudo o que for fato (stack, comandos, branches, licença, interface);
4. fazer uma única rodada de perguntas sobre o que faltar, cada uma com resposta recomendada;
5. preencher o perfil do projeto, a visão e a arquitetura, e criar `scripts/verify.conf`;
6. validar com `check-docs`, `sync-agent-adapters --check` e `verify.sh`;
7. listar as pendências e os próximos passos, sem commitar.

Em repositório existente, conflitos são relatados e levados ao usuário. Nada é sobreescrito sem confirmação, e a
branch principal nunca é tocada.

## Uso sem a skill

O script também funciona sozinho:

```sh
sh skills/project-setup/scripts/scaffold.sh --new ../meu-projeto --git-init
sh skills/project-setup/scripts/scaffold.sh --into ../repositorio-existente
```

Opções:

| Opção | Efeito |
|---|---|
| `--new <dir>` | cria a estrutura em um diretório ausente ou vazio |
| `--into <dir>` | aplica a estrutura em um diretório existente, sem sobrescrever |
| `--force` | sobrescreve arquivos com conteúdo diferente |
| `--strict` | falha quando houver conflito |
| `--git-init` | inicializa um repositório Git no destino |
| `--no-hook` | não configura `core.hooksPath` |

O script não copia a si mesmo, não copia a skill e não faz commit. No Windows, execute com `sh` (Git Bash).

## Estrutura do repositório

```
skills/project-setup/
  SKILL.md              instruções da skill
  scripts/scaffold.sh   cópia da estrutura
  assets/template/      projeto gerado, com placeholders {{...}}
```

O template também tem placeholders: são preenchidos pela skill. O projeto gerado não conterá a skill nem este
README.

## Requisitos

- `sh` para os scripts. No Windows, Git Bash.
- `git` quando o destino for um repositório ou quando usar `--git-init`.

## Licença

[MIT](LICENSE).
