#!/bin/sh
# Automated test suite for the project-setup skill.
# Exercises manifest integrity, all 24 profile combinations, check-docs.sh,
# --into / --diff / --upgrade / mode switching / legacy adoption, and verify.sh --staged.
set -eu

root=$(cd "$(dirname "$0")/.." && pwd -P)
scaffold="$root/skills/project-setup/scripts/scaffold.sh"
assets="$root/skills/project-setup/assets"
manifest="$assets/manifest.tsv"
kit_version=$(tr -d ' \t\r\n' < "$root/skills/project-setup/VERSION")

tmp_root=$(mktemp -d)
trap 'rm -rf "$tmp_root"' 0 HUP INT TERM

pass_count=0
fail_count=0

pass() {
    pass_count=$((pass_count + 1))
    echo "PASS: $1"
}

fail() {
    fail_count=$((fail_count + 1))
    echo "FAIL: $1" >&2
}

assert_eq() {
    if [ "$1" = "$2" ]; then
        return 0
    fi
    echo "  expected: '$2', got: '$1'" >&2
    return 1
}

assert_file() {
    [ -f "$1" ] || { echo "  missing file: $1" >&2; return 1; }
}

assert_no_file() {
    [ ! -e "$1" ] || { echo "  unexpected file: $1" >&2; return 1; }
}

echo "=== 0. Version consistency ==="
changelog_top=$(awk '/^## \[[0-9]+\.[0-9]+\.[0-9]+\]/ { sub(/^## \[/, ""); sub(/\].*$/, ""); print; exit }' "$root/CHANGELOG.md")
if [ "$changelog_top" = "$kit_version" ] && ! grep -qE 'versão empacotada com a skill \(' "$root/README.md"; then
    pass "VERSION ($kit_version) matches the top of CHANGELOG.md and README.md has no hardcoded version"
else
    fail "VERSION ($kit_version) differs from CHANGELOG.md top ($changelog_top) or README.md hardcodes a version"
fi

echo "=== 1. Manifest 1:1 integrity ==="
disk_list="$tmp_root/disk.txt"
man_list="$tmp_root/man.txt"
(
    cd "$assets"
    {
        find base -type f | awk '{ sub(/^base\//, ""); print "base\t" $0 }'
        find modules -type f | awk -F '/' '{ layer=$2; sub("^modules/" layer "/", ""); print layer "\t" $0 }'
    } | sort
) > "$disk_list"

awk -F '\t' '$0 !~ /^[[:space:]]*(#|$)/ { print $1 "\t" $3 }' "$manifest" | sort > "$man_list"

if diff -u "$man_list" "$disk_list" && [ ! -d "$assets/template" ]; then
    pass "manifest.tsv matches disk assets 1:1 and old template/ is gone"
else
    fail "manifest.tsv mismatch or old template/ still exists"
fi

echo "=== 2. All 24 profile combinations (--new) ==="
combo_idx=0
for mode in lean orchestrated; do
    for safety_flag in --safety --no-safety; do
        for ui_flag in --ui --no-ui; do
            for plans in archive ephemeral external; do
                combo_idx=$((combo_idx + 1))
                case "$safety_flag" in --safety) s_val=1 ;; *) s_val=0 ;; esac
                case "$ui_flag" in --ui) u_val=1 ;; *) u_val=0 ;; esac
                name="m_${mode}_s${s_val}_u${u_val}_p_${plans}"
                d="$tmp_root/combos/$name"

                if ! sh "$scaffold" --new "$d" --mode "$mode" "$safety_flag" "$ui_flag" --plans "$plans" --no-hook >/dev/null 2>&1; then
                    fail "$name: scaffold --new failed"
                    continue
                fi

                # Check no unresolved kit:* directives
                if grep -rnE 'kit:(if|else|endif)' "$d" >/dev/null 2>&1; then
                    fail "$name: unresolved kit:* directive leaked"
                    continue
                fi

                # Check manifest metadata
                if ! grep -qx "KIT_VERSION=$kit_version" "$d/.agents/kit-manifest" \
                    || ! grep -qx "KIT_MODE=$mode" "$d/.agents/kit-manifest" \
                    || ! grep -qx "KIT_SAFETY=$s_val" "$d/.agents/kit-manifest" \
                    || ! grep -qx "KIT_UI=$u_val" "$d/.agents/kit-manifest" \
                    || ! grep -qx "KIT_PLANS=$plans" "$d/.agents/kit-manifest" \
                    || ! grep -qx "KIT_ADAPTERS=none" "$d/.agents/kit-manifest"; then
                    fail "$name: kit-manifest metadata mismatch"
                    continue
                fi

                # Check module file presence/absence
                mod_ok=1
                assert_file "$d/docs/templates/validation.md" || mod_ok=0
                if [ "$s_val" -eq 1 ]; then
                    assert_file "$d/docs/governance/safety.md" || mod_ok=0
                    assert_file "$d/.agents/skills/investigation/SKILL.md" || mod_ok=0
                else
                    assert_no_file "$d/docs/governance/safety.md" || mod_ok=0
                    assert_no_file "$d/.agents/skills/investigation/SKILL.md" || mod_ok=0
                fi

                if [ "$u_val" -eq 1 ]; then
                    assert_file "$d/docs/governance/ui-standards.md" || mod_ok=0
                    assert_file "$d/.agents/skills/ui-design/SKILL.md" || mod_ok=0
                else
                    assert_no_file "$d/docs/governance/ui-standards.md" || mod_ok=0
                    assert_no_file "$d/.agents/skills/ui-design/SKILL.md" || mod_ok=0
                fi

                if [ "$plans" != external ]; then
                    assert_file "$d/docs/templates/plan.md" || mod_ok=0
                    assert_file "$d/.agents/skills/planning/SKILL.md" || mod_ok=0
                    if [ "$plans" = ephemeral ] && grep -rnE 'docs/plans/active' "$d" --exclude=check-docs.sh >/dev/null 2>&1; then
                        echo "  unexpected docs/plans/active reference in ephemeral mode" >&2
                        mod_ok=0
                    fi
                else
                    assert_no_file "$d/docs/templates/plan.md" || mod_ok=0
                    assert_no_file "$d/.agents/skills/planning/SKILL.md" || mod_ok=0
                fi

                if [ "$mode" = orchestrated ]; then
                    assert_file "$d/.agents/roles/orchestrator.md" || mod_ok=0
                    assert_file "$d/.agents/adapters/orca.md" || mod_ok=0
                    assert_file "$d/.agents/templates/task-brief.md" || mod_ok=0
                    assert_file "$d/.agents/skills/retrospective/SKILL.md" || mod_ok=0
                    if [ "$u_val" -eq 1 ]; then
                        assert_file "$d/.agents/roles/designer.md" || mod_ok=0
                        assert_file "$d/.agents/processes/ui-change.md" || mod_ok=0
                    else
                        assert_no_file "$d/.agents/roles/designer.md" || mod_ok=0
                        assert_no_file "$d/.agents/processes/ui-change.md" || mod_ok=0
                    fi
                else
                    assert_no_file "$d/.agents/roles" || mod_ok=0
                    assert_no_file "$d/.agents/adapters" || mod_ok=0
                    assert_no_file "$d/.agents/processes" || mod_ok=0
                    assert_no_file "$d/.agents/templates" || mod_ok=0
                    assert_no_file "$d/.agents/skills/retrospective" || mod_ok=0
                fi

                assert_no_file "$d/CLAUDE.md" || mod_ok=0
                assert_no_file "$d/GEMINI.md" || mod_ok=0
                assert_no_file "$d/.claude/skills" || mod_ok=0
                assert_no_file "$d/.gemini/skills" || mod_ok=0

                if [ "$mod_ok" -eq 0 ]; then
                    fail "$name: unexpected module layout"
                    continue
                fi

                # Check docs & adapters & CI trigger
                if ! ( cd "$d" && sh scripts/check-docs.sh >/dev/null 2>&1 ); then
                    fail "$name: check-docs.sh failed"
                    continue
                fi
                if ! ( cd "$d" && sh scripts/sync-agent-adapters.sh --check >/dev/null 2>&1 ); then
                    fail "$name: sync-agent-adapters.sh --check failed"
                    continue
                fi
                if ! grep -q '{{WORK_BRANCH}}' "$d/.github/workflows/ci.yml" \
                    || ! grep -q 'sync-agent-adapters.sh --check' "$d/.github/workflows/ci.yml"; then
                    fail "$name: ci.yml missing WORK_BRANCH trigger or adapter check"
                    continue
                fi

                pass "combo $combo_idx/24: $name"
            done
        done
    done
