#!/usr/bin/env bash
# check-skill-budget.sh — SKILL.md is always-on context tax; detail lives
# in references/. Every skills/*/SKILL.md and mstack/skills/*/SKILL.md
# stays <=500 words (wc -w, frontmatter counts against the budget). 9 of 19 mstack skills drifted over budget
# before anything counted (2026-12-26 audit); this counts.
# Exempt by name: mstack-help — its Layer-2 routing table is the product,
# parity-linted by check-help-parity.sh instead of word-counted.
# Usage: check-skill-budget.sh [REPO_ROOT]  (default: script's repo)
# Exit: 0 within budget, 1 over, 2 operational error.
set -u
dir=$(cd "$(dirname "$0")" && pwd -P)
if [ $# -gt 1 ]; then echo "usage: check-skill-budget.sh [REPO_ROOT]" >&2; exit 2; fi
root=${1:-"$dir/../.."}
[ -d "$root" ] || { echo "check-skill-budget: repo root is not a directory: $root" >&2; exit 2; }
root=$(cd "$root" && pwd -P)
shopt -s nullglob
files=("$root"/skills/*/SKILL.md "$root"/mstack/skills/*/SKILL.md)
[ "${#files[@]}" -gt 0 ] || { echo "check-skill-budget: no SKILL.md under $root" >&2; exit 2; }
fail=0
for f in "${files[@]}"; do
  name=$(basename "$(dirname "$f")")
  [ "$name" = "mstack-help" ] && continue
  # LC_ALL=C.UTF-8 pinned: the UTF-8 count is the true count; POSIX
  # undercounts unicode-joined words (em-dashes etc.), disagreeing by ~16.
  words=$(LC_ALL=C.UTF-8 wc -w < "$f")
  if [ "$words" -gt 500 ]; then
    echo "check-skill-budget: ${f#"$root"/} is $words words (budget 500; move detail to references/)"
    fail=1
  fi
done
exit "$fail"
