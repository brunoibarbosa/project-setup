# Templates

Modelos dos artefatos definidos em [artifacts.md](../governance/artifacts.md). Para criar um artefato:

1. Copie o template para o local do artefato, com o nome `<ID>-<titulo-curto-em-ingles>.md`. Documentos vivos sem
   identificador, como a visão do produto, mantêm o nome definido em [artifacts.md](../governance/artifacts.md) e não
   têm cabeçalho YAML.
2. Use o próximo número livre do prefixo, quando houver.
3. Preencha o cabeçalho e as seções. Comentários `<!-- -->` são orientação: remova-os ao preencher.
4. Seções que não se aplicam são removidas, não deixadas vazias. Nunca invente conteúdo para preencher uma seção.

| Template | Artefato |
|---|---|
| [vision.md](vision.md) | Visão do produto |
| [functional-requirement.md](functional-requirement.md) | `FR` |
| [non-functional-requirement.md](non-functional-requirement.md) | `NFR` |
| [business-rule.md](business-rule.md) | `RULE` |
| [adr.md](adr.md) | `ADR` |
| [spec.md](spec.md) | `SPEC` |
| [plan.md](plan.md) | `PLAN` |
| [research.md](research.md) | `RES` |
| [validation.md](validation.md) | `VAL` |
