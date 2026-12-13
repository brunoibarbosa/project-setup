#!/bin/sh
# Creates, updates or inspects the project structure from the modular template bundled with this skill.
#
#   scripts/scaffold.sh --new <dir> [profile] [--git-init] [--no-hook]
#   scripts/scaffold.sh --into <dir> [profile] [--force] [--strict] [--no-hook]
#   scripts/scaffold.sh --diff <dir> [profile] [--strict]
#   scripts/scaffold.sh --upgrade <dir> [profile] [--prune] [--force] [--force-managed] [--accept-conflicts] [--strict] [--no-hook]
#
# Profile options:
#   --mode <lean|orchestrated>           agent workflow mode (default on --new/--into: lean)
#   --safety | --no-safety               sensitive domain / irreversible ops policy (default: --no-safety)
#   --ui | --no-ui                       visual UI standards and skills (default: --ui)
#   --plans <archive|ephemeral|external> plan lifecycle policy (default: external)
#   --adapters <none|claude|gemini|claude,gemini> extra tool adapters (default: none)
#
# The script never commits, never touches the main branch and never runs verify.sh.
set -eu

root=$(cd "$(dirname "$0")/.." && pwd -P)
assets=$root/assets
manifest=$assets/manifest.tsv
version_file=$root/VERSION

[ -f "$manifest" ] || {
    echo "scaffold: manifest.tsv não encontrado em $manifest" >&2
    exit 1
}
[ -f "$version_file" ] || {
    echo "scaffold: VERSION não encontrado em $version_file" >&2
    exit 1
}
kit_version=$(tr -d ' \t\r\n' < "$version_file")
tab=$(printf '\t')
bs='\'

op=''
dest=''
force=0
force_managed=0
accept_conflicts=0
strict=0
prune=0
no_hook=0
git_init=0

arg_mode=''
arg_safety=''
arg_ui=''
arg_plans=''
arg_adapters=''
set_mode=0
set_safety=0
set_ui=0
set_plans=0
set_adapters=0

usage() {
    status=${1:-2}
    cat <<'EOF'
usage: scripts/scaffold.sh --new <dir> [profile] [--git-init] [--no-hook]
       scripts/scaffold.sh --into <dir> [profile] [--force] [--strict] [--no-hook]
       scripts/scaffold.sh --diff <dir> [profile] [--strict]
       scripts/scaffold.sh --upgrade <dir> [profile] [--prune] [--force] [--force-managed] [--accept-conflicts] [--strict] [--no-hook]

Operations:
  --new <dir>      create the structure in a new (empty or absent) directory
  --into <dir>     apply the structure to an existing directory without overwriting
  --diff <dir>     inspect differences against the kit without modifying the destination
  --upgrade <dir>  upgrade managed/untouched files and switch profile options safely

Profile options:
  --mode <lean|orchestrated>           agent mode (default: lean)
  --safety | --no-safety               enable/disable irreversible ops policy (default: --no-safety)
  --ui | --no-ui                       enable/disable UI standards and skills (default: --ui)
  --plans <archive|ephemeral|external> PLAN lifecycle policy (default: external)
  --adapters <list>                    extra adapters: none, claude, gemini, or claude,gemini (default: none)

Flags:
  --prune             with --upgrade, remove untouched obsolete kit files when modules change
  --force             overwrite files with local conflicts (with --into or --upgrade)
  --force-managed     with --upgrade, overwrite conflicts only on managed files (preserve hybrid/owned)
  --accept-conflicts  with --upgrade, accept unresolved conflicts without touching files (records new kit hashes and untracks kept modified obsolete files)
  --strict            exit 1 when there are conflicts (or modified obsolete files)
  --git-init          initialize a git repository (only with --new)
  --no-hook           do not set core.hooksPath in the destination repository
  -h, --help          show this help
EOF
    exit "$status"
}

fail() {
    echo "scaffold: $*" >&2
    exit 1
}

set_op() {
    [ -z "$op" ] || fail "escolha apenas uma operação (--new, --into, --diff ou --upgrade)"
    op=$1
    dest=$2
}

normalize_adapters() {
    raw=$1
    src=${2:---adapters}
    [ -n "$raw" ] || fail "$src exige um valor (none, claude, gemini ou claude,gemini)"
    case "$raw" in
        *,|,*|*,,*) fail "lista inválida em $src: $raw" ;;
    esac
    has_c=0; has_g=0; has_n=0
    old_ifs=$IFS; IFS=,
    for tok in $raw; do
        case "$tok" in
            none) has_n=1 ;;
            claude) has_c=1 ;;
            gemini) has_g=1 ;;
            *) fail "adaptador desconhecido em $src: $tok (use none, claude, gemini ou claude,gemini)" ;;
        esac
    done
    IFS=$old_ifs
    if [ "$has_n" -eq 1 ] && { [ "$has_c" -eq 1 ] || [ "$has_g" -eq 1 ]; }; then
        fail "não combine 'none' com outros adaptadores em $src"
    fi
    if [ "$has_c" -eq 1 ] && [ "$has_g" -eq 1 ]; then
        printf 'claude,gemini'
    elif [ "$has_c" -eq 1 ]; then
        printf 'claude'
    elif [ "$has_g" -eq 1 ]; then
        printf 'gemini'
    else
        printf 'none'
    fi
}

