#!/usr/bin/env bash
# check-reference-pointers.sh — a references/... pointer that resolves
# only from one cwd silently loads the wrong copy or nothing (2026-12-26:
# skills/<name>/references/ pointers resolved to the root copy). Require
# every pointer in a SKILL.md to resolve deterministically:
#   references/<path>            skill-relative (the skill's own dir)
#   mstack/references/<path>     repo-root-relative
#   values.md#<anchor>           heading ### <anchor> in mstack/values.md
# skills/<name>/references/... is flagged: ambiguous across root/mstack
# copies; rewrite skill-relative. Placeholder paths (<doc>) are skipped.
# Usage: check-reference-pointers.sh [REPO_ROOT]
# Exit: 0 all resolve, 1 dangling/ambiguous, 2 operational error.
set -u
dir=$(cd "$(dirname "$0")" && pwd -P)
if [ $# -gt 1 ]; then echo "usage: check-reference-pointers.sh [REPO_ROOT]" >&2; exit 2; fi
root=${1:-"$dir/../.."}
[ -d "$root" ] || { echo "check-reference-pointers: repo root is not a directory: $root" >&2; exit 2; }
root=$(cd "$root" && pwd -P)
values="$root/mstack/values.md"
[ -r "$values" ] || { echo "check-reference-pointers: missing $values" >&2; exit 2; }
shopt -s nullglob
files=("$root"/skills/*/SKILL.md "$root"/mstack/skills/*/SKILL.md)
[ "${#files[@]}" -gt 0 ] || { echo "check-reference-pointers: no SKILL.md under $root" >&2; exit 2; }
fail=0
for f in "${files[@]}"; do
  skill_dir=$(dirname "$f")
  rel=${f#"$root"/}
  pointers=$(grep -oE '(mstack/references|skills/[a-z0-9-]+/references|references)/[A-Za-z0-9_./-]+|values\.md#[A-Za-z0-9_.-]+' "$f" | sort -u)
  for p in $pointers; do
    p=${p%.}
    case "$p" in
      values.md#*)
        anchor=${p#values.md#}
        if ! grep -qE "^### ${anchor//./\\.}[[:space:]]*$" "$values"; then
          echo "check-reference-pointers: $rel: values.md#$anchor has no ### heading in mstack/values.md"
          fail=1
        fi ;;
      skills/*/references/*)
        echo "check-reference-pointers: $rel: ambiguous pointer '$p' (rewrite skill-relative: references/${p##*/references/})"
        fail=1 ;;
      mstack/references/*)
        [ -e "$root/$p" ] || { echo "check-reference-pointers: $rel: dangling pointer '$p'"; fail=1; } ;;
      references/*)
        [ -e "$skill_dir/$p" ] || { echo "check-reference-pointers: $rel: dangling pointer '$p' (skill-relative)"; fail=1; } ;;
    esac
  done
done
exit "$fail"