done

echo "=== 2b. Tool adapters (--adapters none|claude|gemini|claude,gemini) ==="
for ad in none claude gemini claude,gemini; do
    ad_dir="$tmp_root/adapters/$ad"
    if ! sh "$scaffold" --new "$ad_dir" --adapters "$ad" --no-hook >/dev/null 2>&1; then
        fail "adapter $ad: scaffold --new failed"
        continue
    fi
    if grep -rnE 'kit:(if|else|endif)' "$ad_dir" >/dev/null 2>&1; then
        fail "adapter $ad: unresolved kit:* directive"
        continue
    fi
    ad_ok=1
    grep -qx "KIT_ADAPTERS=$ad" "$ad_dir/.agents/kit-manifest" || ad_ok=0
    case ",$ad," in
        *,claude,*)
            assert_file "$ad_dir/CLAUDE.md" || ad_ok=0
            assert_file "$ad_dir/.claude/skills/review/SKILL.md" || ad_ok=0
            grep -q 'CLAUDE.md' "$ad_dir/AGENTS.md" || ad_ok=0
            ;;
        *)
            assert_no_file "$ad_dir/CLAUDE.md" || ad_ok=0
            assert_no_file "$ad_dir/.claude/skills" || ad_ok=0
            ! grep -q 'CLAUDE.md' "$ad_dir/AGENTS.md" || ad_ok=0
            ;;
    esac
    case ",$ad," in
        *,gemini,*)
            assert_file "$ad_dir/GEMINI.md" || ad_ok=0
            assert_file "$ad_dir/.gemini/skills/review/SKILL.md" || ad_ok=0
            grep -q 'GEMINI.md' "$ad_dir/AGENTS.md" || ad_ok=0
            ;;
        *)
            assert_no_file "$ad_dir/GEMINI.md" || ad_ok=0
            assert_no_file "$ad_dir/.gemini/skills" || ad_ok=0
            ! grep -q 'GEMINI.md' "$ad_dir/AGENTS.md" || ad_ok=0
            ;;
    esac
    ( cd "$ad_dir" && sh scripts/check-docs.sh >/dev/null 2>&1 ) || ad_ok=0
    ( cd "$ad_dir" && sh scripts/sync-agent-adapters.sh --check >/dev/null 2>&1 ) || ad_ok=0
    if [ "$ad_ok" -eq 1 ]; then
        pass "adapter variant: $ad"
    else
        fail "adapter variant: $ad"
    fi
done

echo "=== 3. check-docs.sh positive and negative cases ==="
cd_dir="$tmp_root/checkdocs"
sh "$scaffold" --new "$cd_dir" --mode lean --safety --ui --plans archive --no-hook >/dev/null

# Valid consolidated docs + valid ADR + valid SPEC + valid active/completed PLANs + valid legacy FR + spaces path
cat > "$cd_dir/docs/product/vision.md" <<'EOF'
# Visão do produto

## Objetivos

| ID | Objetivo |
|---|---|
| O1 | Garantir integridade |
| `O2` | Manter resposta rápida |

## Métricas de sucesso

| Objetivo | Métrica | Meta |
|---|---|---|
| O1 | Falhas silenciosas | 0 |
| O2 | Latência p95 | < 100ms |
EOF

cat > "$cd_dir/docs/product/requirements.md" <<'EOF'
# Requisitos do produto

## Requisitos funcionais

| ID | Requisito | Objetivo | Especificações |
|---|---|---|---|
| FR-001 | O sistema deve validar dados | O1, O2 | SPEC-001, ADR-001 |
| **FR-003** | Aceitar entrada A \| B | **O1** | `SPEC-001` |

## Desempenho

### NFR-001 — Desempenho

- Objetivo: O2
- Especificações: SPEC-001
- Limite < 100ms.

## Requisitos não funcionais

| ID | Requisito | Métrica e limite | Objetivo | Especificações |
|---|---|---|---|---|
| NFR-002 | Disponibilidade | 99.9% | O2 | - |
EOF

cat > "$cd_dir/docs/product/rules.md" <<'EOF'
# Regras de negócio

| ID | Regra | Motivo e aplicação | Exceções | Especificações |
|---|---|---|---|---|
| `RULE-001` | Nunca gravar sem validar | Integridade | Nenhuma | SPEC-001 |
EOF

mkdir -p "$cd_dir/docs/architecture/adr" "$cd_dir/docs/specs" "$cd_dir/docs/plans/active" "$cd_dir/docs/plans/completed" "$cd_dir/docs/product/requirements"
cat > "$cd_dir/docs/architecture/adr/ADR-001-core-boundary.md" <<'EOF'
---
id: ADR-001
title: Fronteira de domínio
status: Accepted
created: 2026-12-01
updated: 2026-12-01
related: [FR-001]
---

# ADR-001 — Fronteira de domínio
EOF

cat > "$cd_dir/docs/architecture/adr/ADR-0002-new-boundary.md" <<'EOF'
---
id: ADR-0002
title: Nova fronteira legado 4 dígitos
status: Accepted
created: 2026-12-02
updated: 2026-12-02
related: [ADR-001]
---

# ADR-0002 — Nova fronteira
EOF

printf -- '---\r\nid: ADR-0003\r\ntitle: Fronteira substituída\r\nstatus: Superseded\r\ncreated: 2026-12-01\r\nupdated: 2026-12-02\r\nrelated: []\r\nsuperseded_by:\r\n  - ADR-0002\r\n---\r\n\r\n# ADR-0003 — Substituída\r\n' > "$cd_dir/docs/architecture/adr/ADR-0003-superseded-list.md"

cat > "$cd_dir/docs/specs/SPEC-001-data-validation.md" <<'EOF'
---
id: SPEC-001
title: Validação de dados
status: Approved
created: 2026-12-01
updated: 2026-12-02
related:
  - FR-001
  - NFR-001
  - RULE-001
  - ADR-001
---

# SPEC-001 — Validação de dados

```markdown
[falso link quebrado](nao-existe.md)
```
<!-- [outro link comentado](tampouco-existe.md) -->
Inline `[exemplo](nao-existe.md)`.
EOF

cat > "$cd_dir/docs/plans/active/PLAN-001-validation.md" <<'EOF'
---
id: PLAN-001
title: Implementar validação
status: Active
created: 2026-12-02
updated: 2026-12-02
related: [SPEC-001]
---

# PLAN-001 — Implementar validação
EOF

