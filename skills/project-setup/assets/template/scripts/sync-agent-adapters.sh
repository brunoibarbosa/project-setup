#!/bin/sh
# Generates the tool-specific copies of the agent skills from their single source in .agents/skills.
#
#   scripts/sync-agent-adapters.sh           regenerate the copies
#   scripts/sync-agent-adapters.sh --check   exit 1 if any copy is out of date or a reserved name is in use
#
# Only tools that cannot read .agents/skills directly get a copy. Today that is Claude Code (.claude/skills).
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
src="$root/.agents/skills"
targets=".claude/skills"

# Names that tools interpret inside .agents/ (see .agents/README.md, "Nomes reservados").
reserved="AGENTS.md GEMINI.md rules rules.json agents workflows plugins hooks.json mcp_config.json"

case "$#:${1:-}" in
    0:) check=0 ;;
    1:--check) check=1 ;;
    *)
        echo "usage: scripts/sync-agent-adapters.sh [--check]" >&2
        exit 2
        ;;
esac

# The README placed in each generated copy.
generated_readme() {
    echo "# Gerado: não edite"
    echo
    echo "Cópia de \`.agents/skills/\`, gerada por \`scripts/sync-agent-adapters.sh\`. Edite a fonte e execute o script."
}

status=0

if [ "$check" -eq 1 ]; then
    for name in $reserved; do
        if [ -e "$root/.agents/$name" ]; then
            echo "reserved name in use: .agents/$name (see .agents/README.md)" >&2
            status=1
        fi
    done
fi

for target in $targets; do
    dst="$root/$target"
    if [ "$check" -eq 1 ]; then
        # The copy is the source plus one generated README at its root, nothing else.
        if ! diff -r -x README.md "$src" "$dst" >/dev/null 2>&1 \
            || ! generated_readme | diff - "$dst/README.md" >/dev/null 2>&1; then
            echo "out of date: $target (run scripts/sync-agent-adapters.sh)" >&2
            status=1
        fi
        continue
    fi
    rm -rf "$dst"
    mkdir -p "$dst"
    cp -R "$src"/. "$dst"/
    generated_readme > "$dst/README.md"
    echo "updated: $target"
done

exit "$status"
