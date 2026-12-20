#!/bin/sh
# Checks the documentation tree:
#   - every relative Markdown link (outside fenced code blocks, comments and inline code) resolves;
#   - vision.md declares unique objectives (O1, O2...) referenced by metrics and requirements;
#   - consolidated product docs (requirements.md, rules.md) declare unique FR/NFR/RULE ids and valid Especificações refs;
#   - every numbered artifact file (ADR, SPEC, PLAN, RES, VAL, or legacy FR/NFR/RULE) matches PREFIX-NNN-slug.md;
#   - every numbered artifact has valid YAML frontmatter (id, title, created, updated, status, superseded_by);
#   - PLAN statuses match their directory (docs/plans/active vs docs/plans/completed);
#   - all artifact ids are unique and every id referenced in related/superseded_by/Especificações exists;
#   - VAL reports declare type manual or real-environment, when the field is present.
# Warnings (printed, never fail the check):
#   - numbered artifact outside its expected folder (ADR in docs/architecture/adr/, SPEC in docs/specs/,
#     RES in docs/knowledge/research/, VAL in docs/quality/validations/, PLAN in docs/plans/);
#   - Approved or Implemented SPEC with a heading about open or pending questions;
#   - SPEC longer than SPEC_MAX_LINES (default 800; 0 disables).
# Optional settings come from scripts/check-docs.conf (project-owned, not managed by the kit), e.g. SPEC_MAX_LINES=1200.
#
#   sh scripts/check-docs.sh             checks above
#   sh scripts/check-docs.sh --release   also fails on SPECs still Approved (approved but not Implemented);
#                                        SPECs deliberately left out of the release go in
#                                        CHECK_DOCS_RELEASE_ALLOW="SPEC-012 SPEC-015"
set -eu

release=0
if [ "$#" -eq 1 ] && [ "$1" = "--release" ]; then
    release=1
elif [ "$#" -ne 0 ]; then
    echo "usage: sh scripts/check-docs.sh [--release]" >&2
    exit 2
fi

root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"

SPEC_MAX_LINES=800
if [ -f scripts/check-docs.conf ]; then
    . ./scripts/check-docs.conf
    SPEC_MAX_LINES=$(printf '%s' "$SPEC_MAX_LINES" | tr -d '\r')
fi
case "$SPEC_MAX_LINES" in
    ''|*[!0-9]*)
        echo "check-docs: SPEC_MAX_LINES must be a non-negative integer (scripts/check-docs.conf)" >&2
        exit 2
        ;;
esac

warn() {
    printf 'warning: %s\n' "$*" >&2
}

tmp_dir=$(mktemp -d)
trap 'rm -rf "$tmp_dir"' 0 HUP INT TERM

md_list="$tmp_dir/md_files.txt"
doc_list="$tmp_dir/doc_files.txt"
known_ids="$tmp_dir/known_ids.txt"
known_objectives="$tmp_dir/known_objectives.txt"
spec_status_file="$tmp_dir/spec_status.tsv"
: > "$spec_status_file"
refs_file="$tmp_dir/refs.txt"
obj_refs_file="$tmp_dir/obj_refs.txt"
: > "$known_ids"
: > "$known_objectives"
: > "$refs_file"
: > "$obj_refs_file"

tab=$(printf '\t')
status=0

# Markdown files: tracked and untracked (but not ignored) in a git repository; otherwise every
# Markdown file outside build and dependency folders.
list_md() {
    if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        {
            git -c core.quotePath=false ls-files -- '*.md'
            git -c core.quotePath=false ls-files --others --exclude-standard -- '*.md'
        } | awk 'NF && !seen[$0]++'
    else
        find . \
            \( -name .git -o -name node_modules -o -name target -o -name dist -o -name build \) -prune -o \
            -type f -name '*.md' -print | sed 's|^\./||' | awk 'NF && !seen[$0]++'
    fi
}

list_docs() {
    if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        {
            git -c core.quotePath=false ls-files -- 'docs'
            git -c core.quotePath=false ls-files --others --exclude-standard -- 'docs'
        } | grep '\.md$' | awk 'NF && !seen[$0]++' || true
    else
        find docs -type f -name '*.md' -print 2>/dev/null | awk 'NF && !seen[$0]++' || true
    fi
}

