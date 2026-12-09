#!/bin/sh
# Creates the project structure from the template bundled with this skill.
#
#   scripts/scaffold.sh --new <dir> [--git-init] [--no-hook]
#   scripts/scaffold.sh --into <dir> [--force] [--strict] [--no-hook]
#
# --new       destination must not exist or be empty; copies the whole template.
# --into      merges the template into an existing directory; never overwrites unless --force.
# --force     overwrites files whose content differs (only files; type conflicts are reported).
# --strict    exits 1 when there is any conflict (default: reports and exits 0).
# --git-init  initializes a git repository in the destination (only with --new).
# --no-hook   does not set core.hooksPath in the destination repository.
#
# The script never commits, never touches the main branch and never runs verify.sh
# (the destination has no scripts/verify.conf yet). It does not copy the skill itself
# into the project. After copying, it synchronizes the agent adapters and runs the
# documentation checks when they are available.
set -eu

root=$(cd "$(dirname "$0")/.." && pwd -P)
template=$root/assets/template
[ -d "$template" ] || {
    echo "scaffold: template não encontrado em $template" >&2
    exit 1
}

mode=''
dest=''
force=0
strict=0
no_hook=0
git_init=0

usage() {
    status=${1:-2}
    cat <<'EOF'
usage: scripts/scaffold.sh --new <dir> [--git-init] [--no-hook]
       scripts/scaffold.sh --into <dir> [--force] [--strict] [--no-hook]

  --new <dir>   create the structure in a new (empty or absent) directory
  --into <dir>  apply the structure to an existing directory without overwriting
  --force       overwrite files whose content differs (use with --into)
  --strict      exit 1 when there are conflicts
  --git-init    initialize a git repository in the new directory
  --no-hook     do not set core.hooksPath in the destination repository
  -h, --help    show this help
EOF
    exit "$status"
}

fail() {
    echo "scaffold: $*" >&2
    exit 1
}

while [ "$#" -gt 0 ]; do
    case "$1" in
        --new)
            [ "$#" -ge 2 ] || fail "--new exige um diretório"
            [ -z "$mode" ] || fail "escolha apenas um modo (--new ou --into)"
            mode=new
            dest=$2
            shift 2
            ;;
        --into)
            [ "$#" -ge 2 ] || fail "--into exige um diretório"
            [ -z "$mode" ] || fail "escolha apenas um modo (--new ou --into)"
            mode=into
            dest=$2
            shift 2
            ;;
        --force)
            force=1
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

[ -n "$mode" ] || usage
[ -n "$dest" ] || fail "informe o diretório de destino"

if [ "$mode" = into ] && [ "$git_init" -eq 1 ]; then
    fail "--git-init só se aplica a --new"
fi

case "$dest" in
    /*) dest_abs=$dest ;;
    *) dest_abs=$(pwd)/$dest ;;
esac

dest_parent=$(dirname "$dest_abs")
mkdir -p "$dest_parent"
dest_parent=$(cd "$dest_parent" && pwd -P)
dest_abs=$dest_parent/$(basename "$dest_abs")

case "$dest_abs/" in
    "$root"/*) fail "o destino não pode ficar dentro da skill" ;;
esac
[ "$dest_abs" = "$root" ] && fail "o destino é o próprio diretório da skill"

if [ "$mode" = new ]; then
    if [ -e "$dest_abs" ]; then
        [ -d "$dest_abs" ] || fail "o destino existe e não é um diretório: $dest_abs"
        [ -z "$(ls -A "$dest_abs")" ] || fail "o destino não está vazio: $dest_abs"
    fi
else
    [ ! -e "$dest_abs" ] || [ -d "$dest_abs" ] || fail "o destino existe e não é um diretório: $dest_abs"
fi

mkdir -p "$dest_abs"

created=0
unchanged=0
updated=0
conflicts=0

conflict() {
    conflicts=$((conflicts + 1))
    echo "conflito: $1 ($2)" >&2
}

# Flat file list: avoids recursive variables and keeps the summary counters in this shell.
list=$(mktemp)
trap 'rm -f "$list"' 0 HUP INT TERM
(
    cd "$template"
    find . \( -name .git -o -name .DS_Store \) -prune -o \
        -type f -print
) > "$list"

while IFS= read -r rel; do
    rel=${rel#./}
    src_item=$template/$rel
    dst_item=$dest_abs/$rel

    if [ -e "$dst_item" ]; then
        if [ -d "$dst_item" ]; then
            conflict "$rel" "arquivo no kit, diretório no destino"
        elif cmp -s "$src_item" "$dst_item"; then
            unchanged=$((unchanged + 1))
        elif [ "$force" -eq 1 ]; then
            cp "$src_item" "$dst_item"
            updated=$((updated + 1))
        else
            conflict "$rel" "conteúdo diferente"
        fi
        continue
    fi

    mkdir -p "$(dirname "$dst_item")"
    cp "$src_item" "$dst_item"
    created=$((created + 1))
done < "$list"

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

if [ -f "$dest_abs/scripts/sync-agent-adapters.sh" ]; then
    ( cd "$dest_abs" && sh scripts/sync-agent-adapters.sh )
fi

if [ -f "$dest_abs/scripts/check-docs.sh" ]; then
    if ! ( cd "$dest_abs" && sh scripts/check-docs.sh ); then
        echo "aviso: scripts/check-docs.sh falhou no destino; verifique links e IDs de artefatos" >&2
    fi
fi

if command -v grep >/dev/null 2>&1; then
    placeholders=$(grep -rl -E '\{\{[A-Z_][A-Z0-9_]*\}\}' \
        --exclude-dir=.git --exclude-dir=.claude "$dest_abs" 2>/dev/null | wc -l | tr -d ' ')
    echo "placeholders: $placeholders arquivo(s) para a skill project-setup preencher"
fi

echo "resumo: $created criado(s), $unchanged inalterado(s), $updated atualizado(s), $conflicts conflito(s)"

if [ "$strict" -eq 1 ] && [ "$conflicts" -gt 0 ]; then
    exit 1
fi

exit 0
