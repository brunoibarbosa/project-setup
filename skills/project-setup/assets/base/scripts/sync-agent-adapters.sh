#!/bin/sh
# Generates the tool-specific copies of the agent skills from their single source in .agents/skills.
#
#   sh scripts/sync-agent-adapters.sh           regenerate the copies
#   sh scripts/sync-agent-adapters.sh --check   exit 1 if any copy is out of date or a reserved name is in use
#
# Only tools that require a dedicated copy outside .agents/skills get one (Claude Code / Gemini CLI).
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
src="$root/.agents/skills"
targets=""
# kit:if adapter_claude
targets="$targets .claude/skills"
# kit:endif
# kit:if adapter_gemini
targets="$targets .gemini/skills"
# kit:endif

# Names that tools interpret inside .agents/ (see .agents/README.md, "Nomes reservados").
reserved="AGENTS.md GEMINI.md rules rules.json agents workflows plugins hooks.json mcp_config.json"

case "$#:${1:-}" in
    0:) check=0 ;;
    1:--check) check=1 ;;
    *)
        echo "usage: sh scripts/sync-agent-adapters.sh [--check]" >&2
        exit 2
        ;;
esac

# The README placed in each generated copy.
generated_readme() {
    echo "# Gerado: não edite"
    echo
    echo "Cópia de \`.agents/skills/\`, gerada por \`sh scripts/sync-agent-adapters.sh\`. Edite a fonte e execute o script."
}

tmp_dir=$(mktemp -d)
trap 'rm -rf "$tmp_dir"' 0 HUP INT TERM

check_copy() {
    src_dir=$1
    dst_dir=$2
    [ -d "$src_dir" ] || return 1
    [ -d "$dst_dir" ] || return 1
    [ -f "$dst_dir/README.md" ] || return 1

    generated_readme > "$tmp_dir/expected_readme.md"
    cmp -s "$tmp_dir/expected_readme.md" "$dst_dir/README.md" || return 1

    # Compare every file inside .agents/skills against the copy, excluding only the root generated README.md.
    ( cd "$src_dir" && find . -type f | sed 's|^\./||' | sort ) > "$tmp_dir/src_files.txt"
    ( cd "$dst_dir" && find . -type f ! -path './README.md' | sed 's|^\./||' | sort ) > "$tmp_dir/dst_files.txt"
    cmp -s "$tmp_dir/src_files.txt" "$tmp_dir/dst_files.txt" || return 1

    while IFS= read -r rel; do
        [ -n "$rel" ] || continue
        cmp -s "$src_dir/$rel" "$dst_dir/$rel" || return 1
    done < "$tmp_dir/src_files.txt"
    return 0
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
        if ! check_copy "$src" "$dst"; then
            echo "out of date: $target (run sh scripts/sync-agent-adapters.sh)" >&2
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
