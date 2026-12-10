#!/usr/bin/env bash
# check-agents-parity.sh — AGENTS.md and AGENTS-PUBLIC.md are twins: same
# rules, differing only by title, deep-cut pointer lines/fragments, the sync
# sentence, and the sacred Repo-specific section. Normalize those away and
# require an empty diff, so wording drift between the pair fails loudly.
# Usage: check-agents-parity.sh [AGENTS.md AGENTS-PUBLIC.md]
set -u
dir=$(cd "$(dirname "$0")" && pwd -P)
a=${1:-"$dir/../../AGENTS.md"}
b=${2:-"$dir/../../AGENTS-PUBLIC.md"}
normalize() {
  # Drop title (line 1), everything from the sacred heading down, whole
  # pointer lines, and inline pointer fragments; collapse blank runs.
  sed -e '1d' -e '/^## Repo-specific$/,$d' -e '/^→ /d' \
      -e 's/ → standards\/[A-Za-z0-9_\/-]*\.md\( §[0-9]*\)\?\( (the ≥2-approaches requirement is starter-local)\)\?\.//g' \
      -e 's/ → standards\/[A-Za-z0-9_\/-]*\.md\( §[0-9]*\)\?$//' "$1" \
    | sed -e '/^---$/d' | cat -s
}
if diff -u <(normalize "$a") <(normalize "$b") > /tmp/agents-parity.diff; then
  rm -f /tmp/agents-parity.diff
  exit 0
fi
echo "check-agents-parity: AGENTS.md / AGENTS-PUBLIC.md drift (normalized diff):"
cat /tmp/agents-parity.diff
rm -f /tmp/agents-parity.diff
exit 1
