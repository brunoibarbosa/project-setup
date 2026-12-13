# Templates

Modelos dos artefatos numerados definidos em [artifacts.md](../governance/artifacts.md). Para criar um artefato:

1. Copie o template para o local do artefato, com o nome `<ID>-<titulo-curto-em-ingles>.md`. Documentos vivos sem
   identificador (`vision.md`, `requirements.md`, `rules.md`, `roadmap.md`, `overview.md`) não usam cabeçalho YAML.
2. Use o próximo número livre do prefixo.
3. Preencha o cabeçalho YAML e as seções. Comentários `<!-- -->` são orientação: remova-os ao preencher.
4. Seções que não se aplicam são removidas, não deixadas vazias. Nunca invente conteúdo para preencher uma seção.

| Template | Artefato |
|---|---|
| [adr.md](adr.md) | `ADR` |
| [spec.md](spec.md) | `SPEC` |
| [research.md](research.md) | `RES` |
<!-- kit:if plans_repo -->
| [plan.md](plan.md) | `PLAN` |
<!-- kit:endif -->
<!-- kit:if safety -->
| [validation.md](validation.md) | `VAL` |
<!-- kit:endif -->