list_md > "$md_list"
list_docs > "$doc_list"

# Strip fenced code blocks (``` or ~~~), HTML comments (<!-- ... -->) and optionally inline code (`...`).
strip_md_noise() {
    strip_inline=${2:-1}
    awk -v strip_inline="$strip_inline" '
    BEGIN { fence = ""; in_comment = 0 }
    {
        line = $0
        sub(/\r$/, "", line)

        if (fence != "") {
            if (line ~ ("^[[:space:]]*" fence "[[:space:]]*$")) {
                fence = ""
            }
            print ""
            next
        }
        if (line ~ /^[[:space:]]*```/) {
            fence = "```"
            print ""
            next
        }
        if (line ~ /^[[:space:]]*~~~/) {
            fence = "~~~"
            print ""
            next
        }

        out = ""
        while (length(line) > 0) {
            if (in_comment) {
                pos = index(line, "-->")
                if (pos == 0) {
                    line = ""
                } else {
                    line = substr(line, pos + 3)
                    in_comment = 0
                }
            } else {
                pos = index(line, "<!--")
                if (pos == 0) {
                    out = out line
                    line = ""
                } else {
                    out = out substr(line, 1, pos - 1)
                    rest = substr(line, pos + 4)
                    endpos = index(rest, "-->")
                    if (endpos == 0) {
                        in_comment = 1
                        line = ""
                    } else {
                        line = substr(rest, endpos + 3)
                    }
                }
            }
        }
        if (strip_inline == 1) {
            gsub(/`[^`]*`/, "", out)
        }
        print out
    }
    ' "$1"
}

# 1. Relative Markdown links resolve (single batch awk pass over all Markdown files).
all_links="$tmp_dir/all_links.tsv"
awk '
{
    f = $0
    if (f == "") next
    fence = ""
    in_comment = 0
    while ((getline line < f) > 0) {
        sub(/\r$/, "", line)
        if (fence != "") {
            if (line ~ ("^[[:space:]]*" fence "[[:space:]]*$")) fence = ""
            continue
        }
        if (line ~ /^[[:space:]]*```/) { fence = "```"; continue }
        if (line ~ /^[[:space:]]*~~~/) { fence = "~~~"; continue }

        out = ""
        while (length(line) > 0) {
            if (in_comment) {
                pos = index(line, "-->")
                if (pos == 0) {
                    line = ""
                } else {
                    line = substr(line, pos + 3)
                    in_comment = 0
                }
            } else {
                pos = index(line, "<!--")
                if (pos == 0) {
                    out = out line
                    line = ""
                } else {
                    out = out substr(line, 1, pos - 1)
                    rest = substr(line, pos + 4)
                    endpos = index(rest, "-->")
                    if (endpos == 0) {
                        in_comment = 1
                        line = ""
                    } else {
                        line = substr(rest, endpos + 3)
                    }
                }
            }
        }
        gsub(/`[^`]*`/, "", out)
        while (match(out, /\]\([^)]+\)/)) {
            raw = substr(out, RSTART + 2, RLENGTH - 3)
            out = substr(out, RSTART + RLENGTH)
            sub(/[[:space:]]+"[^"]*"$/, "", raw)
            if (substr(raw, 1, 1) == "<" && substr(raw, length(raw), 1) == ">") {
                raw = substr(raw, 2, length(raw) - 2)
            }
            if (raw == "" || raw ~ /^(http|https):\/\// || raw ~ /^mailto:/ || raw ~ /^#/) continue
            target = raw
            sub(/#.*$/, "", target)
            if (target == "") continue
            print f "\t" raw "\t" target
        }
    }
    close(f)
}
' "$md_list" > "$all_links"

while IFS="$tab" read -r f link target; do
    [ -n "$f" ] || continue
    case "$f" in
        */*) dir=${f%/*} ;;
        *) dir=. ;;
    esac
    if [ ! -e "$dir/$target" ]; then
        printf 'broken link: %s -> %s\n' "$f" "$link" >&2
        status=1
    fi
done < "$all_links"

# 2a. Extract objectives (O1, O2...) from vision.md and references in "Métricas de sucesso".
if [ -f "docs/product/vision.md" ]; then
    vis_tmp="$tmp_dir/vision_items.tsv"
    strip_md_noise "docs/product/vision.md" 0 | awk '
    function trim(s) {
        gsub(/^[[:space:]]+|[[:space:]]+$/, "", s)
        while (s ~ /^(\*\*|`)/ || s ~ /(\*\*|`)$/) {
            sub(/^(\*\*|`)/, "", s)
            sub(/(\*\*|`)$/, "", s)
            gsub(/^[[:space:]]+|[[:space:]]+$/, "", s)
        }
        return s
    }
    function split_table(ln, arr,    t) {
        t = ln
        gsub(/\\\|/, "\001", t)
        return split(t, arr, "|")
    }
    function emit_obj_refs(ctx, text,    p, tok) {
        p = " " text " "
        while (match(p, /[^A-Za-z0-9_-]O[0-9]+[^A-Za-z0-9_-]/)) {
            tok = substr(p, RSTART + 1, RLENGTH - 2)
            print "REF\tdocs/product/vision.md\t" ctx "\t" tok
            p = substr(p, RSTART + RLENGTH - 1)
        }
    }
    BEGIN { sec = "" }
    {
        line = $0
        if (line ~ /^##[[:space:]]+[Oo]bjetivos([[:space:]]|$)/) { sec = "objectives"; next }
        if (line ~ /^##[[:space:]]+[Mm](é|e|É|E)tricas([[:space:]]|$)/) { sec = "metrics"; next }
        if (line ~ /^##[[:space:]]/) { sec = ""; next }

        if (sec == "objectives") {
            if (line ~ /^\|/) {
                if (line ~ /^\|[[:space:]:|-]+$/) next
                n = split_table(line, cols)
                c1 = (n >= 2 ? trim(cols[2]) : "")
                if (c1 ~ /^O[0-9]+$/) {
                    print "DECL\t" c1
                }
            } else if (line ~ /^###+[[:space:]]+(\*\*|`)*O[0-9]+(\*\*|`)*([[:space:]]|$|—|-|:)/) {
                sub(/^###+[[:space:]]+(\*\*|`)*/, "", line)
                match(line, /^O[0-9]+/)
                print "DECL\t" substr(line, RSTART, RLENGTH)
            } else if (line ~ /^[[:space:]]*[-*][[:space:]]+(\*\*|`)*O[0-9]+(\*\*|`)*([[:space:]]|$|:|-|—)/) {
                match(line, /O[0-9]+/)
                print "DECL\t" substr(line, RSTART, RLENGTH)
            }
        } else if (sec == "metrics") {
            if (line ~ /^\|/ && line !~ /^\|[[:space:]:|-]+$/) {
                n = split_table(line, cols)
                if (n >= 3) {
                    c1 = trim(cols[2])
                    if (c1 != "" && c1 !~ /^[Oo]bjetivo$/) {
                        emit_obj_refs("Métricas de sucesso", cols[2])
                    }
                }
            }
        }
    }
    ' > "$vis_tmp"
    while IFS="$tab" read -r kind a b c; do
        [ -n "$kind" ] || continue
        if [ "$kind" = "DECL" ]; then
            if grep -Fxq "$a" "$known_objectives" 2>/dev/null; then
                printf 'duplicate objective: %s (docs/product/vision.md)\n' "$a" >&2
                status=1
            else
                printf '%s\n' "$a" >> "$known_objectives"
            fi
        elif [ "$kind" = "REF" ]; then
            printf '%s\t%s\t%s\n' "$a" "$b" "$c" >> "$obj_refs_file"
        fi
    done < "$vis_tmp"