cat > "$cd_dir/docs/plans/completed/PLAN-002-bootstrap.md" <<'EOF'
---
id: PLAN-002
title: Bootstrap inicial
status: Done
created: 2026-12-01
updated: 2026-12-01
related: []
---

# PLAN-002 — Bootstrap inicial
EOF

cat > "$cd_dir/docs/plans/PLAN-003-ephemeral.md" <<'EOF'
---
id: PLAN-003
title: Plano efêmero direto em docs/plans
status: Active
created: 2026-12-02
updated: 2026-12-02
related: [SPEC-001]
---

# PLAN-003 — Plano efêmero
EOF

cat > "$cd_dir/docs/product/requirements/FR-002-legacy-item.md" <<'EOF'
---
id: FR-002
title: Requisito legado
status: Approved
created: 2026-12-01
updated: 2026-12-01
related: []
---

# FR-002 — Requisito legado
EOF

mkdir -p "$cd_dir/docs/quality/validations"
cat > "$cd_dir/docs/quality/validations/VAL-001-manual-check.md" <<'EOF'
---
id: VAL-001
title: Conferência manual da validação
type: manual
created: 2026-12-02
updated: 2026-12-02
related: [SPEC-001]
---

# VAL-001 — Conferência manual
EOF

printf '# Nota\n\n[Voltar](README.md)\n' > "$cd_dir/docs/note with spaces.md"

if ( cd "$cd_dir" && sh scripts/check-docs.sh >/dev/null 2>&1 ); then
    pass "check-docs: valid docs, fenced/commented/inline links, spaces path, consolidated + legacy IDs"
else
    fail "check-docs: valid fixture unexpectedly failed"
fi

# Negative helper: mutate copy and expect failure
check_neg() {
    case_name=$1
    shift
    nd="$tmp_root/neg_$case_name"
    cp -R "$cd_dir" "$nd"
    ( cd "$nd" && eval "$@" )
    if ( cd "$nd" && sh scripts/check-docs.sh >/dev/null 2>&1 ); then
        fail "check-docs negative ($case_name): expected failure, got 0"
    else
        pass "check-docs negative ($case_name): rejected as expected"
    fi
}

check_neg "broken_link" 'printf "\n[quebrado](missing.md)\n" >> docs/README.md'
check_neg "missing_frontmatter" 'printf "# Sem cabeçalho\n" > docs/specs/SPEC-002-bad.md'
check_neg "bad_date" 'sed "s/2026-12-02/2026-12/" docs/specs/SPEC-001-data-validation.md > docs/specs/SPEC-001-data-validation.md.tmp && mv docs/specs/SPEC-001-data-validation.md.tmp docs/specs/SPEC-001-data-validation.md'
check_neg "bad_status" 'sed "s/Approved/Active/" docs/specs/SPEC-001-data-validation.md > docs/specs/SPEC-001-data-validation.md.tmp && mv docs/specs/SPEC-001-data-validation.md.tmp docs/specs/SPEC-001-data-validation.md'
check_neg "superseded_no_target" 'sed "s/Approved/Superseded/" docs/specs/SPEC-001-data-validation.md > docs/specs/SPEC-001-data-validation.md.tmp && mv docs/specs/SPEC-001-data-validation.md.tmp docs/specs/SPEC-001-data-validation.md'
check_neg "superseded_empty_list" 'sed "s/Approved/Superseded/; s/superseded_by:/superseded_by: []/" docs/specs/SPEC-001-data-validation.md > docs/specs/SPEC-001-data-validation.md.tmp && mv docs/specs/SPEC-001-data-validation.md.tmp docs/specs/SPEC-001-data-validation.md'
check_neg "plan_done_in_active" 'sed "s/Active/Done/" docs/plans/active/PLAN-001-validation.md > docs/plans/active/PLAN-001-validation.md.tmp && mv docs/plans/active/PLAN-001-validation.md.tmp docs/plans/active/PLAN-001-validation.md'
check_neg "plan_active_in_completed" 'sed "s/Done/Active/" docs/plans/completed/PLAN-002-bootstrap.md > docs/plans/completed/PLAN-002-bootstrap.md.tmp && mv docs/plans/completed/PLAN-002-bootstrap.md.tmp docs/plans/completed/PLAN-002-bootstrap.md'
check_neg "unresolved_related" 'sed "s/FR-001/FR-999/" docs/specs/SPEC-001-data-validation.md > docs/specs/SPEC-001-data-validation.md.tmp && mv docs/specs/SPEC-001-data-validation.md.tmp docs/specs/SPEC-001-data-validation.md'
check_neg "duplicate_prod_id" 'printf "| FR-001 | Duplicado | < 10ms | O1 | SPEC-001 |\n" >> docs/product/requirements.md'
check_neg "bad_adr_two_digits" 'printf -- "---\nid: ADR-01\ntitle: Curto\nstatus: Proposed\ncreated: 2026-12-01\nupdated: 2026-12-01\n---\n" > docs/architecture/adr/ADR-01-short.md'
check_neg "unresolved_req_spec" 'printf "| NFR-009 | Spec inexistente | < 10ms | O1 | SPEC-999 |\n" >> docs/product/requirements.md'
check_neg "unresolved_rule_spec" 'printf "| RULE-009 | Regra inexistente | Motivo | Nenhuma | SPEC-999 |\n" >> docs/product/rules.md'
check_neg "unresolved_req_objective" 'printf "| NFR-010 | Objetivo inexistente | < 10ms | O9 | SPEC-001 |\n" >> docs/product/requirements.md'
check_neg "unresolved_vision_metric_objective" 'printf "| O9 | Sem objetivo | 1 |\n" >> docs/product/vision.md'
check_neg "duplicate_vision_objective" 'awk "{ print } /^## Objetivos/ { o=1 } o && /^[|].*O2/ { print \"| O1 | Duplicado |\"; o=0 }" docs/product/vision.md > docs/product/vision.md.tmp && mv docs/product/vision.md.tmp docs/product/vision.md'
check_neg "escaped_pipe_unresolved_spec" 'printf "%s\n" "| **NFR-011** | Aceitar X \| Y | < 10ms | O1 | SPEC-999 |" >> docs/product/requirements.md'
check_neg "val_bad_type" 'sed "s/^type: manual/type: automatic/" docs/quality/validations/VAL-001-manual-check.md > v.tmp && mv v.tmp docs/quality/validations/VAL-001-manual-check.md'
check_neg "duplicate_bold_prod_id" 'printf "%s\n" "| **FR-003** | Duplicado em negrito | < 10ms | O1 | SPEC-001 |" >> docs/product/requirements.md'

# --release: an Approved SPEC fails unless allowed out of the release; Implemented passes
if ! ( cd "$cd_dir" && sh scripts/check-docs.sh --release >/dev/null 2>&1 ) \
    && ( cd "$cd_dir" && CHECK_DOCS_RELEASE_ALLOW="SPEC-001" sh scripts/check-docs.sh --release >/dev/null 2>&1 ); then
    pass "check-docs --release rejects Approved SPEC and honors CHECK_DOCS_RELEASE_ALLOW"
else
    fail "check-docs --release did not reject Approved SPEC or ignored CHECK_DOCS_RELEASE_ALLOW"
