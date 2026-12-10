#!/usr/bin/env bash
# check-agents-parity.sh — AGENTS.md and AGENTS-PUBLIC.md are twins: same
# rules, differing only by title, deep-cut pointer lines/fragments, the sync
# sentence, and the sacred Repo-specific section. Normalize those away and
# require an empty diff, so wording drift between the pair fails loudly.
# Usage: check-agents-parity.sh [AGENTS.md AGENTS-PUBLIC.md]
set -u
set -o pipefail
dir=$(cd "$(dirname "$0")" && pwd -P)
a=${1:-"$dir/../../AGENTS.md"}
b=${2:-"$dir/../../AGENTS-PUBLIC.md"}
# Missing/unreadable input is an operational error (exit 2), never parity:
# without this, sed on two absent files yields two empty streams and diff
# reports a false pass.
for f in "$a" "$b"; do
  if [ ! -f "$f" ] || [ ! -r "$f" ]; then
    echo "check-agents-parity: input missing or unreadable: $f" >&2
    exit 2
  fi
done
normalize() {
  # Drop title (line 1), everything from the sacred heading down, whole
  # pointer lines, and inline pointer fragments; collapse blank runs.
  sed -E -e '1d' -e '/^## Repo-specific$/,$d' -e '/^→ (Deep cut: )?standards\//d' \
      -e 's/ → standards\/[A-Za-z0-9_\/-]*\.md( §[0-9.]+(, §[0-9.]+)*)?( \(the ≥2-approaches requirement is starter-local\))?\.//g' \
      -e 's/ → standards\/[A-Za-z0-9_\/-]*\.md( §[0-9.]+(, §[0-9.]+)*)?$//' "$1" \
    | sed -e '/^---$/d' | cat -s
}
# mktemp files (atomic, 0600), never a fixed /tmp path: a predictable path
# is symlink-clobberable and races concurrent runs.
tmp='' na='' nb=''
trap 'rm -f "$tmp" "$na" "$nb"' EXIT
tmp=$(mktemp "${TMPDIR:-/tmp}/agents-parity.XXXXXX") || exit 2
na=$(mktemp "${TMPDIR:-/tmp}/agents-parity-a.XXXXXX") || exit 2
nb=$(mktemp "${TMPDIR:-/tmp}/agents-parity-b.XXXXXX") || exit 2
if ! normalize "$a" > "$na" || ! normalize "$b" > "$nb"; then
  echo "check-agents-parity: normalization failed" >&2
  exit 2
fi
diff -u "$na" "$nb" > "$tmp"
rc=$?
case $rc in
  0) exit 0 ;;
  1)
    echo "check-agents-parity: AGENTS.md / AGENTS-PUBLIC.md drift (normalized diff):"
    cat "$tmp"
    exit 1
    ;;
  *)
    echo "check-agents-parity: diff error (exit $rc)" >&2
    exit 2
    ;;
esac
