#!/usr/bin/env bash
# check-apology-comments.sh — mechanical signal for the apology-comment
# ban (standards/CODE-QUALITY.md section 4): a comment that justifies a
# shortcut or excuses a known defect is banned; fix the code, or mark the
# deliberate shortcut with the shortcut: marker, its ceiling, and its
# upgrade trigger.
#
# Usage: check-apology-comments.sh <path>...
# Targets are explicit: files, or directories scanned recursively with the
# file list derived from the tree. Exit 1 on a flagged comment, exit 2 on
# a usage error, a missing target, or an explicitly named file whose type
# is unknown (fail closed — never silently skip what was named).
#
# Scope and exemptions:
# - Only the comment portion of a source line is scanned; single-line
#   quoted strings (single, double, backtick) are stripped first, so
#   user-facing text in those forms never flags. Heredoc bodies and the
#   interior lines of multi-line strings (docstrings, template literals)
#   are not stripped — a marker plus apology phrasing inside one can
#   false-flag. Stripping also removes quoted spans inside comments, so
#   an apology that quotes its trigger word can slip through, and
#   multi-line dash-kind block comments are only caught on their opening
#   line. These are known limitations of the line-based scan, pinned by
#   fixtures where they bite.
# - A line carrying the shortcut: marker passes. Whether the marker names
#   a real ceiling and trigger stays a reviewer judgment; this check only
#   proves the marker is present.
# - Markdown is documentation: quoted bad examples in fences, blockquotes,
#   and inline code are how the rule is taught, so .md targets are exempt.
#   In directory scans, unknown file types are not source and are skipped;
#   naming one explicitly is the exit-2 case above.
# - The pattern list is derived from section 4's own examples. It is a
#   detection signal, not a definition: rewording a banned comment to dodge
#   a pattern is still banned, and reviewers still judge the rest.
set -u

if [ "$#" -eq 0 ]; then
  echo "usage: check-apology-comments.sh <path>..." >&2
  exit 2
fi

apology='sorry|hacky|quick[ -]hack|quick[ -]fix|temporary workaround|workaround for now|fix later|clean (this|it) up (later|someday)|someday|for now|todo|fixme'

classify() {
  case "$1" in
    *.md) echo doc ;;
    *.py|*.sh|*.bash|*.rb|*.pl|*.yaml|*.yml|*.toml) echo hash ;;
    *.js|*.ts|*.tsx|*.jsx|*.java|*.c|*.h|*.cpp|*.cc|*.go|*.rs|*.swift|*.kt|*.php|*.css) echo slash ;;
    *.sql|*.lua) echo dash ;;
    *) echo unknown ;;
  esac
}

fail=0
err=0