fi

# 2b. Extract and verify uniqueness of FR/NFR/RULE ids plus Objective/Especificações references.
while IFS= read -r f; do
    [ -f "$f" ] || continue
    case "$f" in
        docs/product/requirements.md|docs/product/rules.md|docs/product/requirements/*.md|docs/product/rules/*.md)
            ;;
        *) continue ;;
    esac
    prod_tmp="$tmp_dir/prod_items.tsv"
    strip_md_noise "$f" 0 | awk -v file="$f" '
    function trim(s) {
        gsub(/^[[:space:]]+|[[:space:]]+$/, "", s)
        while (s ~ /^(\*\*|`)/ || s ~ /(\*\*|`)$/) {
            sub(/^(\*\*|`)/, "", s)
            sub(/(\*\*|`)$/, "", s)
            gsub(/^[[:space:]]+|[[:space:]]+$/, "", s)
        }
        return s
    }
    function split_table(ln, arr,    t) {
        t = ln
        gsub(/\\\|/, "\001", t)
        return split(t, arr, "|")
    }
    function emit_obj_refs(ctx, text,    p, tok) {
        p = " " text " "
        while (match(p, /[^A-Za-z0-9_-]O[0-9]+[^A-Za-z0-9_-]/)) {
            tok = substr(p, RSTART + 1, RLENGTH - 2)
            print "OBJREF\t" file "\t" ctx "\t" tok
            p = substr(p, RSTART + RLENGTH - 1)
        }
    }
    function emit_art_refs(ctx, text,    p, tok) {
        p = " " text " "
        while (match(p, /[^A-Za-z0-9_-](ADR|SPEC|PLAN|RES|VAL|FR|NFR|RULE)-[0-9]+[^A-Za-z0-9_-]/)) {
            tok = substr(p, RSTART + 1, RLENGTH - 2)
            print "IDREF\t" file "\t" ctx "\t" tok
            p = substr(p, RSTART + RLENGTH - 1)
        }
    }
    BEGIN { obj_col = 0; spec_col = 0; cur_item = "" }
    {
        line = $0
        if (line ~ /^##[[:space:]]/) {
            obj_col = 0; spec_col = 0; cur_item = ""
            next
        }
        if (line ~ /^###+[[:space:]]+(\*\*|`)*(FR|NFR|RULE)-[0-9]+(\*\*|`)*([[:space:]]|$|—|-|:)/) {
            obj_col = 0; spec_col = 0
            sub(/^###+[[:space:]]+(\*\*|`)*/, "", line)
            match(line, /^(FR|NFR|RULE)-[0-9]+/)
            cur_item = substr(line, RSTART, RLENGTH)
            print "ID\t" cur_item
            next
        }
        if (line ~ /^\|/) {
            cur_item = ""
            if (line ~ /^\|[[:space:]:|-]+$/) next
            n = split_table(line, cols)
            c1 = (n >= 2 ? trim(cols[2]) : "")
            if (c1 == "ID") {
                obj_col = 0; spec_col = 0
                for (i = 2; i <= n; i++) {
                    hdr = trim(cols[i])
                    if (hdr ~ /^[Oo]bjetivos?$/) obj_col = i
                    else if (hdr ~ /^[Ee]specifica/) spec_col = i
                }
                next
            }
            if (c1 ~ /^(FR|NFR|RULE)-[0-9]+$/) {
                print "ID\t" c1
                if (obj_col > 0 && obj_col <= n) {
                    emit_obj_refs(c1, cols[obj_col])
                }
                if (spec_col > 0 && spec_col <= n) {
                    emit_art_refs(c1 " (Especificações)", cols[spec_col])
                }
            }
            next
        }
        if (cur_item != "") {
            if (line ~ /^[[:space:]]*([-*][[:space:]]+)?(\*\*)?[Oo]bjetivos?(\*\*)?[[:space:]]*:/) {
                val = line
                sub(/^[^:]*:/, "", val)
                emit_obj_refs(cur_item, val)
            } else if (line ~ /^[[:space:]]*([-*][[:space:]]+)?(\*\*)?[Ee]specifica[^:]*(\*\*)?[[:space:]]*:/) {
                val = line
                sub(/^[^:]*:/, "", val)
                emit_art_refs(cur_item " (Especificações)", val)
            }
        }
    }
    ' > "$prod_tmp"
    while IFS="$tab" read -r kind a b c; do
        [ -n "$kind" ] || continue
        if [ "$kind" = "ID" ]; then
            if grep -Fxq "$a" "$known_ids" 2>/dev/null; then
                printf 'duplicate id: %s (%s)\n' "$a" "$f" >&2
                status=1
            else
                printf '%s\n' "$a" >> "$known_ids"
            fi
        elif [ "$kind" = "IDREF" ]; then
            printf '%s\t%s\t%s\n' "$a" "$b" "$c" >> "$refs_file"
        elif [ "$kind" = "OBJREF" ]; then
            printf '%s\t%s\t%s\n' "$a" "$b" "$c" >> "$obj_refs_file"
        fi
    done < "$prod_tmp"
