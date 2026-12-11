#!/usr/bin/env bash
# check-wiring.sh — routing/wiring consistency, derived from the tree.
# Pyramid layer: static analysis. Every expectation is read from its source
# of truth (principles headings, skill dirs, runbook files, hub text), never
# a hardcoded count or list — adding a skill/runbook/principle without wiring
# it fails here instead of rotting silently. Greps are scoped to the owning
# structure (trigger table, Reply block, symptom table, frontmatter):
# a mention in a comment, an example, or a negation is not wiring.
# Usage: check-wiring.sh [mstack-root]   (default: this script's parent dir)
set -u
dir=$(cd "$(dirname "$0")" && pwd -P)
root=${1:-$(cd "$dir/.." && pwd -P)}
fail=0
cw_tmp=$(mktemp); trap 'rm -f "$cw_tmp"' EXIT
bad() { echo "check-wiring: $1" >&2; fail=1; }
[ -f "$root/hub.md" ] || { echo "check-wiring: no hub.md under $root" >&2; exit 2; }

# section <file> <heading>: body of "## <heading>" up to the next "## "
# heading (a nested "## Reply: ..." template line does not terminate).
# HTML comments stripped: commented text is not wiring.
section() {
  awk -v h="## $2" -v reply="$([ "$2" = Reply ] && echo 1 || echo 0)" '
    $0 == h || index($0, h " ") == 1 || index($0, h ":") == 1 { p=1; next }
    p && /^## / && !(reply && $0 ~ /^## Reply:/) { exit }
    p { print }' "$1" | sed 's/<!--.*-->//g'
}
# has_token <text> <value>: whole-token, case-insensitive; a value may be a
# phrase ("tier-skip recorded") — boundaries are non [a-z0-9-] characters.
has_token() {
  printf '%s' "$1" | tr 'A-Z' 'a-z' | grep -qE "(^|[^a-z0-9-])$(printf '%s' "$2" | tr 'A-Z' 'a-z' | sed 's/[][\\.*^$+?(){}|]/\\&/g')([^a-z0-9-]|\$)"
}
# inline_invoked <skill>: a non-negated backticked mention in a runbook.
inline_invoked() {
  # A mention counts only if no negation precedes it on the line:
  # "Never load `x`" is not wiring; "load `x`; never skip it" is. Negation
  # words match whole-word only: "knot tying `x`" / "piano `x`" still wire.
  grep -h "\`$1\`" "$root"/runbooks/*.md 2>/dev/null | sed 's/<!--.*-->//g' | awk -v n="\`$1\`" '
    { i = index($0, n); pre = tolower(substr($0, 1, i-1))
      if (pre !~ /(^|[^a-z])(never|do not|don.t|cannot|can.t|not|no|without)([^a-z]*$| [a-z]+ $)/) found=1 }
    END { exit !found }'
}

# 1. Steering block == principles-distilled headings (set equality).
#    Charset includes digits; derived set must be non-empty; exactly one
#    own-line backtick run (the block) may exist in hub.
principles=$(sed -n 's/^### \([a-z][a-z0-9-]*\)$/\1/p' "$root/principles-distilled.md" | sort)
[ -n "$principles" ] || bad "principles-distilled.md yields zero principle headings (derived set empty)"
blocklines=$(grep -E '^`[a-z0-9-]+`( `[a-z0-9-]+`)+$' "$root/hub.md")
nblocks=$(printf '%s\n' "$blocklines" | grep -c .)
[ "$nblocks" -eq 1 ] || bad "hub has $nblocks steering block lines, want exactly 1 (second/stale block?)"
block=$(printf '%s\n' "$blocklines" | head -1 | grep -o '`[a-z0-9-]*`' | tr -d '`' | sort)
[ "$principles" = "$block" ] || bad "hub steering block != principles-distilled headings: $(printf '%s\n%s\n' "$principles" "$block" | sort | uniq -u | tr '\n' ' ')"
# Five-principle block (inline in Routing rules) must be a subset.
five=$(grep 'five principles' "$root/hub.md" | grep -o '`[a-z0-9-]*`' | tr -d '`' | sort -u)
for p in $five; do
  printf '%s\n' "$principles" | grep -qx "$p" || bad "five-principle block names '$p', not a distilled principle"
done

# 2. Every runbook routed in the trigger table; Reply block carries
#    Assumptions; Reply enum values representable in the exit predicate.
trigger=$(section "$root/hub.md" "Trigger table")
for rb in "$root"/runbooks/*.md; do
  name=$(basename "$rb")
  printf '%s\n' "$trigger" | grep -qE "^\|.*\`runbooks/$name\`" \
    || bad "runbook $name not routed in hub trigger table"
  reply=$(section "$rb" "Reply")
  printf '%s\n' "$reply" | grep -q '^- Assumptions:' \
    || bad "runbook $name Reply lacks Assumptions slot (hub PROCEED promises it)"
  predicate=$(section "$rb" "Exit predicate")
  [ -n "$predicate" ] || bad "runbook $name has no Exit predicate section"
  # Enum lines: Outcome/Verdict always; Gate/Mode when pipe-shaped.
  enumlines=$(printf '%s\n' "$reply" | grep -E '^- (\*\*)?(Outcome|Verdict|Gate|Mode)(\*\*)?:' || true)
  printf '%s\n' "$enumlines" | while IFS= read -r line; do
    [ -n "$line" ] || continue
    label=$(printf '%s' "$line" | cut -d: -f1 | tr -d -- '-* ')
    rest=$(printf '%s' "$line" | sed 's/^- [^:]*: *//')
    case "$label" in Gate|Mode) case "$rest" in *'|'*) ;; *) continue ;; esac ;; esac
    vals=$(printf '%s' "$rest" | tr '|' '\n' | sed 's/[<>*]//g; s/ — .*//; s/^ *//; s/ *$//' | grep -v '^$' || true)
    if [ -z "$vals" ]; then
      echo "check-wiring: runbook $name Reply $label enum parses to zero values" >&2; echo FAIL; continue
    fi
    printf '%s\n' "$vals" | while IFS= read -r v; do
      has_token "$predicate" "$v" \
        || { echo "check-wiring: runbook $name Reply $label value '$v' not representable in exit predicate" >&2; echo FAIL; }
    done
  done > "$cw_tmp"; grep -q FAIL "$cw_tmp" && fail=1
