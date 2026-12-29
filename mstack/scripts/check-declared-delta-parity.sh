#!/usr/bin/env bash
# check-declared-delta-parity.sh — root skills/<name>/ is canonical; the
# mstack/skills/<name>/ copy is a declared self-contained delta. The pair
# may differ ONLY by the declared deltas:
#   - the header line ("Canonical copy..." vs "Declared self-contained
#     delta..."),
#   - hunt-bugs' Output Contract disposition lines (mstack-only routing
#     vocabulary),
#   - write-handoff's description seam names, mstack seam line, and
#     values.md budget reference (mstack-only routing vocabulary),
#   - reference-path prefixes (skill-relative `references/...` vs the
#     legacy `skills/<name>/references/...` spelling).
# Normalize those away and require an empty diff per file, plus identical
# file sets per skill, so mirror drift fails loudly instead of silently.
# A new declared-delta kind updates the headers and this script together.
# Usage: check-declared-delta-parity.sh [REPO_ROOT]
#   REPO_ROOT defaults to this script's repo (mstack/scripts/../..).
# Exit: 0 parity, 1 drift, 2 operational error (bad root, missing tree).
set -u
set -o pipefail
dir=$(cd "$(dirname "$0")" && pwd -P)
if [ $# -gt 1 ]; then
  echo "usage: check-declared-delta-parity.sh [REPO_ROOT]" >&2
  exit 2
fi
root=${1:-"$dir/../.."}
if [ ! -d "$root" ]; then
  echo "check-declared-delta-parity: repo root is not a directory: $root" >&2
  exit 2
fi
root=$(cd "$root" && pwd -P)

normalize() {
  # $1 = file, $2 = skill. Declared-delta lines live in the header region;
  # deletions are anchored to the header region / exact declared lines so
  # a body line mentioning the phrases is still compared (unanchored
  # deletion masks real drift). write-handoff's seam/budget substitutions
  # apply only to write-handoff, never to the other pairs.
  if [ "$2" = write-handoff ]; then
    awk 'NR<=15 && (/^Canonical copy;/ || /^Declared self-contained delta of/ || /^mstack seam:/) {next} {print}' "$1" | sed -E \
      -e 's#(mstack/)?skills/write-handoff/references/#references/#g' \
      -e 's/ — (ketchup|reflect|show-work);/;/g' \
      -e "s/ — the hub's parked: note\././g" \
      -e 's|`values\.md#handoff\.note-words` \(600 words\)|600 words|g' \
      -e 's/[[:space:]]*$//' \
      -e '/^$/d'
  else
    awk 'NR<=15 && (/^Canonical copy;/ || /^Declared self-contained delta of/) {next} NR<=30 && (/^- Disposition: every finding ends/ || /^- Keep a trigger that takes the form of a failing test/) {next} {print}' "$1" | sed -E \
      -e 's#(mstack/)?skills/(hunt-bugs|simplify)/references/#references/#g' \
      -e 's/[[:space:]]*$//' \
      -e '/^$/d'
  fi
}

# mktemp files (atomic, 0600), never a fixed /tmp path: a predictable path
# is symlink-clobberable and races concurrent runs.
tmp='' na='' nb=''
trap 'rm -f "$tmp" "$na" "$nb"' EXIT
tmp=$(mktemp "${TMPDIR:-/tmp}/declared-delta-parity.XXXXXX") || exit 2
na=$(mktemp "${TMPDIR:-/tmp}/declared-delta-parity-a.XXXXXX") || exit 2
nb=$(mktemp "${TMPDIR:-/tmp}/declared-delta-parity-b.XXXXXX") || exit 2

drift=0
for skill in hunt-bugs simplify write-handoff; do
  a_dir="$root/skills/$skill"
  b_dir="$root/mstack/skills/$skill"
  # Missing tree is an operational error (exit 2), never parity: without
  # this, two absent trees would list no files and pass vacuously.
  for d in "$a_dir" "$b_dir"; do
    if [ ! -d "$d" ]; then
      echo "check-declared-delta-parity: skill tree missing: $d" >&2
      exit 2
    fi
  done
  # File sets are derived from both trees, never hand-listed: a reference
  # added to one copy only is drift, not an unchecked file.
  a_files=$(cd "$a_dir" && find . -type f | LC_ALL=C sort)
  b_files=$(cd "$b_dir" && find . -type f | LC_ALL=C sort)
  if [ "$a_files" != "$b_files" ]; then
    echo "check-declared-delta-parity: $skill file sets differ (root vs mstack):"
    diff <(printf '%s\n' "$a_files") <(printf '%s\n' "$b_files") || true
    drift=1
  fi
  while IFS= read -r rel; do
    [ -n "$rel" ] || continue
    rel=${rel#./}
    # A file present on one side only was already reported above; skip it
    # here so the content diff doesn't double-report as an operational error.
    [ -f "$a_dir/$rel" ] && [ -f "$b_dir/$rel" ] || continue
    if ! normalize "$a_dir/$rel" "$skill" > "$na" || ! normalize "$b_dir/$rel" "$skill" > "$nb"; then
      echo "check-declared-delta-parity: normalization failed: $skill/$rel" >&2
      exit 2
    fi
    diff -u "$na" "$nb" > "$tmp"
    rc=$?
    case $rc in
      0) ;;
      1)
        echo "check-declared-delta-parity: skills/$skill/$rel vs mstack/skills/$skill/$rel drift outside declared deltas (normalized diff):"
        cat "$tmp"
        drift=1
        ;;
      *)
        echo "check-declared-delta-parity: diff error (exit $rc): $skill/$rel" >&2
        exit 2
        ;;
    esac
  done <<EOF
$(printf '%s\n%s\n' "$a_files" "$b_files" | LC_ALL=C sort -u)
EOF
done
exit $drift
