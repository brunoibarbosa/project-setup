#!/bin/sh
# Checks the documentation tree:
#   - every relative Markdown link points to an existing file or directory;
#   - every artifact file is named PREFIX-NNN-slug.md and its frontmatter id matches the name;
#   - no artifact id is used twice.
#
#   scripts/check-docs.sh
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"

status=0

# Markdown files: tracked and untracked (but not ignored) in a git repository; otherwise every
# Markdown file outside build and dependency folders. A new document is checked before its first commit.
list_md() {
    if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        git ls-files '*.md'
        git ls-files --others --exclude-standard '*.md'
    else
        find . \
            \( -name .git -o -name node_modules -o -name target -o -name dist -o -name build \) -prune -o \
            -name '*.md' -print | sed 's|^\./||'
    fi
}

list_docs() {
    if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        git ls-files 'docs'
        git ls-files --others --exclude-standard 'docs'
    else
        find docs -name '*.md' -print 2>/dev/null
    fi
}

md_files=$(list_md)

# 1. Relative Markdown links resolve. Anchors, external URLs and empty targets are ignored.
#    Paths with spaces are not used in this repository, so a newline-separated list is enough.
for f in $md_files; do
    dir=$(dirname "$f")
    broken=$(grep -oE '\]\([^)]+\)' "$f" | sed -E 's/^\]\(//; s/\)$//' | while IFS= read -r link; do
        case "$link" in
            http://*|https://*|mailto:*|'#'*) continue ;;
        esac
        target=${link%%#*}
        [ -z "$target" ] && continue
        [ -e "$dir/$target" ] || printf 'broken link: %s -> %s\n' "$f" "$link"
    done)
    if [ -n "$broken" ]; then
        printf '%s\n' "$broken" >&2
        status=1
    fi
done

# 2. Artifact file names and frontmatter ids agree, and ids are unique.
doc_files=$(list_docs)
seen=' '
for f in $(printf '%s\n' "$doc_files" | grep '\.md$'); do
    base=${f##*/}
    [ "$base" = README.md ] && continue
    case "$base" in
        ADR-*|SPEC-*|PLAN-*|VAL-*|FR-*|NFR-*|RULE-*|RES-*) ;;
        *) continue ;;
    esac
    if ! printf '%s' "$base" | grep -qE '^(ADR|SPEC|PLAN|VAL|FR|NFR|RULE|RES)-[0-9]+-[a-z0-9-]+\.md$'; then
        printf 'artifact file name: %s (expected PREFIX-NNN-slug.md)\n' "$f" >&2
        status=1
        continue
    fi
    id=$(printf '%s' "$base" | grep -oE '^(ADR|SPEC|PLAN|VAL|FR|NFR|RULE|RES)-[0-9]+')
    fm=$(grep -m1 '^id:' "$f" | sed -E 's/^id:[[:space:]]*//')
    if [ "$fm" != "$id" ]; then
        printf 'artifact id: %s has frontmatter id "%s", expected %s\n' "$f" "$fm" "$id" >&2
        status=1
    fi
    case "$seen" in
        *" $id "*)
            printf 'duplicate artifact id: %s (%s)\n' "$id" "$f" >&2
            status=1
            ;;
        *) seen="$seen$id " ;;
    esac
done

if [ "$status" -eq 0 ]; then
    echo "docs: links and artifact ids OK"
fi
exit "$status"
