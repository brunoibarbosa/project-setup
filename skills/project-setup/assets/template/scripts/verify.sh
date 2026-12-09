#!/bin/sh
# Runs the project checks of docs/governance/coding-standards.md ("Verificações").
#
#   scripts/verify.sh                      formatting, lint and full tests: before integrating
#   scripts/verify.sh -- <test args>       formatting, lint and scoped tests: for isolated tasks
#   scripts/verify.sh --staged             formatting and lint, only when staged changes touch code;
#                                          Markdown changes also run scripts/check-docs.sh
#
# Commands come from scripts/verify.conf (copy from scripts/verify.conf.example).
# The checks run on the working tree, not on the staged snapshot.
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"

conf="$root/scripts/verify.conf"
if [ ! -f "$conf" ]; then
    echo "verify: scripts/verify.conf não existe; crie a partir de scripts/verify.conf.example" >&2
    exit 1
fi
. "$conf"

for name in FMT_CMD LINT_CMD TEST_CMD; do
    eval "value=\${$name:-}"
    case "$value" in
        ""|"<"*)
            echo "verify: preencha $name em scripts/verify.conf (ver scripts/verify.conf.example)" >&2
            exit 1
            ;;
    esac
done

: "${CODE_PATHS:=^(src/|tests/)}"
: "${SCOPED_TEST_CMD:=}"

run() {
    echo "verify: $*"
    if ! sh -c "$*"; then
        echo "verify: falhou: $*" >&2
        exit 1
    fi
}

staged=0
scoped=0
if [ "$#" -eq 1 ] && [ "$1" = "--staged" ]; then
    staged=1
elif [ "$#" -ge 2 ] && [ "$1" = "--" ]; then
    scoped=1
    shift
elif [ "$#" -ne 0 ]; then
    echo "usage: scripts/verify.sh [--staged | -- <test args...>]" >&2
    exit 2
fi

if [ "$staged" -eq 1 ]; then
    # Captured first so that a git failure stops the script (set -e) instead of skipping the checks.
    staged_files=$(git diff --cached --name-only --no-renames)
    if printf '%s\n' "$staged_files" | grep -qE '\.md$'; then
        run "$root/scripts/check-docs.sh"
    fi
    if ! printf '%s\n' "$staged_files" | grep -qE "$CODE_PATHS"; then
        echo "verify: nenhuma mudança de código no commit; verificações dispensadas"
        exit 0
    fi
fi

run "$FMT_CMD"
run "$LINT_CMD"

if [ "$staged" -eq 1 ]; then
    echo "verify: formatação e lint passaram; os testes rodam com scripts/verify.sh antes de entregar e de integrar"
    exit 0
fi

if [ "$scoped" -eq 1 ]; then
    if [ -n "$SCOPED_TEST_CMD" ]; then
        run "$SCOPED_TEST_CMD $*"
    else
        run "$TEST_CMD $*"
    fi
    echo "verify: verificações no escopo indicado passaram; a suíte completa roda na integração"
    exit 0
fi

run "$TEST_CMD"

echo "verify: todas as verificações passaram"