validate_manifest_file_entry() {
    entry=$1
    case "$entry" in
        *"$tab"*"$tab"*"$tab"*)
            fail "kit-manifest inválido: linha FILE com campos extras: $entry"
            ;;
        *"$tab"*"$tab"*) ;;
        *)
            fail "kit-manifest inválido: linha FILE malformada: $entry"
            ;;
    esac
    f_own=${entry%%"$tab"*}
    f_rest=${entry#*"$tab"}
    f_hash=${f_rest%%"$tab"*}
    f_rel=${f_rest#*"$tab"}

    case "$f_own" in
        managed|hybrid|owned) ;;
        *) fail "kit-manifest inválido: ownership inválido '$f_own' para '$f_rel'" ;;
    esac

    if [ "$f_hash" != "-" ]; then
        case "${#f_hash}:$f_hash" in
            64:*[!0-9a-f]*)
                fail "kit-manifest inválido: hash inválido '$f_hash' para '$f_rel'"
                ;;
            64:*) ;;
            *)
                fail "kit-manifest inválido: hash inválido '$f_hash' para '$f_rel'"
                ;;
        esac
    fi

    [ -n "$f_rel" ] || fail "kit-manifest inválido: caminho vazio em linha FILE"
    [ "$f_rel" != ".agents/kit-manifest" ] || fail "kit-manifest inválido: caminho proibido '$f_rel'"
    case "$f_rel" in
        /*|*/|*//*|*"$bs"*|[A-Za-z]:*|.|..|./*|../*|*/.|*/..|*/./*|*/../*)
            fail "kit-manifest inválido: caminho inseguro ou inválido '$f_rel'"
            ;;
    esac
}

while [ "$#" -gt 0 ]; do
    case "$1" in
        --new)
            [ "$#" -ge 2 ] || fail "--new exige um diretório"
            set_op new "$2"
            shift 2
            ;;
        --into)
            [ "$#" -ge 2 ] || fail "--into exige um diretório"
            set_op into "$2"
            shift 2
            ;;
        --diff)
            [ "$#" -ge 2 ] || fail "--diff exige um diretório"
            set_op diff "$2"
            shift 2
            ;;
        --upgrade)
            [ "$#" -ge 2 ] || fail "--upgrade exige um diretório"
            set_op upgrade "$2"
            shift 2
            ;;
        --mode)
            [ "$#" -ge 2 ] || fail "--mode exige lean ou orchestrated"
            case "$2" in
                lean|orchestrated) arg_mode=$2; set_mode=1 ;;
                *) fail "modo inválido: $2 (use lean ou orchestrated)" ;;
            esac
            shift 2
            ;;
        --safety)
            arg_safety=1
            set_safety=1
            shift
            ;;
        --no-safety)
            arg_safety=0
            set_safety=1
            shift
            ;;
        --ui)
            arg_ui=1
            set_ui=1
            shift
            ;;
        --no-ui)
            arg_ui=0
            set_ui=1
            shift
            ;;
        --plans)
            [ "$#" -ge 2 ] || fail "--plans exige archive, ephemeral ou external"
            case "$2" in
                archive|ephemeral|external) arg_plans=$2; set_plans=1 ;;
                *) fail "política de planos inválida: $2 (use archive, ephemeral ou external)" ;;
            esac
            shift 2
            ;;
        --adapters)
            [ "$#" -ge 2 ] || fail "--adapters exige none, claude, gemini ou claude,gemini"
            arg_adapters=$(normalize_adapters "$2")
            set_adapters=1
            shift 2
            ;;
        --prune)
            prune=1
            shift
            ;;
        --force)
            force=1
            shift
            ;;
        --force-managed)
            force_managed=1
            shift
            ;;
        --accept-conflicts)
            accept_conflicts=1
            shift
            ;;
        --strict)
            strict=1
            shift
            ;;
        --git-init)
            git_init=1
            shift
            ;;
        --no-hook)
            no_hook=1
            shift
            ;;
        -h|--help)
            usage 0
            ;;
        *)
            fail "argumento desconhecido: $1 (use --help)"
            ;;
    esac
done

[ -n "$op" ] || usage
[ -n "$dest" ] || fail "informe o diretório de destino"

if [ "$op" != new ] && [ "$git_init" -eq 1 ]; then
    fail "--git-init só se aplica a --new"
fi
if [ "$op" != upgrade ] && [ "$prune" -eq 1 ]; then
    fail "--prune só se aplica a --upgrade"
fi
if [ "$op" != upgrade ] && { [ "$force_managed" -eq 1 ] || [ "$accept_conflicts" -eq 1 ]; }; then
    fail "--force-managed e --accept-conflicts só se aplicam a --upgrade"
fi
if [ "$op" = diff ] && { [ "$force" -eq 1 ] || [ "$no_hook" -eq 1 ]; }; then
    fail "--force e --no-hook não se aplicam a --diff"
fi