fi
# VAL compatibility and edge cases; --release lists Draft/In Review without failing; CRLF and separators
edge_dir="$tmp_root/checkdocs_edge"
cp -R "$cd_dir" "$edge_dir"
printf -- '---\nid: VAL-002\ntitle: Legado sem tipo\ncreated: 2026-12-02\nupdated: 2026-12-02\nrelated: []\n---\n' > "$edge_dir/docs/quality/validations/VAL-002-legacy.md"
printf -- '---\r\nid: VAL-003\r\ntitle: Ambiente real\r\ntype: real-environment\r\ncreated: 2026-12-02\r\nupdated: 2026-12-02\r\nrelated: []\r\n---\r\n' > "$edge_dir/docs/quality/validations/VAL-003-real.md"
printf -- '---\nid: SPEC-002\ntitle: Futura\nstatus: Draft\ncreated: 2026-12-02\nupdated: 2026-12-02\nrelated: []\n---\n' > "$edge_dir/docs/specs/SPEC-002-future.md"
printf -- '---\r\nid: SPEC-003\r\ntitle: Aprovada CRLF\r\nstatus: Approved\r\ncreated: 2026-12-02\r\nupdated: 2026-12-02\r\nrelated: []\r\n---\r\n' > "$edge_dir/docs/specs/SPEC-003-crlf.md"
edge_out="$tmp_root/checkdocs_edge.out"
if ( cd "$edge_dir" && sh scripts/check-docs.sh >/dev/null 2>&1 ) \
    && ! ( cd "$edge_dir" && CHECK_DOCS_RELEASE_ALLOW="SPEC-001" sh scripts/check-docs.sh --release >/dev/null 2>&1 ) \
    && ( cd "$edge_dir" && CHECK_DOCS_RELEASE_ALLOW="SPEC-001,SPEC-003" sh scripts/check-docs.sh --release >"$edge_out" 2>&1 ) \
    && grep -q 'SPEC-002 is Draft' "$edge_out"; then
    pass "check-docs accepts VAL without type and with CRLF real-environment; --release handles CRLF, Draft and comma lists"
else
    fail "check-docs VAL/--release edge cases failed"
fi
check_neg "val_empty_type" 'sed "s/^type: manual/type:/" docs/quality/validations/VAL-001-manual-check.md > v.tmp && mv v.tmp docs/quality/validations/VAL-001-manual-check.md'

rel_dir="$tmp_root/checkdocs_release"
cp -R "$cd_dir" "$rel_dir"
sed 's/^status: Approved/status: Implemented/' "$rel_dir/docs/specs/SPEC-001-data-validation.md" > "$rel_dir/spec.tmp"
mv "$rel_dir/spec.tmp" "$rel_dir/docs/specs/SPEC-001-data-validation.md"
if ( cd "$rel_dir" && sh scripts/check-docs.sh --release >/dev/null 2>&1 ) \
    && ! ( cd "$rel_dir" && sh scripts/check-docs.sh --bogus >/dev/null 2>&1 ); then
    pass "check-docs --release accepts Implemented SPEC and rejects unknown options"
else
    fail "check-docs --release rejected Implemented SPEC or accepted an unknown option"
fi

# Warnings never fail: folder by prefix, pending section in approved SPEC, SPEC size (configurable)
warn_dir="$tmp_root/checkdocs_warn"
cp -R "$cd_dir" "$warn_dir"
mkdir -p "$warn_dir/docs/adr"
cat > "$warn_dir/docs/adr/ADR-004-misplaced.md" <<'EOF'
---
id: ADR-004
title: Decisão fora do lugar
status: Proposed
created: 2026-12-03
updated: 2026-12-03
related: []
---

# ADR-004 — Fora do lugar
EOF
printf '\n## Decisões em aberto para a revisão\n\n- Qual formato?\n' >> "$warn_dir/docs/specs/SPEC-001-data-validation.md"
printf '\n```text\nbloco\n```\n\n### Cenário 9 — Envio com pagamento pendente\n\n### 4.3 Dependências e ciclo de vida\n\n####### Pendências demais\n\n#pendências sem título\n\n## **Pendências** da revisão\n' >> "$warn_dir/docs/specs/SPEC-001-data-validation.md"
printf 'SPEC_MAX_LINES=5\r\n' > "$warn_dir/scripts/check-docs.conf"
warn_err="$tmp_root/checkdocs_warn.err"
if ( cd "$warn_dir" && sh scripts/check-docs.sh >/dev/null 2>"$warn_err" ) \
    && grep -q 'warning: artifact folder: docs/adr/ADR-004-misplaced.md' "$warn_err" \
    && grep -q 'warning: spec pending section: docs/specs/SPEC-001-data-validation.md' "$warn_err" \
    && grep -q 'warning: spec size: docs/specs/SPEC-001-data-validation.md' "$warn_err" \
    && ! grep -q 'pagamento pendente' "$warn_err" \
    && ! grep -q 'Dependências' "$warn_err" \
    && grep -q 'Pendências\*\* da revisão' "$warn_err" \
    && ! grep -q 'Pendências demais' "$warn_err" \
    && ! grep -q 'pendências sem título' "$warn_err" \
    && grep -q "$(grep -n 'Decisões em aberto' "$warn_dir/docs/specs/SPEC-001-data-validation.md" | cut -d: -f1):## Decisões em aberto" "$warn_err"; then
    pass "check-docs warns (without failing) on misplaced artifact, pending section and SPEC size"
else
    fail "check-docs warnings missing or failing: $(cat "$warn_err")"
fi
printf 'SPEC_MAX_LINES=abc\n' > "$warn_dir/scripts/check-docs.conf"
if ! ( cd "$warn_dir" && sh scripts/check-docs.sh >/dev/null 2>&1 ); then
    pass "check-docs rejects invalid SPEC_MAX_LINES"
else
    fail "check-docs accepted invalid SPEC_MAX_LINES"
fi
clean_err="$tmp_root/checkdocs_clean_run.err"
if ( cd "$cd_dir" && sh scripts/check-docs.sh >/dev/null 2>"$clean_err" ) && ! grep -q 'warning:' "$clean_err"; then
    pass "check-docs prints no warnings on the valid fixture"
else
    fail "check-docs printed warnings on the valid fixture: $(cat "$clean_err")"
fi

echo "=== 4. --into, --diff, --upgrade, mode switching & legacy adoption ==="
# 4a. Default profile flags (--new without profile flags)
def_dir="$tmp_root/default_profile"
if sh "$scaffold" --new "$def_dir" --no-hook >/dev/null 2>&1 \
    && grep -qx 'KIT_MODE=lean' "$def_dir/.agents/kit-manifest" \
    && grep -qx 'KIT_SAFETY=0' "$def_dir/.agents/kit-manifest" \
    && grep -qx 'KIT_UI=1' "$def_dir/.agents/kit-manifest" \
    && grep -qx 'KIT_PLANS=external' "$def_dir/.agents/kit-manifest" \
    && grep -qx 'KIT_ADAPTERS=none' "$def_dir/.agents/kit-manifest" \
    && assert_no_file "$def_dir/CLAUDE.md" \
    && assert_no_file "$def_dir/GEMINI.md" \
    && assert_no_file "$def_dir/docs/templates/plan.md"; then
    pass "default profile uses mode=lean, safety=0, ui=1, plans=external, adapters=none"
else
    fail "default profile mismatch"
fi

# 4b. --into conflict, --strict, and destination path with spaces
into_dir="$tmp_root/into test with spaces"
mkdir -p "$into_dir"
printf '# Custom README\n' > "$into_dir/README.md"
if ! sh "$scaffold" --into "$into_dir" --strict --no-hook >/dev/null 2>&1; then
    pass "--into --strict failed on README.md conflict as expected (spaces in path)"
else
    fail "--into --strict should have failed on README.md conflict"