done < "$doc_list"

# 3. Validate numbered artifacts: filename, YAML frontmatter, fields, statuses, directories and unique ids.
while IFS= read -r f; do
    [ -f "$f" ] || continue
    case "$f" in
        docs/templates/*) continue ;;
    esac
    base=${f##*/}
    [ "$base" = "README.md" ] && continue
    case "$base" in
        ADR-*|SPEC-*|PLAN-*|RES-*|VAL-*|FR-*|NFR-*|RULE-*) ;;
        *) continue ;;
    esac

    if ! printf '%s' "$base" | grep -qE '^(ADR|SPEC|PLAN|RES|VAL|FR|NFR|RULE)-[0-9]{3,}-[a-z0-9-]+\.md$'; then
        printf 'artifact file name: %s (expected PREFIX-NNN-slug.md)\n' "$f" >&2
        status=1
        continue
    fi
    id=$(printf '%s' "$base" | grep -oE '^(ADR|SPEC|PLAN|RES|VAL|FR|NFR|RULE)-[0-9]+')

    if grep -Fxq "$id" "$known_ids" 2>/dev/null; then
        printf 'duplicate artifact id: %s (%s)\n' "$id" "$f" >&2
        status=1
    else
        printf '%s\n' "$id" >> "$known_ids"
    fi

    prefix=${id%%-*}
    case "$prefix" in
        ADR) exp_dir=docs/architecture/adr/ ;;
        SPEC) exp_dir=docs/specs/ ;;
        RES) exp_dir=docs/knowledge/research/ ;;
        VAL) exp_dir=docs/quality/validations/ ;;
        PLAN) exp_dir=docs/plans/ ;;
        *) exp_dir='' ;;
    esac
    if [ -n "$exp_dir" ]; then
        case "$f" in
            "$exp_dir"*) ;;
            *) warn "artifact folder: $f (expected under $exp_dir)" ;;
        esac
    fi
    fm_err="$tmp_dir/fm_err.txt"
    fm_refs="$tmp_dir/fm_refs.txt"
    : > "$fm_refs"

    awk -v file="$f" -v exp_id="$id" -v prefix="$prefix" -v ref_out="$fm_refs" -v spec_out="$spec_status_file" '
    function trim(s) {
        gsub(/^[[:space:]]+|[[:space:]]+$/, "", s)
        return s
    }
    function unquote(s) {
        s = trim(s)
        if ((substr(s, 1, 1) == "\"" && substr(s, length(s), 1) == "\"") ||
            (substr(s, 1, 1) == "'"'"'" && substr(s, length(s), 1) == "'"'"'")) {
            s = substr(s, 2, length(s) - 2)
        }
        return trim(s)
    }
    function emit_refs(field, text,    rest, idstr) {
        rest = text
        while (match(rest, /(ADR|SPEC|PLAN|RES|VAL|FR|NFR|RULE)-[0-9]+/)) {
            idstr = substr(rest, RSTART, RLENGTH)
            ref_count[field]++
            print file "\t" field "\t" idstr >> ref_out
            rest = substr(rest, RSTART + RLENGTH)
        }
    }
    function valid_status(pfx, st) {
        if (pfx == "ADR")  return (st == "Proposed" || st == "Accepted" || st == "Superseded" || st == "Deprecated")
        if (pfx == "SPEC") return (st == "Draft" || st == "In Review" || st == "Approved" || st == "Implemented" || st == "Deprecated" || st == "Superseded")
        if (pfx == "PLAN") return (st == "Draft" || st == "Active" || st == "Done" || st == "Cancelled")
        if (pfx == "RES")  return (st == "In Progress" || st == "Done")
        if (pfx == "FR" || pfx == "NFR" || pfx == "RULE") return (st == "Proposed" || st == "Approved" || st == "Implemented" || st == "Deprecated")
        return 0
    }
    BEGIN {
        in_fm = 0
        closed = 0
        cur_list = ""
        err = 0
    }
    {
        line = $0
        sub(/\r$/, "", line)
        if (NR == 1) {
            if (line != "---") {
                printf "frontmatter missing: %s (line 1 must be ---)\n", file
                err = 1
                exit 1
            }
            in_fm = 1
            next
        }
        if (in_fm) {
            if (line == "---") {
                closed = 1
                in_fm = 0
                exit 0
            }
            if (line ~ /^[[:space:]]*#/ || line ~ /^[[:space:]]*$/) {
                next
            }
            if (cur_list != "" && line ~ /^[[:space:]]+-[[:space:]]*/) {
                val = line
                sub(/^[[:space:]]+-[[:space:]]*/, "", val)
                emit_refs(cur_list, val)
                next
            }
            cur_list = ""
            colon = index(line, ":")
            if (colon == 0) next
            key = trim(substr(line, 1, colon - 1))
            val = trim(substr(line, colon + 1))
            seen[key] = 1
            vals[key] = val
            if (key == "related" || key == "superseded_by") {
                if (val == "") {
                    cur_list = key
                } else {
                    emit_refs(key, val)
                }
            }
        }
    }
    END {
        if (err) exit 1
        if (!closed) {
            printf "frontmatter unclosed: %s (missing closing ---)\n", file
            exit 1
        }
        id_val = unquote(vals["id"])
        if (!seen["id"] || id_val != exp_id) {
            printf "frontmatter id: %s has \"%s\", expected %s\n", file, id_val, exp_id
            err = 1
        }
        title_val = unquote(vals["title"])
        if (!seen["title"] || title_val == "" || title_val ~ /^</) {
            printf "frontmatter title: %s missing or placeholder\n", file
            err = 1
        }
        for (dk = 1; dk <= 2; dk++) {
            k = (dk == 1 ? "created" : "updated")
            dv = unquote(vals[k])
            if (!seen[k] || dv !~ /^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]$/) {
                printf "frontmatter %s: %s has \"%s\" (expected YYYY-MM-DD)\n", k, file, dv
                err = 1
            }
        }
        st_val = unquote(vals["status"])
        if (prefix == "SPEC") {
            print exp_id "\t" st_val "\t" file >> spec_out
        }
        if (prefix == "VAL") {
            if (seen["status"] && st_val != "") {
                printf "frontmatter status: %s (VAL must not define status)\n", file
                err = 1
            }
            type_val = unquote(vals["type"])
            if (seen["type"] && type_val != "manual" && type_val != "real-environment") {
                printf "frontmatter type: %s has \"%s\" (expected manual or real-environment)\n", file, type_val
                err = 1
            }
        } else {
            if (!seen["status"] || !valid_status(prefix, st_val)) {
                printf "frontmatter status: %s has invalid status \"%s\" for %s\n", file, st_val, prefix
                err = 1
            }
            if (st_val == "Superseded" && ref_count["superseded_by"] < 1) {
                printf "frontmatter superseded_by: %s is Superseded without superseded_by\n", file
                err = 1
            }
        }
        if (prefix == "PLAN") {
            if (index(file, "docs/plans/active/") == 1) {
                if (st_val != "Draft" && st_val != "Active") {
                    printf "plan directory mismatch: %s in active/ has status \"%s\" (expected Draft or Active)\n", file, st_val
                    err = 1
                }
            } else if (index(file, "docs/plans/completed/") == 1) {
                if (st_val != "Done" && st_val != "Cancelled") {
                    printf "plan directory mismatch: %s in completed/ has status \"%s\" (expected Done or Cancelled)\n", file, st_val
                    err = 1
                }
            }
        }
        if (err) exit 1
    }
    ' "$f" > "$fm_err" || {
        cat "$fm_err" >&2
        status=1
    }

    if [ -s "$fm_refs" ]; then
        cat "$fm_refs" >> "$refs_file"
    fi
