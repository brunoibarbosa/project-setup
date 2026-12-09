<div align="center">
  <h1>{{PROJECT}}</h1>
  <p>{{DESCRIPTION}}</p>
</div>

## O que é

{{DESCRIPTION}}

## Stack e requisitos

{{STACK}}

Plataformas: {{PLATFORMS}}. Licença: {{LICENSE}}.

## Como começar

```sh
{{BUILD_CMD}}
{{RUN_CMD}}
```

## Verificações

O projeto usa um único ponto de verificação:

```sh
scripts/verify.sh
```

Antes de cada commit que toca código, formatação e lint rodam pelo hook versionado. Ative-o uma vez por clone:

```sh
git config core.hooksPath .githooks
```

`scripts/verify.sh -- <argumentos>` roda as verificações rápidas e um teste focado; `scripts/verify.sh --staged` é o
modo usado pelo hook.

## Documentação

- [`docs/`](docs/README.md): fonte oficial de verdade — princípios, processo, produto, arquitetura, especificações,
  planos e qualidade.
- [`.agents/`](.agents/README.md): papéis, skills e workflows para agentes de IA.

## Contribuição

Leia [`CONTRIBUTING.md`](CONTRIBUTING.md) e a [política de segurança](docs/governance/safety.md) antes de propor
mudanças.

## Licença

{{LICENSE}}