fi
if sh "$scaffold" --into "$into_dir" --no-hook >/dev/null 2>&1 \
    && grep -qx '# Custom README' "$into_dir/README.md" \
    && [ -f "$into_dir/.agents/kit-manifest" ] \
    && ( cd "$into_dir" && sh scripts/check-docs.sh >/dev/null 2>&1 ); then
    pass "--into preserved existing README.md, wrote kit-manifest and passed check-docs (spaces in path)"
else
    fail "--into did not preserve README.md, missed kit-manifest or failed check-docs"
fi

# 4c. Regression Bloqueio #1: downgrade full -> minimal keeps check-docs & sync-agent-adapters green (untouched and customized README)
for readme_mode in untouched customized; do
    sw_dir="$tmp_root/switch_$readme_mode"
    sh "$scaffold" --new "$sw_dir" --mode orchestrated --safety --ui --plans archive --adapters claude --no-hook >/dev/null 2>&1
    if [ "$readme_mode" = customized ]; then
        printf '\nCustom project overview\n' >> "$sw_dir/README.md"
    fi
    if sh "$scaffold" --upgrade "$sw_dir" --mode lean --no-safety --no-ui --plans external --adapters none --prune --no-hook >/dev/null 2>&1 \
        && ( cd "$sw_dir" && sh scripts/check-docs.sh >/dev/null 2>&1 ) \
        && ( cd "$sw_dir" && sh scripts/sync-agent-adapters.sh --check >/dev/null 2>&1 ); then
        pass "downgrade full -> minimal ($readme_mode README) keeps check-docs & sync green"
    else
        fail "downgrade full -> minimal ($readme_mode README) broke check-docs or sync"
    fi
done

# 4d. --diff & Conflict persistence + --accept-conflicts (Bloqueio #2)
up_dir="$tmp_root/upgrade_test"
sh "$scaffold" --new "$up_dir" --mode lean --no-safety --ui --plans archive --no-hook >/dev/null
printf '\nCustom project note\n' >> "$up_dir/AGENTS.md"
printf '\nCustom readme note\n' >> "$up_dir/README.md"
if sh "$scaffold" --diff "$up_dir" --strict >/dev/null 2>&1; then
    pass "--diff --strict shows 0 conflicts when customized hybrid/owned are unchanged in kit"
else
    fail "--diff --strict flagged false conflict on unchanged kit"
fi

conflict_err="$tmp_root/up_conflict.err"
if sh "$scaffold" --upgrade "$up_dir" --mode orchestrated --adapters claude --no-hook >/dev/null 2>"$conflict_err" \
    && grep -q 'conflito: AGENTS\.md' "$conflict_err" \
    && ! sh "$scaffold" --diff "$up_dir" --strict >/dev/null 2>&1 \
    && grep -q 'Custom project note' "$up_dir/AGENTS.md" \
    && grep -q 'Custom readme note' "$up_dir/README.md" \
    && assert_file "$up_dir/.agents/roles/orchestrator.md" \
    && assert_file "$up_dir/CLAUDE.md" \
    && assert_file "$up_dir/.claude/skills/retrospective/SKILL.md"; then
    pass "upgrade lean -> orchestrated reported AGENTS.md conflict and conflict persisted in next --diff --strict"
else
    fail "upgrade lean -> orchestrated conflict persistence failed"
fi

if sh "$scaffold" --upgrade "$up_dir" --accept-conflicts --no-hook >/dev/null 2>&1 \
    && sh "$scaffold" --diff "$up_dir" --strict >/dev/null 2>&1 \
    && grep -q 'Custom project note' "$up_dir/AGENTS.md"; then
    pass "--accept-conflicts cleared persisted hybrid conflict while keeping local edits"
else
    fail "--accept-conflicts failed to clear persisted conflict"
fi

# 4e. orchestrated -> lean --prune (customized role is preserved; untouched roles are pruned)
printf '\nCustom engineer rule\n' >> "$up_dir/.agents/roles/engineer.md"
sh "$scaffold" --upgrade "$up_dir" --mode lean --adapters none --prune --no-hook >/dev/null 2>&1
if assert_no_file "$up_dir/.agents/roles/orchestrator.md" \
    && assert_no_file "$up_dir/.agents/adapters/orca.md" \
    && assert_no_file "$up_dir/CLAUDE.md" \
    && assert_no_file "$up_dir/.claude/skills" \
    && assert_file "$up_dir/.agents/roles/engineer.md" \
    && grep -q 'Custom engineer rule' "$up_dir/.agents/roles/engineer.md" \
    && grep -qx 'KIT_MODE=lean' "$up_dir/.agents/kit-manifest" \
    && grep -qx 'KIT_ADAPTERS=none' "$up_dir/.agents/kit-manifest"; then
    pass "upgrade orchestrated -> lean + adapters none --prune removed untouched obsolete files and .claude/skills, and kept modified role"
else
    fail "upgrade orchestrated -> lean + adapters none --prune failed"
fi

# 4f. Adapter toggle none -> claude,gemini -> none --prune
if sh "$scaffold" --upgrade "$def_dir" --adapters claude,gemini --no-hook >/dev/null 2>&1 \
    && assert_file "$def_dir/CLAUDE.md" \
    && assert_file "$def_dir/GEMINI.md" \
    && assert_file "$def_dir/.claude/skills/review/SKILL.md" \
    && assert_file "$def_dir/.gemini/skills/review/SKILL.md" \
    && sh "$scaffold" --upgrade "$def_dir" --adapters none --prune --no-hook >/dev/null 2>&1 \
    && assert_no_file "$def_dir/CLAUDE.md" \
    && assert_no_file "$def_dir/GEMINI.md" \
    && assert_no_file "$def_dir/.claude/skills" \
    && assert_no_file "$def_dir/.gemini/skills" \
    && ( cd "$def_dir" && sh scripts/sync-agent-adapters.sh --check >/dev/null 2>&1 ); then
    pass "adapter toggle none -> claude,gemini -> none --prune cleaned adapter files and skill dirs"
else
    fail "adapter toggle none -> claude,gemini -> none --prune failed"
fi

# 4g. Real v0.1 legacy adoption (from commit 686d4eb) + --force-managed + obsolete v0.1 detection + device-safety warning
v01_skill="$tmp_root/v01_skill"
v01_proj="$tmp_root/v01_proj"
mkdir -p "$v01_skill"
git -C "$root" archive 686d4eb -- skills/project-setup | tar -x -C "$v01_skill"
sh "$v01_skill/skills/project-setup/scripts/scaffold.sh" --new "$v01_proj" --no-hook >/dev/null 2>&1
printf '\nSlyfer custom README\n' >> "$v01_proj/README.md"
mkdir -p "$v01_proj/docs/plans"
printf '# Device safety\n' > "$v01_proj/docs/governance/device-safety.md"
printf '# Roadmap\n' > "$v01_proj/docs/plans/roadmap.md"

v01_diff=$(sh "$scaffold" --diff "$v01_proj" 2>&1 || true)
v01_up_err="$tmp_root/v01_up.err"
sh "$scaffold" --upgrade "$v01_proj" --no-hook >/dev/null 2>"$v01_up_err"
if printf '%s\n' "$v01_diff" | grep -q 'mode=orchestrated safety=1 ui=1 plans=archive adapters=claude' \
    && printf '%s\n' "$v01_diff" | grep -q 'obsoleto (legado v0.1): docs/templates/functional-requirement.md' \
    && printf '%s\n' "$v01_diff" | grep -q 'obsoleto (legado v0.1): docs/plans/roadmap.md' \
    && grep -q 'device-safety\.md detectado' "$v01_up_err" \
    && ! sh "$scaffold" --diff "$v01_proj" --strict >/dev/null 2>&1; then
    pass "real v0.1 legacy adoption detected profile, obsolete v0.1 files, device-safety warning, and persisted conflicts"