done < "$doc_list"

# 4. Verify every referenced id (related/superseded_by/Especificações) and vision objective exists.
while IFS="$tab" read -r ref_file ref_field ref_id; do
    [ -z "$ref_id" ] && continue
    if ! grep -Fxq "$ref_id" "$known_ids" 2>/dev/null; then
        printf 'unresolved reference: %s (%s -> %s)\n' "$ref_file" "$ref_field" "$ref_id" >&2
        status=1
    fi
done < "$refs_file"

while IFS="$tab" read -r obj_file obj_ctx obj_id; do
    [ -z "$obj_id" ] && continue
    if ! grep -Fxq "$obj_id" "$known_objectives" 2>/dev/null; then
        printf 'unresolved objective: %s (%s -> %s)\n' "$obj_file" "$obj_ctx" "$obj_id" >&2
        status=1
    fi
done < "$obj_refs_file"

# 5. SPEC warnings: open-question sections in approved specs and size limit.
while IFS="$tab" read -r spec_id spec_st spec_file; do
    [ -n "$spec_id" ] || continue
    case "$spec_st" in
        Approved|Implemented)
            pending=$(strip_md_noise "$spec_file" 0 | grep -inE '^#{1,6}[[:space:]]+(.*[^[:alnum:]_])?(em aberto|a decidir|open question|(decis(ões|oes)|perguntas?|quest(ões|oes)|d(ú|u)vidas?|pontos?|itens?)[[:space:]]+pendentes?|pend(ê|e)ncias)' | head -n 3 || true)
            if [ -n "$pending" ]; then
                warn "spec pending section: $spec_file is $spec_st but still has: $(printf '%s' "$pending" | tr '\n' ';')"
            fi
            ;;
    esac
    case "$spec_st" in
        Deprecated|Superseded) continue ;;
    esac
    if [ "$SPEC_MAX_LINES" -gt 0 ]; then
        spec_lines=$(wc -l < "$spec_file" | tr -d ' ')
        if [ "$spec_lines" -gt "$SPEC_MAX_LINES" ]; then
            warn "spec size: $spec_file has $spec_lines lines (limit $SPEC_MAX_LINES); split it by area"
        fi
    fi