scan_file() {
  local file=$1 kind=$2 marker hits stripped
  case "$kind" in
    hash) marker='#' ;;
    slash) marker='(//|/\*)' ;;
    dash) marker='(--|/\*)' ;;
  esac
  if ! stripped=$(sed -E "s/(^|[^A-Za-z])'[^']*'/\1/g; s/(^|[^A-Za-z])\"[^\"]*\"/\1/g; s/(^|[^A-Za-z])\`[^\`]*\`/\1/g" "$file"); then
    echo "check-apology-comments.sh: cannot read: $file" >&2
    err=1
    return
  fi
  hits=$(printf '%s\n' "$stripped" \
    | grep -nEi "($marker).*([^a-z0-9_]|^)($apology)([^a-z0-9_]|$)" || true)
  if [ "$kind" = slash ]; then
    # Block-comment continuation lines get their own pass with block state
    # tracked across lines, so a code line starting with a dereference
    # never matches; a mid-pattern anchor in the alternation above would
    # not be portable ERE either. Dedupe key is the line number: both
    # passes report a line in the same format, so one variant per line is
    # the whole report.
    hits=$(printf '%s\n%s\n' "$hits" "$(printf '%s\n' "$stripped" \
      | awk -v pat="$apology" '
          {
            if (depth > 0) {
              seg = $0
              i = index(seg, "*/")
              if (i) seg = substr(seg, 1, i - 1)
              if (tolower(seg) ~ ("([^a-z0-9_]|^)(" pat ")([^a-z0-9_]|$)"))
                print NR ":" $0
            }
            rest = $0
            if (depth == 0) {
              i = index(rest, "//")
              j = index(rest, "/*")
              if (i && (j == 0 || i < j)) rest = substr(rest, 1, i - 1)
            }
            while (match(rest, /\/\*|\*\//)) {
              if (substr(rest, RSTART, 2) == "/*") depth++
              else if (depth > 0) depth--
              rest = substr(rest, RSTART + 2)
            }
          }')" \
      | grep -v '^$' | sort -t: -k1,1n -u || true)
  fi
  # Exemption is per-comment: only a comment whose first token is the
  # marker passes; a later mention on the same line does not exempt.
  local kept="" hit line rest anchored
  while IFS= read -r hit; do
    [ -n "$hit" ] || continue
    line=${hit#*:}
    # Anchor at the marker that starts the comment: a marker character
    # inside code (an expansion, an identifier) is not the comment start.
    # No anchored comment start means the hit was code, not a comment.
    anchored=0
    case "$kind" in
      hash)
        if [[ $line =~ (^|[^A-Za-z0-9_])#(.*)$ ]]; then rest=${BASH_REMATCH[2]}; anchored=1; fi
        ;;
      dash)
        if [[ $line =~ (^|[^A-Za-z0-9_])--(.*)$ ]]; then
          rest=${BASH_REMATCH[2]}; anchored=1
        elif [[ $line =~ (^|[^A-Za-z0-9_])/\*(.*)$ ]]; then
          rest=${BASH_REMATCH[2]}; anchored=1
        fi
        ;;
      slash)
        if [[ $line =~ ^[[:space:]]*\* ]]; then
          rest=${line#*\*}; anchored=1
        elif [[ $line =~ (^|[^A-Za-z0-9_])//(.*)$ ]]; then
          rest=${BASH_REMATCH[2]}; anchored=1
        elif [[ $line =~ (^|[^A-Za-z0-9_])/\*(.*)$ ]]; then
          rest=${BASH_REMATCH[2]}; anchored=1
        elif [[ $line != *//* && $line != *'/*'* ]]; then
          # Non-decorated block continuation: the whole line is comment.
          rest=$line; anchored=1
        fi
        ;;
    esac
    [ "$anchored" -eq 1 ] || continue
    if printf '%s' "$rest" | grep -Eiq '^[[:space:]]*shortcut:'; then
      continue
    fi
    kept="${kept}${hit}
"
  done <<< "$hits"
  hits=$kept
  if [ -n "$hits" ]; then
    fail=1
    while IFS= read -r hit; do
      [ -n "$hit" ] || continue
      echo "$file:${hit%%:*}: apology comment — fix it, or mark shortcut: with ceiling + upgrade trigger" >&2
    done <<< "$hits"
  fi
}

for target in "$@"; do
  if [ -d "$target" ]; then
    # Unsorted on purpose: NUL sorting is GNU-only, and a sort that errors
    # would feed zero files and pass clean without scanning anything.
    while IFS= read -r -d '' file; do
      kind=$(classify "$file")
      case "$kind" in
        hash|slash|dash) scan_file "$file" "$kind" ;;
      esac
    done < <(find "$target" -path '*/.git/*' -prune -o -type f -print0)
  elif [ -f "$target" ]; then
    kind=$(classify "$target")
    case "$kind" in
      doc) ;;
      hash|slash|dash) scan_file "$target" "$kind" ;;
      *)
        echo "check-apology-comments.sh: unsupported file type: $target" >&2
        err=1
        ;;
    esac
  else
    echo "check-apology-comments.sh: not found: $target" >&2
    err=1
  fi
done

[ "$err" -eq 0 ] || exit 2
exit "$fail"