else
    fail "real v0.1 legacy adoption initial diff/upgrade failed"
fi

if sh "$scaffold" --upgrade "$v01_proj" --force-managed --no-hook >/dev/null 2>&1 \
    && ( cd "$v01_proj" && sh scripts/check-docs.sh | grep -q 'docs: links, headers, statuses and references OK' ) \
    && grep -q 'Slyfer custom README' "$v01_proj/README.md" \
    && ! sh "$scaffold" --diff "$v01_proj" --strict >/dev/null 2>&1; then
    pass "legacy v0.1 --force-managed upgraded scripts/check-docs.sh to v0.2 while preserving owned/hybrid conflicts"
else
    fail "legacy v0.1 --force-managed failed"
fi

# 4g2. Upgrade from v0.2.0: safety project keeps validation.md tracked; no-safety project receives it
v02_skill="$tmp_root/v02_skill"
mkdir -p "$v02_skill"
git -C "$root" archive v0.2.0 -- skills/project-setup | tar -x -C "$v02_skill"
v02_ok=1
for v02_safety in --safety --no-safety; do
    v02_proj="$tmp_root/v02_proj$v02_safety"
    sh "$v02_skill/skills/project-setup/scripts/scaffold.sh" --new "$v02_proj" --mode orchestrated "$v02_safety" --plans archive --no-hook >/dev/null 2>&1 || v02_ok=0
    if ! sh "$scaffold" --upgrade "$v02_proj" --no-hook >/dev/null 2>&1 \
        || ! assert_file "$v02_proj/docs/templates/validation.md" \
        || ! grep -q 'docs/templates/validation\.md' "$v02_proj/.agents/kit-manifest" \
        || ! grep -qx "KIT_VERSION=$kit_version" "$v02_proj/.agents/kit-manifest" \
        || ! grep -q '^type: manual' "$v02_proj/docs/templates/validation.md" \
        || ! sh "$scaffold" --diff "$v02_proj" --strict >/dev/null 2>&1 \
        || ! ( cd "$v02_proj" && sh scripts/check-docs.sh >/dev/null 2>&1 ); then
        echo "  upgrade from v0.2.0 failed for $v02_safety" >&2
        v02_ok=0
    fi
done
v02_cust="$tmp_root/v02_custom"
sh "$v02_skill/skills/project-setup/scripts/scaffold.sh" --new "$v02_cust" --mode orchestrated --no-safety --plans external --no-hook >/dev/null 2>&1 || v02_ok=0
printf '\nCamada local de integração\n' >> "$v02_cust/docs/quality/test-strategy.md"
printf '\nNota local do perfil\n' >> "$v02_cust/docs/governance/project-profile.md"
v02_err="$tmp_root/v02_custom.err"
sh "$scaffold" --upgrade "$v02_cust" --no-hook >/dev/null 2>"$v02_err" || true
if ! grep -q 'conflito: docs/quality/test-strategy\.md' "$v02_err" \
    || ! grep -q 'Camada local de integração' "$v02_cust/docs/quality/test-strategy.md" \
    || ! grep -q 'Nota local do perfil' "$v02_cust/docs/governance/project-profile.md" \
    || sh "$scaffold" --diff "$v02_cust" --strict >/dev/null 2>&1 \
    || ! sh "$scaffold" --upgrade "$v02_cust" --accept-conflicts --no-hook >/dev/null 2>&1 \
    || ! sh "$scaffold" --diff "$v02_cust" --strict >/dev/null 2>&1; then
    echo "  upgrade from v0.2.0 with customized hybrid/owned failed" >&2
    v02_ok=0
fi
if [ "$v02_ok" -eq 1 ]; then
    pass "upgrade from v0.2.0 (safety, no-safety and customized hybrid/owned) tracks the base VAL template and conflicts"
else
    fail "upgrade from v0.2.0 failed"
fi

# 4h. Validation errors: invalid --adapters, corrupted kit-manifest, and renderer syntax errors
inv_ok=1
for bad_ad in "none,claude" "claude,," "foo" ""; do
    if sh "$scaffold" --new "$tmp_root/bad_ad_test" --adapters "$bad_ad" --no-hook >/dev/null 2>&1; then
        echo "  unexpected success for --adapters '$bad_ad'" >&2
        inv_ok=0
    fi
done

bad_man_dir="$tmp_root/bad_manifest"
sh "$scaffold" --new "$bad_man_dir" --no-hook >/dev/null 2>&1
sed 's/KIT_PLANS=external/KIT_PLANS=foo/' "$bad_man_dir/.agents/kit-manifest" > "$bad_man_dir/.agents/kit-manifest.tmp"
mv "$bad_man_dir/.agents/kit-manifest.tmp" "$bad_man_dir/.agents/kit-manifest"
if sh "$scaffold" --diff "$bad_man_dir" >/dev/null 2>&1; then
    echo "  unexpected success for corrupted KIT_PLANS=foo" >&2
    inv_ok=0
fi

bad_ad_man="$tmp_root/bad_manifest_adapters"
cp -R "$def_dir" "$bad_ad_man"
sed 's/KIT_ADAPTERS=none/KIT_ADAPTERS=bogus/' "$bad_ad_man/.agents/kit-manifest" > "$bad_ad_man/.agents/kit-manifest.tmp"
mv "$bad_ad_man/.agents/kit-manifest.tmp" "$bad_ad_man/.agents/kit-manifest"
bad_ad_err=$(sh "$scaffold" --diff "$bad_ad_man" 2>&1 || true)
if sh "$scaffold" --diff "$bad_ad_man" >/dev/null 2>&1 \
    || ! printf '%s\n' "$bad_ad_err" | grep -q 'kit-manifest' \
    || printf '%s\n' "$bad_ad_err" | grep -q -- '--adapters'; then
    echo "  unexpected behavior for corrupted KIT_ADAPTERS=bogus: $bad_ad_err" >&2
    inv_ok=0
fi

bad_skill="$tmp_root/bad_skill"
cp -R "$root/skills/project-setup" "$bad_skill"
for bad_case in dup_else orphan_endif unknown_var; do
    cp "$root/skills/project-setup/assets/base/AGENTS.md" "$bad_skill/assets/base/AGENTS.md"
    case "$bad_case" in
        dup_else)
            printf '\n<!-- kit:if ui -->\na\n<!-- kit:else -->\nb\n<!-- kit:else -->\nc\n<!-- kit:endif -->\n' >> "$bad_skill/assets/base/AGENTS.md"
            ;;
        orphan_endif)
            printf '\n<!-- kit:endif -->\n' >> "$bad_skill/assets/base/AGENTS.md"
            ;;
        unknown_var)
            printf '\n<!-- kit:if nonexistent_flag -->\na\n<!-- kit:endif -->\n' >> "$bad_skill/assets/base/AGENTS.md"
            ;;
    esac
    if sh "$bad_skill/scripts/scaffold.sh" --new "$tmp_root/bad_ren_$bad_case" --no-hook >/dev/null 2>&1; then
        echo "  unexpected success for renderer error: $bad_case" >&2
        inv_ok=0
    fi
done
if [ "$inv_ok" -eq 1 ]; then
    pass "invalid --adapters, corrupted kit-manifest and renderer errors rejected as expected"
else
    fail "one or more invalid input/renderer cases were not rejected"
fi