done < "$spec_status_file"

# 6. Release mode: every SPEC in Approved must be Implemented (or explicitly allowed out of the release).
if [ "$release" -eq 1 ]; then
    allow=" $(printf '%s' "${CHECK_DOCS_RELEASE_ALLOW:-}" | tr ',;\t\r\n' '     ') "
    while IFS="$tab" read -r spec_id spec_st spec_file; do
        [ -n "$spec_id" ] || continue
        case "$spec_st" in
            Approved)
                case "$allow" in
                    *" $spec_id "*)
                        printf 'release: %s is Approved but left out by CHECK_DOCS_RELEASE_ALLOW (%s)\n' "$spec_id" "$spec_file"
                        ;;
                    *)
                        printf 'release: %s is Approved, not Implemented (%s); propose Implemented with evidence or list it in CHECK_DOCS_RELEASE_ALLOW\n' "$spec_id" "$spec_file" >&2
                        status=1
                        ;;
                esac
                ;;
            Draft|"In Review")
                printf 'release: %s is %s, not part of the release (%s)\n' "$spec_id" "$spec_st" "$spec_file"
                ;;
        esac
    done < "$spec_status_file"
fi

if [ "$status" -eq 0 ]; then
    if [ "$release" -eq 1 ]; then
        echo "docs: links, headers, statuses and references OK; release: specifications OK"
    else
        echo "docs: links, headers, statuses and references OK"
    fi
fi
exit "$status"
