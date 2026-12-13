<div align="center">
  <h1>{{PROJECT}}</h1>
  <p>{{DESCRIPTION}}</p>
</div>

## O que é

<!-- Expanda aqui o contexto, o problema resolvido e os casos de uso além do subtítulo acima. -->

## Stack e requisitos

{{STACK}}

Plataformas: {{PLATFORMS}}.

## Como começar

```sh
{{BUILD_CMD}}
{{RUN_CMD}}
```

## Verificações

O projeto usa um único ponto de verificação (no Windows, execute os comandos `sh` via Git Bash):

```sh
sh scripts/verify.sh
```

Antes de cada commit que toca código, formatação e lint rodam pelo hook versionado. Ative-o uma vez por clone:

```sh
git config core.hooksPath .githooks
```

`sh scripts/verify.sh -- <argumentos>` roda as verificações rápidas e um teste focado; `sh scripts/verify.sh --staged`
é o modo usado pelo hook.

## Documentação

- [`docs/`](docs/README.md): fonte oficial de verdade — princípios, processo, produto, arquitetura, especificações e
  qualidade.
- [`.agents/`](.agents/README.md): skills, convenções e regras operacionais para agentes de IA.

## Contribuição

Leia [`CONTRIBUTING.md`](CONTRIBUTING.md) e [`SECURITY.md`](SECURITY.md) antes de propor mudanças.

## Licença

{{LICENSE}}