# 4i. Kit-manifest FILE validation (path traversal, invalid ownership/hash, extra fields)
outside_sentinel="$tmp_root/outside_sentinel.txt"
printf 'keep-me-safe\n' > "$outside_sentinel"
if command -v sha256sum >/dev/null 2>&1; then
    outside_sha=$(sha256sum "$outside_sentinel" | awk '{print $1}')
elif command -v shasum >/dev/null 2>&1; then
    outside_sha=$(shasum -a 256 "$outside_sentinel" | awk '{print $1}')
else
    outside_sha=$(openssl dgst -sha256 "$outside_sentinel" | awk '{print $NF}')
fi
sec_base="$tmp_root/man_sec_base"
sh "$scaffold" --new "$sec_base" --no-hook >/dev/null 2>&1

trav_dir="$tmp_root/man_sec_proj"
cp -R "$sec_base" "$trav_dir"
printf 'FILE\tmanaged\t%s\t../outside_sentinel.txt\n' "$outside_sha" >> "$trav_dir/.agents/kit-manifest"
trav_ok=1
if sh "$scaffold" --upgrade "$trav_dir" --prune --no-hook >/dev/null 2>&1 \
    || sh "$scaffold" --upgrade "$trav_dir" --prune --force --no-hook >/dev/null 2>&1 \
    || [ ! -f "$outside_sentinel" ]; then
    echo "  path traversal with ../outside_sentinel.txt was not blocked" >&2
    trav_ok=0
fi

tab_c=$(printf '\t')
for bad_entry in \
    "FILE${tab_c}managed${tab_c}-${tab_c}/etc/passwd" \
    "FILE${tab_c}managed${tab_c}-${tab_c}C:/outside.txt" \
    "FILE${tab_c}managed${tab_c}-${tab_c}..\\outside_sentinel.txt" \
    "FILE${tab_c}managed${tab_c}-${tab_c}docs/../outside_sentinel.txt" \
    "FILE${tab_c}managed${tab_c}-${tab_c}docs/.." \
    "FILE${tab_c}managed${tab_c}-${tab_c}docs//file.md" \
    "FILE${tab_c}managed${tab_c}-${tab_c}./AGENTS.md" \
    "FILE${tab_c}managed${tab_c}-${tab_c}.agents/kit-manifest" \
    "FILE${tab_c}managed${tab_c}-${tab_c}" \
    "FILE${tab_c}bogus${tab_c}-${tab_c}AGENTS.md" \
    "FILE${tab_c}managed${tab_c}not-a-sha${tab_c}AGENTS.md" \
    "FILE${tab_c}managed${tab_c}0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcde${tab_c}AGENTS.md" \
    "FILE${tab_c}managed${tab_c}0123456789ABCDEF0123456789ABCDEF0123456789ABCDEF0123456789ABCDEF${tab_c}AGENTS.md" \
    "FILE${tab_c}managed${tab_c}-${tab_c}AGENTS.md${tab_c}extra" \
    "FILE managed - AGENTS.md"
do
    chk_dir="$tmp_root/man_sec_case"
    rm -rf "$chk_dir"
    cp -R "$sec_base" "$chk_dir"
    printf '%s\n' "$bad_entry" >> "$chk_dir/.agents/kit-manifest"
    if sh "$scaffold" --diff "$chk_dir" >/dev/null 2>&1 \
        || sh "$scaffold" --upgrade "$chk_dir" --prune --no-hook >/dev/null 2>&1; then
        echo "  unexpected success for manifest entry: $bad_entry" >&2
        trav_ok=0
    fi
done

if [ "$trav_ok" -eq 1 ] && [ -f "$outside_sentinel" ]; then
    pass "kit-manifest rejects path traversal, invalid ownership/hash, extra fields, and preserves outside files"
else
    fail "kit-manifest validation allowed unsafe or invalid FILE line"
fi

# 4j. --upgrade --strict writes consistent kit-manifest before exiting 1 on conflict
strict_dir="$tmp_root/strict_upgrade"
cp -R "$sec_base" "$strict_dir"
printf '\nCustom AGENTS line\n' >> "$strict_dir/AGENTS.md"
strict_rc=0
sh "$scaffold" --upgrade "$strict_dir" --mode orchestrated --strict --no-hook >/dev/null 2>&1 || strict_rc=$?
if [ "$strict_rc" -eq 1 ] \
    && grep -qx 'KIT_MODE=orchestrated' "$strict_dir/.agents/kit-manifest" \
    && grep -q '\.agents/roles/orchestrator\.md' "$strict_dir/.agents/kit-manifest" \
    && grep -q 'Custom AGENTS line' "$strict_dir/AGENTS.md" \
    && ! sh "$scaffold" --diff "$strict_dir" --strict >/dev/null 2>&1 \
    && ! sh "$scaffold" --diff "$strict_dir" 2>&1 | grep -q '^novo:'; then
    pass "--upgrade --strict exits 1 on conflict while keeping disk and kit-manifest consistent"
else
    fail "--upgrade --strict failed to persist consistent kit-manifest (rc=$strict_rc)"
fi

# 4k. --accept-conflicts on kept modified obsolete file untracks it from kit-manifest
if grep -q '\.agents/roles/engineer\.md' "$up_dir/.agents/kit-manifest" \
    && ! sh "$scaffold" --diff "$up_dir" --strict >/dev/null 2>&1 \
    && sh "$scaffold" --upgrade "$up_dir" --accept-conflicts --no-hook >/dev/null 2>&1 \
    && assert_file "$up_dir/.agents/roles/engineer.md" \
    && grep -q 'Custom engineer rule' "$up_dir/.agents/roles/engineer.md" \
    && ! grep -q '\.agents/roles/engineer\.md' "$up_dir/.agents/kit-manifest" \
    && sh "$scaffold" --diff "$up_dir" --strict >/dev/null 2>&1; then
    pass "--accept-conflicts untracks kept modified obsolete file while preserving it on disk"
else
    fail "--accept-conflicts handling of kept modified obsolete file failed"
fi

# 4l. Placeholder surface restricted to 4 files and visual SPEC mini-template presence
ph_full="$tmp_root/ph_full"
sh "$scaffold" --new "$ph_full" --mode orchestrated --safety --ui --plans archive --adapters claude,gemini --no-hook >/dev/null
ph_files=$(cd "$ph_full" && grep -rl -E '\{\{[A-Z_][A-Z0-9_]*\}\}' . --exclude-dir=.git --exclude-dir=.claude --exclude-dir=.gemini | sed 's|^\./||' | LC_ALL=C sort | tr '\n' ',')
expected_ph=".github/ISSUE_TEMPLATE/config.yml,.github/workflows/ci.yml,README.md,docs/governance/project-profile.md,"
if [ "$ph_files" = "$expected_ph" ] \
    && grep -q '^### Estrutura e layout$' "$ph_full/docs/templates/spec.md" \
    && grep -q '^### Estados visíveis$' "$ph_full/docs/templates/spec.md" \
    && grep -q '^### Textos visíveis principais$' "$ph_full/docs/templates/spec.md"; then
    pass "placeholders restricted to 4 files and visual SPEC mini-template present with --ui"
else
    fail "placeholder surface ($ph_files) or visual SPEC mini-template mismatch"
fi

