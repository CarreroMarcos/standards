#!/usr/bin/env bash
# check-superseded-patterns.sh — a ruling supersedes a pattern; copies of
# the old pattern linger (repo-docs plan naming survived its ruling by
# 13 days). Denylist: superseded-patterns.txt beside this script, one
# literal pattern per line, '#' comments and blank lines ignored; each
# entry names its ruling in the comment above it. Scan: every *.md in
# the repo except .git, fixtures (planted fails live there), and the
# denylist itself. A ruling that supersedes a greppable pattern adds a
# line here in the same diff. Historical prose that must name a pattern
# (decision records) marks the line with 'superseded-ok:' — those hits
# are exempt; unmarked mentions still fail.
# Usage: check-superseded-patterns.sh [REPO_ROOT] [DENYLIST]
# Exit: 0 clean, 1 superseded pattern found, 2 operational error.
set -u
dir=$(cd "$(dirname "$0")" && pwd -P)
if [ $# -gt 2 ]; then echo "usage: check-superseded-patterns.sh [REPO_ROOT] [DENYLIST]" >&2; exit 2; fi
root=${1:-"$dir/../.."}
denylist=${2:-"$dir/superseded-patterns.txt"}
[ -d "$root" ] || { echo "check-superseded-patterns: repo root is not a directory: $root" >&2; exit 2; }
[ -r "$denylist" ] || { echo "check-superseded-patterns: denylist missing: $denylist" >&2; exit 2; }
root=$(cd "$root" && pwd -P)
patterns=$(grep -vE '^[[:space:]]*(#|$)' "$denylist" || true)
[ -n "$patterns" ] || { echo "check-superseded-patterns: denylist has no patterns: $denylist" >&2; exit 2; }
fail=0
while IFS= read -r pat; do
  [ -n "$pat" ] || continue
  hits=$(grep -rnF --include='*.md' --exclude-dir=.git --exclude-dir=fixtures \
           --exclude="$(basename "$denylist")" -e "$pat" "$root" | grep -v 'superseded-ok:' || true)
  if [ -n "$hits" ]; then
    echo "check-superseded-patterns: superseded pattern '$pat' found:"
    printf '%s\n' "$hits" | sed "s#^$root/##"
    fail=1
  fi
done <<EOF
$patterns
EOF
exit "$fail"
