#!/usr/bin/env bash
# check-help-parity.sh — mstack-help's Layer-2 routing table is a hand-copied
# list of the skills directory; copied lists drift. Require parity three
# ways: every skill dir (except mstack-help itself) has exactly one table
# row, every table row names a real skill dir, and every skill's frontmatter
# name matches its directory with a non-empty description (the trigger the
# table row paraphrases). Adding a skill without a row fails loudly.
# Usage: check-help-parity.sh [skills-dir]   (default: ../skills)
set -u
dir=$(cd "$(dirname "$0")" && pwd -P)
skills=${1:-"$dir/../skills"}
help="$skills/mstack-help/SKILL.md"
if [ ! -d "$skills" ] || [ ! -r "$help" ]; then
  echo "check-help-parity: skills dir or mstack-help/SKILL.md missing: $skills" >&2
  exit 2
fi
fail=0
shopt -s nullglob
skill_dirs=("$skills"/*/)
if [ "${#skill_dirs[@]}" -le 1 ]; then
  echo "check-help-parity: no skill directories under $skills" >&2
  exit 2
fi
# Table rows: | "trigger" | `name` |
rows=$(sed -nE 's/^[[:space:]]*\|.*\| `([a-z0-9-]+)` \|[[:space:]]*$/\1/p' "$help" | sort)
for d in "${skill_dirs[@]}"; do
  name=$(basename "$d")
  [ "$name" = "mstack-help" ] && continue
  count=$(printf '%s\n' "$rows" | grep -cx "$name" || true)
  if [ "$count" -ne 1 ]; then
    echo "check-help-parity: skill $name has $count routing rows (want 1)"
    fail=1
  fi
  f="$d/SKILL.md"
  if [ ! -r "$f" ]; then
    echo "check-help-parity: skill $name missing SKILL.md"
    fail=1
    continue
  fi
  fm=$(awk '/^---$/{n++;next} n==1{print} n>=2{exit}' "$f")
  fm_name=$(printf '%s\n' "$fm" | sed -nE 's/^name:[[:space:]]*//p' | head -1)
  if [ "$fm_name" != "$name" ]; then
    echo "check-help-parity: skill $name frontmatter name is '$fm_name'"
    fail=1
  fi
  if ! printf '%s\n' "$fm" | grep -qE '^description:[[:space:]]*[^[:space:]]'; then
    echo "check-help-parity: skill $name has no description trigger"
    fail=1
  fi
done
for row in $rows; do
  if [ ! -d "$skills/$row" ]; then
    echo "check-help-parity: routing row names missing skill $row"
    fail=1
  fi
done
exit "$fail"