ph_noui="$tmp_root/ph_noui"
sh "$scaffold" --new "$ph_noui" --mode lean --no-safety --no-ui --plans external --no-hook >/dev/null
if grep -q '{{RELEASE_MERGE}}' "$ph_noui/docs/governance/project-profile.md" \
    && grep -q '{{NOTICES_CMD}}' "$ph_noui/docs/governance/project-profile.md" \
    && grep -q '^## Versões$' "$ph_noui/docs/governance/process.md" \
    && grep -q 'THIRD_PARTY_NOTICES.md' "$ph_noui/docs/governance/coding-standards.md" \
    && grep -q 'RELEASE_MERGE' "$root/skills/project-setup/SKILL.md" \
    && grep -q 'NOTICES_CMD' "$root/skills/project-setup/SKILL.md"; then
    pass "lean profile carries release rules (merge strategy, notices) and SKILL.md asks for the new fields"
else
    fail "release rules or new profile fields missing in lean profile or SKILL.md"
fi
if grep -q '^### Documentos vivos$' "$ph_noui/docs/governance/process.md" \
    && grep -q '^## Regras da stack$' "$ph_noui/docs/governance/coding-standards.md" \
    && grep -q '^## Camadas deste projeto$' "$ph_noui/docs/quality/test-strategy.md" \
    && grep -q 'Camadas deste projeto' "$root/skills/project-setup/SKILL.md"; then
    pass "living-documents table, stack rules and project test layers present; SKILL.md fills them"
else
    fail "living-documents table, stack rules or project test layers missing"
fi
if ! grep -q '^## Interface$' "$ph_noui/docs/templates/spec.md"; then
    pass "SPEC template omits ## Interface when --no-ui"
else
    fail "SPEC template unexpectedly included ## Interface when --no-ui"
fi

echo "=== 5. verify.sh --staged (adapter check & docs check) ==="
git_dir="$tmp_root/git_hook_test"
sh "$scaffold" --new "$git_dir" --mode lean --no-safety --no-ui --plans external --adapters claude,gemini --git-init >/dev/null
cat > "$git_dir/scripts/verify.conf" <<'EOF'
FMT_CMD="true"
LINT_CMD="true"
TEST_CMD="true"
SCOPED_TEST_CMD=""
CODE_PATHS='^(src/|tests/)'
EOF
(
    cd "$git_dir"
    git config user.email "test@example.com"
    git config user.name "Tester"
    git add -A
    git commit -q -m "chore: initial scaffold"

    # Modify skill without running sync-agent-adapters.sh
    printf '\n<!-- edit -->\n' >> .agents/skills/review/SKILL.md
    git add .agents/skills/review/SKILL.md
)
if ( cd "$git_dir" && sh scripts/verify.sh --staged >/dev/null 2>&1 ); then
    fail "verify.sh --staged should fail when .agents/skills/ is out of sync with .claude/.gemini/skills/"
else
    pass "verify.sh --staged caught out-of-sync .claude/skills/ and .gemini/skills/"
fi

(
    cd "$git_dir"
    sh scripts/sync-agent-adapters.sh >/dev/null
    git add .claude/skills .gemini/skills
)
if ( cd "$git_dir" && sh scripts/verify.sh --staged >/dev/null 2>&1 ); then
    pass "verify.sh --staged passed after sync-agent-adapters.sh"
else
    fail "verify.sh --staged failed even after syncing adapters"
fi

# Nested README.md inside a skill must be checked by sync-agent-adapters.sh --check
(
    cd "$git_dir"
    printf '# Skill helper README\n' > .agents/skills/review/README.md
    sh scripts/sync-agent-adapters.sh >/dev/null
    printf 'tampered\n' >> .claude/skills/review/README.md
)
if ( cd "$git_dir" && sh scripts/sync-agent-adapters.sh --check >/dev/null 2>&1 ); then
    fail "sync-agent-adapters.sh --check ignored nested skill README.md drift"
else
    pass "sync-agent-adapters.sh --check caught nested skill README.md drift"
fi
(
    cd "$git_dir"
    rm -f .agents/skills/review/README.md
    sh scripts/sync-agent-adapters.sh >/dev/null
)

(
    cd "$git_dir"
    printf '\n[broken](does-not-exist.md)\n' >> README.md
    git add README.md
)
if ( cd "$git_dir" && sh scripts/verify.sh --staged >/dev/null 2>&1 ); then
    fail "verify.sh --staged should fail on broken Markdown link"
else
    pass "verify.sh --staged caught broken Markdown link"
fi

# Docs-only commit must pass with an incomplete verify.conf; a code commit must still require the commands
(
    cd "$git_dir"
    git reset -q --hard
    printf 'FMT_CMD="<comando de formatação>"\nLINT_CMD=""\nTEST_CMD="<comando de testes>"\n' > scripts/verify.conf
    printf '\nNota de documentação.\n' >> README.md
    git add README.md
)
if ( cd "$git_dir" && sh scripts/verify.sh --staged >/dev/null 2>&1 ); then
    pass "verify.sh --staged accepts a docs-only commit with incomplete verify.conf"
else
    fail "verify.sh --staged required code commands on a docs-only commit"
fi
(
    cd "$git_dir"
    mkdir -p src
    printf 'code\n' > src/app.txt
    git add src/app.txt
)
incomplete_err="$tmp_root/verify_incomplete.err"
if ! ( cd "$git_dir" && sh scripts/verify.sh --staged >/dev/null 2>"$incomplete_err" ) \
    && grep -q 'preencha FMT_CMD' "$incomplete_err"; then
    pass "verify.sh --staged requires code commands when the commit touches code"
else
    fail "verify.sh --staged did not require code commands on a code commit"
fi
if ! ( cd "$git_dir" && sh scripts/verify.sh >/dev/null 2>&1 ); then
    pass "verify.sh (full) requires code commands"
else
    fail "verify.sh (full) ran with incomplete verify.conf"
fi

# Full and scoped runs call the configured commands with the expected arguments
(
    cd "$git_dir"
    git reset -q --hard
    rm -rf src
    cat > scripts/verify.conf <<'EOF'
FMT_CMD="echo fmt >> verify.log"
LINT_CMD="echo lint >> verify.log"
TEST_CMD="echo test >> verify.log; echo"
SCOPED_TEST_CMD=""
CODE_PATHS='^(src/|tests/)'
EOF
    rm -f verify.log
    sh scripts/verify.sh >/dev/null 2>&1
)
if [ "$(tr '\n' ' ' < "$git_dir/verify.log")" = "fmt lint test " ]; then
    pass "verify.sh (full) runs formatting, lint and full tests"
else
    fail "verify.sh (full) did not run fmt, lint and test in order"
fi
scoped_out=$(cd "$git_dir" && sh scripts/verify.sh -- pkg/a -run X 2>&1 || true)
if printf '%s\n' "$scoped_out" | grep -q '^pkg/a -run X$' \
    && printf '%s\n' "$scoped_out" | grep -q 'escopo indicado passaram'; then
    pass "verify.sh -- <args> passes the arguments to TEST_CMD when SCOPED_TEST_CMD is empty"
else
    fail "verify.sh -- <args> did not forward arguments to TEST_CMD"
fi
(
    cd "$git_dir"
    sed 's/^SCOPED_TEST_CMD=""/SCOPED_TEST_CMD="echo scoped"/' scripts/verify.conf > scripts/verify.conf.tmp
    mv scripts/verify.conf.tmp scripts/verify.conf
)
scoped_out=$(cd "$git_dir" && sh scripts/verify.sh -- pkg/b 2>&1 || true)
if printf '%s\n' "$scoped_out" | grep -q '^scoped pkg/b$'; then
    pass "verify.sh -- <args> uses SCOPED_TEST_CMD when set"
else
    fail "verify.sh -- <args> ignored SCOPED_TEST_CMD"
fi

echo
echo "Summary: $pass_count passed, $fail_count failed"
[ "$fail_count" -eq 0 ]