done

# 3. Park/resume contract. Hub enumerates the state-owning runbooks; each
#    names a .mstack/ state path and the full slot schema hub resume reads.
slots=$(sed -n 's/.*read \([a-z, and]*\) from the state file.*/\1/p' "$root/hub.md" | head -1 | tr ',' ' ' | sed 's/ and / /g')
[ -n "$slots" ] || bad "hub resume sentence parses to zero state slots (reworded past the check?)"
owners=$(sed -n 's/^State-owning runbooks: //p' "$root/hub.md" | head -1 | grep -o '`[a-z0-9-]*`' | tr -d '`')
[ -n "$owners" ] || bad "hub does not enumerate state-owning runbooks (no 'State-owning runbooks:' line)"
for o in $owners; do
  rb="$root/runbooks/$o.md"
  [ -f "$rb" ] || { bad "state-owning runbook '$o' has no runbooks/$o.md"; continue; }
  grep -q '\.mstack/[^ ]*state\.md' "$rb" || bad "state-owning runbook $o names no .mstack/ state.md path"
  for s in $slots token; do
    grep -q "\`$s:\`" "$rb" || bad "state-owning runbook $o schema lacks \`$s:\` slot hub resume reads"
  done
done
grep -qi 'stateless' "$root/hub.md" || bad "hub never states the stateless mid-run park outcome"

