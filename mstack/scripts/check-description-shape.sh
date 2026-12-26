#!/usr/bin/env bash
# check-description-shape.sh — the description is the trigger; shape is
# mechanical: frontmatter name = directory (kebab-case), description
# starts "Use when", and carries a "Not for" negative route or a listed
# exemption. Missing negative triggers were the top collision risk in
# the 2026-12-26 audit; this makes new ones impossible to ship silently.
# Usage: check-description-shape.sh [REPO_ROOT]
# Exit: 0 shape ok, 1 violation, 2 operational error.
set -u
dir=$(cd "$(dirname "$0")" && pwd -P)
if [ $# -gt 1 ]; then echo "usage: check-description-shape.sh [REPO_ROOT]" >&2; exit 2; fi
root=${1:-"$dir/../.."}
[ -d "$root" ] || { echo "check-description-shape: repo root is not a directory: $root" >&2; exit 2; }
root=$(cd "$root" && pwd -P)
# Exemptions from the Not-for clause, name:reason. Router/leaf skills
# whose neighbor set is empty or whose routing is owned elsewhere.
# Adding one is a reviewed decision, not a default.
exempt=" mstack-help:router-owns-routing "
shopt -s nullglob
files=("$root"/skills/*/SKILL.md "$root"/mstack/skills/*/SKILL.md)
[ "${#files[@]}" -gt 0 ] || { echo "check-description-shape: no SKILL.md under $root" >&2; exit 2; }
fail=0
for f in "${files[@]}"; do
  name=$(basename "$(dirname "$f")")
  rel=${f#"$root"/}
  case "$name" in *[!a-z0-9-]*|-*|*-) echo "check-description-shape: $rel: directory '$name' is not kebab-case"; fail=1 ;; esac
  fm=$(awk '/^---$/{n++;next} n==1{print} n>=2{exit}' "$f")
  fm_name=$(printf '%s\n' "$fm" | sed -nE 's/^name:[[:space:]]*//p' | head -1 | tr -d '"'"'")
  if [ "$fm_name" != "$name" ]; then
    echo "check-description-shape: $rel: frontmatter name '$fm_name' != directory '$name'"
    fail=1
  fi
  # Description: inline value, or block scalar (description: > then
  # indented lines) joined into one line; surrounding quotes stripped.
  desc=$(printf '%s\n' "$fm" | awk '
    /^description:[[:space:]]*[>|][0-9+-]*[[:space:]]*$/ {block=1; next}
    /^description:/ {sub(/^description:[[:space:]]*/,""); print; exit}
    block && /^[[:space:]]+/ {sub(/^[[:space:]]+/,""); printf "%s ", $0; next}
    block {exit}')
  desc=$(printf '%s' "$desc" | sed -E "s/^[\"']//; s/[\"'][[:space:]]*$//")
  case "$desc" in
    "Use when"*) ;;
    *) echo "check-description-shape: $rel: description must start 'Use when' (got: ${desc%% *} ${desc#* } )" | cut -c1-120; fail=1 ;;
  esac
  case "$desc" in
    *"Not for"*) ;;
    *) case "$exempt" in *" $name:"*) ;; *)
         echo "check-description-shape: $rel: description lacks 'Not for' negative route (or add a reasoned exemption)"
         fail=1 ;;
       esac ;;
  esac
done
exit "$fail"