case "$dest" in
    /*|[A-Za-z]:/*|[A-Za-z]:\\*) dest_abs=$dest ;;
    *) dest_abs=$(pwd)/$dest ;;
esac

if [ "$op" = diff ] || [ "$op" = upgrade ]; then
    [ -d "$dest_abs" ] || fail "o destino não existe ou não é um diretório: $dest_abs"
    dest_abs=$(cd "$dest_abs" && pwd -P)
else
    dest_parent=$(dirname "$dest_abs")
    mkdir -p "$dest_parent"
    dest_parent=$(cd "$dest_parent" && pwd -P)
    dest_abs=$dest_parent/$(basename "$dest_abs")
fi

case "$dest_abs/" in
    "$root"/*) fail "o destino não pode ficar dentro da skill" ;;
esac
[ "$dest_abs" = "$root" ] && fail "o destino é o próprio diretório da skill"

if [ "$op" = new ]; then
    if [ -e "$dest_abs" ]; then
        [ -d "$dest_abs" ] || fail "o destino existe e não é um diretório: $dest_abs"
        [ -z "$(ls -A "$dest_abs")" ] || fail "o destino não está vazio: $dest_abs"
    fi
elif [ "$op" = into ]; then
    [ ! -e "$dest_abs" ] || [ -d "$dest_abs" ] || fail "o destino existe e não é um diretório: $dest_abs"
fi

hash_file() {
    if command -v sha256sum >/dev/null 2>&1; then
        sha256sum "$1" | awk '{print $1}'
    elif command -v shasum >/dev/null 2>&1; then
        shasum -a 256 "$1" | awk '{print $1}'
    elif command -v openssl >/dev/null 2>&1; then
        openssl dgst -sha256 "$1" | awk '{print $NF}'
    else
        fail "nenhum utilitário SHA-256 disponível (sha256sum, shasum ou openssl)"
    fi
}

tmp_dir=$(mktemp -d)
trap 'rm -rf "$tmp_dir"' 0 HUP INT TERM
stage_dir="$tmp_dir/stage"
active_list="$tmp_dir/active.tsv"
stage_hashes="$tmp_dir/stage_hashes.txt"
stage_meta="$tmp_dir/stage_meta.tsv"
manifest_meta="$tmp_dir/manifest_meta.tsv"
old_files="$tmp_dir/old_files.tsv"
mkdir -p "$stage_dir"
: > "$old_files"
: > "$manifest_meta"

# Resolve profile options.
mode=lean
safety=0
ui=1
plans=external
adapters=none
old_adapters=none
legacy_adoption=0
dest_manifest="$dest_abs/.agents/kit-manifest"

if [ "$op" = diff ] || [ "$op" = upgrade ]; then
    if [ -f "$dest_manifest" ]; then
        while IFS= read -r line || [ -n "$line" ]; do
            line=$(printf '%s' "$line" | tr -d '\r')
            case "$line" in
                ""|\#*) continue ;;
                KIT_VERSION=*) ;;
                KIT_MODE=*) mode=${line#KIT_MODE=} ;;
                KIT_SAFETY=*) safety=${line#KIT_SAFETY=} ;;
                KIT_UI=*) ui=${line#KIT_UI=} ;;
                KIT_PLANS=*) plans=${line#KIT_PLANS=} ;;
                KIT_ADAPTERS=*)
                    adapters=${line#KIT_ADAPTERS=}
                    old_adapters=$adapters
                    ;;
                "FILE${tab}"*)
                    entry=${line#FILE${tab}}
                    validate_manifest_file_entry "$entry"
                    printf '%s\n' "$entry" >> "$old_files"
                    ;;
                *)
                    fail "kit-manifest inválido: linha não reconhecida: $line"
                    ;;
            esac
        done < "$dest_manifest"
        case "$mode" in
            lean|orchestrated) ;;
            *) fail "kit-manifest inválido: KIT_MODE=$mode" ;;
        esac
        case "$safety" in
            0|1) ;;
            *) fail "kit-manifest inválido: KIT_SAFETY=$safety" ;;
        esac
        case "$ui" in
            0|1) ;;
            *) fail "kit-manifest inválido: KIT_UI=$ui" ;;
        esac
        case "$plans" in
            archive|ephemeral|external) ;;
            *) fail "kit-manifest inválido: KIT_PLANS=$plans" ;;
        esac
        adapters=$(normalize_adapters "$adapters" "kit-manifest (KIT_ADAPTERS)")
        old_adapters=$adapters
    else
        legacy_adoption=1
        echo "aviso: .agents/kit-manifest não encontrado; modo de adoção legado" >&2
        if [ -d "$dest_abs/.agents/roles" ]; then
            mode=orchestrated
        else
            mode=lean
        fi
        if [ -f "$dest_abs/docs/governance/safety.md" ] || [ -f "$dest_abs/docs/governance/device-safety.md" ]; then
            safety=1
        else
            safety=0
        fi
        if [ -f "$dest_abs/docs/governance/ui-standards.md" ]; then
            ui=1
        else
            ui=0
        fi
        if [ -d "$dest_abs/docs/plans" ] || [ -f "$dest_abs/docs/templates/plan.md" ]; then
            plans=archive
        else
            plans=external
        fi
        ad_c=0; ad_g=0
        if [ -f "$dest_abs/CLAUDE.md" ] || [ -d "$dest_abs/.claude/skills" ]; then ad_c=1; fi
        if [ -f "$dest_abs/GEMINI.md" ] || [ -d "$dest_abs/.gemini/skills" ]; then ad_g=1; fi
        if [ "$ad_c" -eq 1 ] && [ "$ad_g" -eq 1 ]; then
            adapters=claude,gemini
        elif [ "$ad_c" -eq 1 ]; then
            adapters=claude
        elif [ "$ad_g" -eq 1 ]; then
            adapters=gemini
        else
            adapters=none
        fi
        old_adapters=$adapters
    fi
fi

[ "$set_mode" -eq 1 ] && mode=$arg_mode
[ "$set_safety" -eq 1 ] && safety=$arg_safety
[ "$set_ui" -eq 1 ] && ui=$arg_ui
[ "$set_plans" -eq 1 ] && plans=$arg_plans
[ "$set_adapters" -eq 1 ] && adapters=$arg_adapters

# Boolean flags passed to the template conditional renderer.
v_orch=0; v_lean=0
[ "$mode" = orchestrated ] && v_orch=1 || v_lean=1
v_safety=$safety
v_ui=$ui
v_plans_repo=0; v_plans_arch=0; v_plans_ephem=0; v_plans_ext=0
case "$plans" in
    archive) v_plans_repo=1; v_plans_arch=1 ;;
    ephemeral) v_plans_repo=1; v_plans_ephem=1 ;;
    external) v_plans_ext=1 ;;
esac
v_ad_claude=0; v_ad_gemini=0; v_has_copies=0
case ",$adapters," in
    *,claude,*) v_ad_claude=1; v_has_copies=1 ;;
esac
case ",$adapters," in
    *,gemini,*) v_ad_gemini=1; v_has_copies=1 ;;
esac

# 1. Select active files from manifest.tsv in one awk pass.
awk -F '\t' \
    -v assets="$assets" \
    -v v_orch="$v_orch" \
    -v v_ui="$v_ui" \
    -v v_safety="$v_safety" \
    -v v_plans_repo="$v_plans_repo" \
    -v v_ad_claude="$v_ad_claude" \
    -v v_ad_gemini="$v_ad_gemini" '
{
    gsub(/\r/, "")
    if ($0 ~ /^[[:space:]]*(#|$)/) next
    layer = $1; ownership = $2; rel = $3
    active = 0
    if (layer == "base") active = 1
    else if (layer == "plans") active = (v_plans_repo == 1)
    else if (layer == "ui") active = (v_ui == 1)
    else if (layer == "safety") active = (v_safety == 1)
    else if (layer == "orchestration") active = (v_orch == 1)
    else if (layer == "orchestration-ui") active = (v_orch == 1 && v_ui == 1)
    else if (layer == "adapter-claude") active = (v_ad_claude == 1)
    else if (layer == "adapter-gemini") active = (v_ad_gemini == 1)
    else {
        printf "scaffold: camada desconhecida no manifest.tsv: %s\n", layer > "/dev/stderr"
        exit 2
    }
    if (!active) next
    src = (layer == "base") ? (assets "/base/" rel) : (assets "/modules/" layer "/" rel)
    print ownership "\t" src "\t" rel
}
' "$manifest" > "$active_list"

# 2. Create parent directories under staging once.
awk -F '\t' -v sd="$stage_dir" '
{
    rel = $3
    n = split(rel, parts, "/")
    if (n > 1) {
        d = sd
        for (i = 1; i < n; i++) d = d "/" parts[i]
        if (!seen[d]++) print d
    }
}
' "$active_list" | while IFS= read -r dir_to_make; do
    [ -d "$dir_to_make" ] || mkdir -p "$dir_to_make"
done

# 3. Render all active files into staging in a single batch awk invocation.
awk -F '\t' \
    -v stage_dir="$stage_dir" \
    -v v_orchestration="$v_orch" \
    -v v_lean="$v_lean" \
    -v v_safety="$v_safety" \
    -v v_ui="$v_ui" \
    -v v_plans_repo="$v_plans_repo" \
    -v v_plans_archive="$v_plans_arch" \
    -v v_plans_ephemeral="$v_plans_ephem" \
    -v v_plans_external="$v_plans_ext" \
    -v v_adapter_claude="$v_ad_claude" \
    -v v_adapter_gemini="$v_ad_gemini" \
    -v v_has_skill_copies="$v_has_copies" '
function trim(s) {
    gsub(/^[[:space:]]+|[[:space:]]+$/, "", s)
    return s
}
function eval_atom(a, src, nr,    neg, val) {
    a = trim(a)
    neg = 0
    if (substr(a, 1, 1) == "!") {
        neg = 1
        a = trim(substr(a, 2))
    }
    if (!(a in vars)) {
        printf "scaffold: variável condicional desconhecida \"%s\" em %s:%d\n", a, src, nr > "/dev/stderr"
        syntax_err = 1
        exit 2
    }
    val = vars[a] + 0
    return neg ? !val : val
}
function eval_and(clause, src, nr,    n, i, parts) {
    n = split(clause, parts, /[[:space:]]+and[[:space:]]+/)
    for (i = 1; i <= n; i++) {
        if (!eval_atom(parts[i], src, nr)) return 0
    }
    return 1
}
function eval_expr(expr, src, nr,    n, i, clauses) {
    expr = trim(expr)
    n = split(expr, clauses, /[[:space:]]+or[[:space:]]+/)
    for (i = 1; i <= n; i++) {
        if (eval_and(clauses[i], src, nr)) return 1
    }
    return 0
}
BEGIN {
    vars["orchestration"] = v_orchestration
    vars["lean"] = v_lean
    vars["safety"] = v_safety
    vars["ui"] = v_ui
    vars["plans_repo"] = v_plans_repo
    vars["plans_archive"] = v_plans_archive
    vars["plans_ephemeral"] = v_plans_ephemeral
    vars["plans_external"] = v_plans_external
    vars["adapter_claude"] = v_adapter_claude
    vars["adapter_gemini"] = v_adapter_gemini
    vars["has_skill_copies"] = v_has_skill_copies
    syntax_err = 0
}
{
    src = $2
    rel = $3
    dst = stage_dir "/" rel

    depth = 0
    active[0] = 1
    had_nonblank = 0
    pending_blank = 0
    nr = 0

    rc = (getline line < src)
    if (rc < 0) {
        printf "scaffold: arquivo ausente no template: %s\n", src > "/dev/stderr"
        syntax_err = 1
        exit 2
    }
    while (rc > 0) {
        nr++
        sub(/\r$/, "", line)
        t = trim(line)

        if (t ~ /^<!--[[:space:]]*kit:if[[:space:]]+.+[[:space:]]*-->$/) {
            expr = t
            sub(/^<!--[[:space:]]*kit:if[[:space:]]+/, "", expr)
            sub(/[[:space:]]*-->$/, "", expr)
            depth++
            cond = eval_expr(expr, src, nr)
            branch_taken[depth] = cond
            active[depth] = (active[depth - 1] && cond) ? 1 : 0
            saw_else[depth] = 0
            rc = (getline line < src)
            continue
        }
        if (t ~ /^#[[:space:]]*kit:if[[:space:]]+.+$/) {
            expr = t
            sub(/^#[[:space:]]*kit:if[[:space:]]+/, "", expr)
            depth++
            cond = eval_expr(expr, src, nr)
            branch_taken[depth] = cond
            active[depth] = (active[depth - 1] && cond) ? 1 : 0
            saw_else[depth] = 0
            rc = (getline line < src)
            continue
        }
        if (t ~ /^<!--[[:space:]]*kit:else[[:space:]]*-->$/ || t ~ /^#[[:space:]]*kit:else$/) {
            if (depth == 0 || saw_else[depth]) {
                printf "scaffold: kit:else inesperado em %s:%d\n", src, nr > "/dev/stderr"
                syntax_err = 1
                exit 2
            }
            saw_else[depth] = 1
            active[depth] = (active[depth - 1] && !branch_taken[depth]) ? 1 : 0
            rc = (getline line < src)
            continue
        }
        if (t ~ /^<!--[[:space:]]*kit:endif[[:space:]]*-->$/ || t ~ /^#[[:space:]]*kit:endif$/) {
            if (depth == 0) {
                printf "scaffold: kit:endif inesperado em %s:%d\n", src, nr > "/dev/stderr"
                syntax_err = 1
                exit 2
            }
            depth--
            rc = (getline line < src)
            continue
        }

        if (active[depth]) {
            if (line ~ /kit:(if|else|endif)/) {
                printf "scaffold: marcador condicional não resolvido em %s:%d\n", src, nr > "/dev/stderr"
                syntax_err = 1
                exit 2
            }
            if (t == "") {
                if (had_nonblank) pending_blank = 1
            } else {
                if (pending_blank) {
                    print "" > dst
                    pending_blank = 0
                }
                print line > dst
                had_nonblank = 1
            }
        }
        rc = (getline line < src)
    }
    close(src)
    if (depth != 0) {
        printf "scaffold: bloco kit:if sem fechamento em %s\n", src > "/dev/stderr"
        syntax_err = 1
        exit 2
    }
    if (!had_nonblank) {
        printf "" > dst
    }
    close(dst)
}
END {
    if (syntax_err) exit 2
}
' "$active_list"

# 4. Batch compute SHA-256 hashes for all staged files.
if command -v sha256sum >/dev/null 2>&1; then
    ( cd "$stage_dir" && find . -type f -exec sha256sum {} + ) > "$stage_hashes"
elif command -v shasum >/dev/null 2>&1; then
    ( cd "$stage_dir" && find . -type f -exec shasum -a 256 {} + ) > "$stage_hashes"
else
    : > "$stage_hashes"
    while IFS="$tab" read -r _ownership _src rel; do
        [ -n "$rel" ] || continue
        h=$(hash_file "$stage_dir/$rel")
        printf '%s  ./%s\n' "$h" "$rel" >> "$stage_hashes"
    done < "$active_list"
fi

awk -F '\t' -v hash_file="$stage_hashes" '
BEGIN {
    while ((getline hline < hash_file) > 0) {
        sub(/\r$/, "", hline)
        h = substr(hline, 1, 64)
        p = substr(hline, 67)
        sub(/^\.\//, "", p)
        hashes[p] = h
    }
    close(hash_file)
}
{
    ownership = $1
    rel = $3
    if (!(rel in hashes)) {
        printf "scaffold: hash ausente para %s\n", rel > "/dev/stderr"
        exit 2
    }
    print ownership "\t" hashes[rel] "\t" rel
}
' "$active_list" > "$stage_meta"

created=0
unchanged=0
updated=0
updatable=0
preserved=0
removed=0
obsolete=0
conflicts=0

conflict() {
    conflicts=$((conflicts + 1))
    echo "conflito: $1 ($2)" >&2
}

lookup_old_entry() {
    awk -F '\t' -v p="$1" '$3 == p { print $1 "\t" $2; found=1; exit } END { if (!found) print "" }' "$old_files"
}

in_stage() {
    awk -F '\t' -v p="$1" '$3 == p { found=1; exit } END { exit !found }' "$stage_meta"
}

ensure_parent_dir() {
    case "$1" in
        */*)
            parent_d=${1%/*}
            [ -d "$parent_d" ] || mkdir -p "$parent_d"
            ;;
    esac
}

cleanup_empty_dirs() {
    case "$1" in
        */*) d=${1%/*} ;;
        *) return 0 ;;
    esac
    while [ "$d" != "$dest_abs" ] && [ "$d" != "$dest_abs/.agents" ] && [ "$d" != "$dest_abs/docs" ] && [ "$d" != "/" ]; do
        rmdir "$d" 2>/dev/null || break
        case "$d" in
            */*) d=${d%/*} ;;
            *) break ;;
        esac
    done
}

echo "perfil: kit=$kit_version mode=$mode safety=$safety ui=$ui plans=$plans adapters=$adapters"

if [ "$op" = new ]; then
    mkdir -p "$dest_abs"
    cp -R "$stage_dir"/. "$dest_abs"/
    cp "$stage_meta" "$manifest_meta"
    created=$(wc -l < "$stage_meta" | tr -d ' ')
elif [ "$op" = into ]; then
    if [ -f "$dest_manifest" ]; then
        echo "aviso: .agents/kit-manifest já existe no destino; considere usar --diff ou --upgrade" >&2
    fi
    mkdir -p "$dest_abs"
    while IFS="$tab" read -r ownership new_hash rel; do
        [ -n "$rel" ] || continue
        src_stage=$stage_dir/$rel
        dst_item=$dest_abs/$rel

        if [ -e "$dst_item" ]; then
            if [ -d "$dst_item" ]; then
                conflict "$rel" "arquivo no kit, diretório no destino"
                printf '%s\t-\t%s\n' "$ownership" "$rel" >> "$manifest_meta"
            elif cmp -s "$src_stage" "$dst_item"; then
                unchanged=$((unchanged + 1))
                printf '%s\t%s\t%s\n' "$ownership" "$new_hash" "$rel" >> "$manifest_meta"
            elif [ "$force" -eq 1 ]; then
                cp "$src_stage" "$dst_item"
                updated=$((updated + 1))
                printf '%s\t%s\t%s\n' "$ownership" "$new_hash" "$rel" >> "$manifest_meta"
            else
                conflict "$rel" "conteúdo diferente"
                printf '%s\t-\t%s\n' "$ownership" "$rel" >> "$manifest_meta"
            fi
            continue
        fi

        ensure_parent_dir "$dst_item"
        cp "$src_stage" "$dst_item"
        created=$((created + 1))
        printf '%s\t%s\t%s\n' "$ownership" "$new_hash" "$rel" >> "$manifest_meta"
    done < "$stage_meta"
else
    # --diff or --upgrade
    if [ "$legacy_adoption" -eq 1 ] && [ "$v_safety" -eq 1 ] && [ -f "$dest_abs/docs/governance/device-safety.md" ]; then
        echo "aviso: docs/governance/device-safety.md detectado; consolide com docs/governance/safety.md para evitar política duplicada" >&2
    fi

    while IFS="$tab" read -r ownership new_hash rel; do
        [ -n "$rel" ] || continue
        src_stage=$stage_dir/$rel
        dst_item=$dest_abs/$rel

        if [ ! -e "$dst_item" ]; then
            if [ "$op" = diff ]; then
                echo "novo: $rel ($ownership)"
                created=$((created + 1))
            else
                ensure_parent_dir "$dst_item"
                cp "$src_stage" "$dst_item"
                echo "criado: $rel"
                created=$((created + 1))
                printf '%s\t%s\t%s\n' "$ownership" "$new_hash" "$rel" >> "$manifest_meta"
            fi
            continue
        fi

        if [ -d "$dst_item" ]; then
            conflict "$rel" "arquivo no kit, diretório no destino"
            printf '%s\t-\t%s\n' "$ownership" "$rel" >> "$manifest_meta"
            continue
        fi

        if cmp -s "$src_stage" "$dst_item"; then
            unchanged=$((unchanged + 1))
            printf '%s\t%s\t%s\n' "$ownership" "$new_hash" "$rel" >> "$manifest_meta"
            continue
        fi

        old_entry=$(lookup_old_entry "$rel")
        old_hash=''
        if [ -n "$old_entry" ]; then
            old_hash=$(printf '%s' "$old_entry" | cut -f2)
        fi
        disk_hash=$(hash_file "$dst_item")

        if [ "$ownership" = owned ]; then
            if [ -n "$old_hash" ] && [ "$old_hash" != "-" ] && [ "$disk_hash" = "$old_hash" ]; then
                if [ "$op" = diff ]; then
                    echo "atualizável: $rel (owned)"
                    updatable=$((updatable + 1))
                else
                    cp "$src_stage" "$dst_item"
                    echo "atualizado: $rel (owned)"
                    updated=$((updated + 1))
                    printf '%s\t%s\t%s\n' "$ownership" "$new_hash" "$rel" >> "$manifest_meta"
                fi
            else
                echo "preservado (owned): $rel"
                preserved=$((preserved + 1))
                printf '%s\t%s\t%s\n' "$ownership" "$new_hash" "$rel" >> "$manifest_meta"
            fi
            continue
        fi

        if [ -n "$old_hash" ] && [ "$old_hash" != "-" ] && [ "$new_hash" = "$old_hash" ]; then
            echo "preservado (customizado, inalterado no kit): $rel"
            preserved=$((preserved + 1))
            printf '%s\t%s\t%s\n' "$ownership" "$new_hash" "$rel" >> "$manifest_meta"
        elif [ -n "$old_hash" ] && [ "$old_hash" != "-" ] && [ "$disk_hash" = "$old_hash" ]; then
            if [ "$op" = diff ]; then
                echo "atualizável: $rel ($ownership)"
                updatable=$((updatable + 1))
            else
                cp "$src_stage" "$dst_item"
                echo "atualizado: $rel"
                updated=$((updated + 1))
                printf '%s\t%s\t%s\n' "$ownership" "$new_hash" "$rel" >> "$manifest_meta"
            fi
        elif [ "$op" = upgrade ] && [ "$force" -eq 1 ]; then
            cp "$src_stage" "$dst_item"
            echo "atualizado (--force): $rel"
            updated=$((updated + 1))
            printf '%s\t%s\t%s\n' "$ownership" "$new_hash" "$rel" >> "$manifest_meta"
        elif [ "$op" = upgrade ] && [ "$force_managed" -eq 1 ] && [ "$ownership" = managed ]; then
            cp "$src_stage" "$dst_item"
            echo "atualizado (--force-managed): $rel"
            updated=$((updated + 1))
            printf '%s\t%s\t%s\n' "$ownership" "$new_hash" "$rel" >> "$manifest_meta"
        elif [ "$op" = upgrade ] && [ "$accept_conflicts" -eq 1 ]; then
            echo "conflito aceito (--accept-conflicts): $rel"
            preserved=$((preserved + 1))
            printf '%s\t%s\t%s\n' "$ownership" "$new_hash" "$rel" >> "$manifest_meta"
        else
            if [ "$legacy_adoption" -eq 1 ]; then
                conflict "$rel" "conteúdo diferente na adoção legado ($ownership)"
            else
                conflict "$rel" "modificado localmente e alterado no kit ($ownership)"
            fi
            if [ -n "$old_hash" ] && [ "$old_hash" != "-" ]; then
                printf '%s\t%s\t%s\n' "$ownership" "$old_hash" "$rel" >> "$manifest_meta"
            else
                printf '%s\t-\t%s\n' "$ownership" "$rel" >> "$manifest_meta"
            fi
        fi
    done < "$stage_meta"

    if [ -s "$old_files" ]; then
        while IFS="$tab" read -r old_own old_hash rel; do
            [ -n "$rel" ] || continue
            in_stage "$rel" && continue
            dst_item=$dest_abs/$rel
            [ -e "$dst_item" ] || continue
            [ -d "$dst_item" ] && continue
            disk_hash=$(hash_file "$dst_item")
            if [ "$old_hash" != "-" ] && [ "$disk_hash" = "$old_hash" ]; then
                if [ "$op" = upgrade ] && [ "$prune" -eq 1 ]; then
                    rm -f "$dst_item"
                    cleanup_empty_dirs "$dst_item"
                    echo "removido: $rel"
                    removed=$((removed + 1))
                else
                    echo "obsoleto (removível com --prune): $rel"
                    obsolete=$((obsolete + 1))
                    printf '%s\t%s\t%s\n' "$old_own" "$old_hash" "$rel" >> "$manifest_meta"
                fi
            elif [ "$op" = upgrade ] && [ "$prune" -eq 1 ] && [ "$force" -eq 1 ]; then
                rm -f "$dst_item"
                cleanup_empty_dirs "$dst_item"
                echo "removido (--force): $rel"
                removed=$((removed + 1))
            elif [ "$op" = upgrade ] && [ "$accept_conflicts" -eq 1 ]; then
                echo "obsoleto mantido (--accept-conflicts): $rel"
                preserved=$((preserved + 1))
            else
                conflict "$rel" "obsoleto e modificado localmente (revisão manual)"
                printf '%s\t%s\t%s\n' "$old_own" "${old_hash:--}" "$rel" >> "$manifest_meta"
            fi
        done < "$old_files"
    fi

    if [ "$legacy_adoption" -eq 1 ]; then
        for leg_rel in \
            docs/templates/business-rule.md \
            docs/templates/functional-requirement.md \
            docs/templates/non-functional-requirement.md \
            docs/templates/vision.md \
            docs/plans/roadmap.md
        do
            if [ -e "$dest_abs/$leg_rel" ]; then
                echo "obsoleto (legado v0.1): $leg_rel"
                obsolete=$((obsolete + 1))
            fi
        done
    fi

    # Check generated adapter skill folders when an adapter was turned off.
    for pair in "claude:$v_ad_claude:.claude" "gemini:$v_ad_gemini:.gemini"; do
        ad_name=${pair%%:*}
        rest=${pair#*:}
        ad_active=${rest%%:*}
        ad_dir=${rest#*:}
        case ",$old_adapters," in
            *,"$ad_name",*) had_ad=1 ;;
            *) had_ad=0 ;;
        esac
        if [ "$had_ad" -eq 1 ] && [ "$ad_active" -eq 0 ] && [ -d "$dest_abs/$ad_dir/skills" ]; then
            if [ "$op" = upgrade ] && [ "$prune" -eq 1 ]; then
                rm -rf "$dest_abs/$ad_dir/skills"
                rmdir "$dest_abs/$ad_dir" 2>/dev/null || true
                echo "removido: $ad_dir/skills"
                removed=$((removed + 1))
            else
                echo "obsoleto (removível com --prune): $ad_dir/skills"
                obsolete=$((obsolete + 1))
            fi
        fi
    done
fi

if [ "$op" = diff ]; then
    echo "resumo (diff): $created novo(s), $updatable atualizável(is), $unchanged inalterado(s), $preserved preservado(s), $obsolete obsoleto(s), $conflicts conflito(s)"
    if [ "$strict" -eq 1 ] && [ "$conflicts" -gt 0 ]; then
        exit 1
    fi
    exit 0
fi

mkdir -p "$dest_abs/.agents"
{
    echo "# Gerado por project-setup (scaffold.sh). Não edite manualmente."
    echo "KIT_VERSION=$kit_version"
    echo "KIT_MODE=$mode"
    echo "KIT_SAFETY=$safety"
    echo "KIT_UI=$ui"
    echo "KIT_PLANS=$plans"
    echo "KIT_ADAPTERS=$adapters"
    awk -F '\t' '{ print "FILE\t" $1 "\t" $2 "\t" $3 }' "$manifest_meta"
} > "$dest_manifest"

# Executable bits are not guaranteed by every copy, so enforce them.
if [ -d "$dest_abs/scripts" ]; then
    chmod +x "$dest_abs/scripts/"*.sh 2>/dev/null || true
fi
if [ -f "$dest_abs/.githooks/pre-commit" ]; then
    chmod +x "$dest_abs/.githooks/pre-commit" 2>/dev/null || true
fi

if [ "$git_init" -eq 1 ] && [ ! -d "$dest_abs/.git" ]; then
    command -v git >/dev/null 2>&1 || fail "git não encontrado para --git-init"
    git init -q "$dest_abs"
    echo "git: repositório inicializado"
fi

if [ "$no_hook" -eq 0 ]; then
    if [ -d "$dest_abs/.git" ]; then
        git -C "$dest_abs" config core.hooksPath .githooks
        echo "hook: core.hooksPath=.githooks"
    else
        echo "hook: destino não é repositório Git; ative com git config core.hooksPath .githooks"
    fi
fi

if [ -f "$dest_abs/scripts/sync-agent-adapters.sh" ] && [ -d "$dest_abs/.agents/skills" ]; then
    ( cd "$dest_abs" && sh scripts/sync-agent-adapters.sh )
fi

if [ -f "$dest_abs/scripts/check-docs.sh" ]; then
    if ! ( cd "$dest_abs" && sh scripts/check-docs.sh ); then
        echo "aviso: sh scripts/check-docs.sh falhou no destino; verifique links e artefatos" >&2
    fi
fi

if command -v grep >/dev/null 2>&1; then
    placeholders=$(grep -rl -E '\{\{[A-Z_][A-Z0-9_]*\}\}' \
        --exclude-dir=.git --exclude-dir=.claude --exclude-dir=.gemini "$dest_abs" 2>/dev/null | wc -l | tr -d ' ')
    echo "placeholders: $placeholders arquivo(s) para a skill project-setup preencher"
fi

echo "resumo: $created criado(s), $unchanged inalterado(s), $updated atualizado(s), $preserved preservado(s), $removed removido(s), $obsolete obsoleto(s), $conflicts conflito(s)"
if [ "$strict" -eq 1 ] && [ "$conflicts" -gt 0 ]; then
    exit 1
fi
exit 0