# 4. Skills: frontmatter name == dir; symptom-table row (or hub backtick);
#    inline runbook invocation or explicit route-only allowlist entry.
allow="$root/scripts/wiring-route-only.txt"
symptom=$(grep -E '^[[:space:]]*\|' "$root/skills/mstack-help/SKILL.md" 2>/dev/null | sed 's/<!--.*-->//g')
for d in "$root"/skills/*/; do
  name=$(basename "$d")
  fm=$(awk 'NR==1 && $0=="---" {p=1; next} p && $0=="---" {exit} p' "$d/SKILL.md")
  printf '%s\n' "$fm" | grep -qx "name: $name" \
    || bad "skill $name frontmatter name mismatch (frontmatter block only)"
  if ! printf '%s\n' "$symptom" | grep -q "\`$name\`" && ! grep -q "skills/$name/" "$root/hub.md" && ! grep -q "\`$name\`" "$root/hub.md"; then
    bad "skill $name orphan: no symptom-table row, no hub mention"
  fi
  if ! inline_invoked "$name"; then
    grep -q "^$name[[:space:]]" "$allow" 2>/dev/null \
      || bad "skill $name route-only: no inline runbook invocation and no allowlist entry"
  fi
done
# Allowlist: live skill, currently route-only (redundant = stale, it would
# silently cover a future inline removal), no duplicates, real reason.
if [ -f "$allow" ]; then
  seen=""
  while read -r name reason; do
    case "$name" in ''|'#'*) continue ;; esac
    case " $seen " in *" $name "*) bad "allowlist entry '$name' duplicated" ;; esac
    seen="$seen $name"
    [ -d "$root/skills/$name" ] || bad "allowlist entry '$name' is not a skill (stale)"
    if [ -d "$root/skills/$name" ] && inline_invoked "$name"; then
      bad "allowlist entry '$name' is inline-invoked (redundant/stale — remove it)"
    fi
    words=$(printf '%s' "${reason:-}" | wc -w)
    [ "$words" -ge 4 ] || bad "allowlist entry '$name' reason too thin (<4 words)"
  done < "$allow"
fi

# 5. Routing fixtures: table rows cover every runbook, every non-router
#    skill, and every intake arm hub declares.
fx="$root/references/routing-fixtures.md"
fxrows=$(grep -E '^[[:space:]]*\|' "$fx" 2>/dev/null | sed 's/<!--.*-->//g')
[ -n "$fxrows" ] || bad "routing fixtures contain zero table rows"
for rb in "$root"/runbooks/*.md; do
  printf '%s\n' "$fxrows" | grep -q "$(basename "$rb")" \
    || bad "routing fixtures never route to $(basename "$rb")"
done
for d in "$root"/skills/*/; do
  name=$(basename "$d"); [ "$name" = "mstack-help" ] && continue
  printf '%s\n' "$fxrows" | grep -q "\`$name\`" \
    || bad "routing fixtures never route to skill $name"
done
arms=$(section "$root/hub.md" "Intake gate" | sed -n 's/^\*\*\([A-Za-z][A-Za-z-]*\)\( —\| –\|\.\).*/\1/p' | sort -u)
[ -n "$arms" ] || bad "hub Intake gate yields zero arms (derived set empty)"
for arm in $arms; do
  printf '%s\n' "$fxrows" | grep -qw "$arm" \
    || bad "routing fixtures never exercise intake arm $arm"
done

# 6. Ordering stated; README derived lists == tree (scripts, runbooks,
#    skills, VERSION).
grep -q 'table order' "$root/skills/mstack-help/SKILL.md" || bad "mstack-help multi-match ordering unstated (no table-order rule)"
for s in "$root"/scripts/*.sh; do
  grep -q "$(basename "$s")" "$root/README.md" || bad "README scripts row omits $(basename "$s")"
done
rbrow=$(grep '^| `runbooks/`' "$root/README.md" | head -1)
for rb in "$root"/runbooks/*.md; do
  printf '%s' "$rbrow" | grep -qw "$(basename "$rb" .md)" \
    || bad "README runbooks list omits $(basename "$rb" .md)"
done
skrow=$(grep '^| `skills/`' "$root/README.md" | head -1)
for d in "$root"/skills/*/; do
  printf '%s' "$skrow" | grep -qw "$(basename "$d")" \
    || bad "README skills list omits $(basename "$d")"
done
if [ -f "$root/VERSION" ]; then
  ver=$(cat "$root/VERSION")
  grep -q "($ver)" "$root/README.md" || grep -q "\`$ver\`" "$root/README.md" \
    || bad "README version != VERSION file ($ver)"
fi

exit "$fail"
