#!/usr/bin/env bash
# test-lints.sh — assert the mstack lints behave on their fixtures.
# Fails on any mismatch. Resolves paths relative to itself; run from anywhere.
set -u
dir=$(cd "$(dirname "$0")" && pwd -P)
pass=0; fail=0
expect() { # expect <want-exit> <description> <command...>
  local want=$1; shift; local desc=$1; shift
  if "$@" >/dev/null 2>&1; then got=0; else got=$?; fi
  if [ "$got" -eq "$want" ]; then pass=$((pass + 1))
  else fail=$((fail + 1)); echo "FAIL: $desc (want exit $want, got $got)"; fi
}
expect_output() { # expect_output <description> <grep-pattern> <command...>
  local desc=$1; shift; local pat=$1; shift
  out=$("$@" 2>&1 || true)
  if printf '%s\n' "$out" | grep -q "$pat"; then pass=$((pass + 1))
  else fail=$((fail + 1)); echo "FAIL: $desc (pattern '$pat' not in output)"; fi
}
expect_no_output() { # expect_no_output <description> <grep-pattern> <command...>
  local desc=$1; shift; local pat=$1; shift
  out=$("$@" 2>&1 || true)
  if printf '%s\n' "$out" | grep -q "$pat"; then fail=$((fail + 1)); echo "FAIL: $desc (pattern '$pat' found in output)"
  else pass=$((pass + 1)); fi
}

RV="$dir/check-refs.sh"; VV="$dir/check-values.sh"; FF="$dir/check-frontmatter.sh"; MX="$dir/check-matrix.sh"; CF="$dir/check-fixtures.sh"
FX="$dir/fixtures"; VM="$dir/../values.md"

# rg-less stub PATH: symlink everything except rg, so the scripts take
# their grep-fallback branches and we assert those behave identically.
# (Defined before first use — norv is called by expect lines below.)
# The default-path expects exercise the preferred tool (rg when present);
# the norv block deterministically covers the fallback.
if command -v rg >/dev/null 2>&1; then
  RG_PRESENT=1
else
  RG_PRESENT=0
  echo "test-lints: WARNING — rg not found; default-path expects exercise the grep branch (fallback covered deterministically via norv)"
fi
noroot=$(mktemp -d)
for f in /usr/bin/* /bin/*; do
  b=$(basename "$f"); [ "$b" = "rg" ] && continue
  [ -e "$noroot/$b" ] || ln -s "$f" "$noroot/$b" 2>/dev/null || true
done
norv() { PATH="$noroot" "$@"; }
# The portability guard's exit-2 arm needs a BSD grep to fire. Simulate it
# with a stub grep that always fails the probe (exit 1 → empty probe →
# guard fires exit 2).
badroot=$(mktemp -d)
printf '#!/usr/bin/env bash\nexit 1\n' > "$badroot/grep"
chmod +x "$badroot/grep"
badgv() { PATH="$badroot:$noroot" "$@"; }
expect 2 "check-values portability guard fires" badgv bash "$VV" "$VM" "$FX/check-values/clean.md"
# Wrong-token probe: a grep that returns a plausible-but-wrong token must
# still trip the guard's != "120s" comparison.
wrongroot=$(mktemp -d)
printf '#!/usr/bin/env bash\necho "999x"\n' > "$wrongroot/grep"
chmod +x "$wrongroot/grep"
wrongv() { PATH="$wrongroot:$noroot" "$@"; }
expect 2 "check-values guard fires on wrong probe" wrongv bash "$VV" "$VM" "$FX/check-values/clean.md"
# The portability guard's exit-2 arm needs a BSD grep to fire; GNU hosts
# always pass the probe, so that arm is untestable here by construction.

expect 0 "check-refs clean"            bash "$RV" "$FX/check-refs/clean.md"
expect 1 "check-refs violation"         bash "$RV" "$FX/check-refs/violation.md"
expect 0 "check-refs tmp-scratch pass"  bash "$RV" "$FX/check-refs/tmp-scratch.md"
expect 1 "check-refs tmp-bare flagged"  bash "$RV" "$FX/check-refs/tmp-bare.md"
expect 1 "check-refs source-violation"  bash "$RV" "$FX/check-refs/source-violation.md"
expect 1 "check-refs bare-external"      bash "$RV" "$FX/check-refs/bare-external.md"
expect_output "refs bare-external flags TESTING.md" "outside-repo reference 'TESTING.md'" bash "$RV" "$FX/check-refs/bare-external.md"
expect_output "refs bare-external flags MCP-SECURITY.md" "outside-repo reference 'MCP-SECURITY.md'" bash "$RV" "$FX/check-refs/bare-external.md"
expect_output "refs bare-external flags RULES-FILE-INTEGRITY.md" "outside-repo reference 'RULES-FILE-INTEGRITY.md'" bash "$RV" "$FX/check-refs/bare-external.md"
expect_output "refs bare-external flags CODE-QUALITY.md" "outside-repo reference 'CODE-QUALITY.md'" bash "$RV" "$FX/check-refs/bare-external.md"
expect_output "refs bare-external strips '(' from DEBUGGING.md" "outside-repo reference 'DEBUGGING.md'" bash "$RV" "$FX/check-refs/bare-external.md"
expect_output "refs bare-external strips ',' from SECRETS.md" "outside-repo reference 'SECRETS.md'" bash "$RV" "$FX/check-refs/bare-external.md"
expect 0 "check-refs source bare-external exempt" bash "$RV" "$FX/check-refs/source-bare-external.md"
expect_no_output "refs source bare WORKFLOW.md not flagged" "WORKFLOW.md" bash "$RV" "$FX/check-refs/source-bare-external.md"
expect_output "refs bare-external strips quote from WORKFLOW.md" "outside-repo reference 'WORKFLOW.md'" bash "$RV" "$FX/check-refs/bare-external.md"
expect_output "refs bare-external strips en-dash from LOGGING.md (C locale)" "outside-repo reference 'LOGGING.md'" env LC_ALL=C bash "$RV" "$FX/check-refs/bare-external.md"
expect_output "refs no-rg strips en-dash from LOGGING.md (C locale)" "outside-repo reference 'LOGGING.md'" norv env LC_ALL=C bash "$RV" "$FX/check-refs/bare-external.md"
expect_output "refs bare-external strips en-dash from LOGGING.md (default locale)" "outside-repo reference 'LOGGING.md'" bash "$RV" "$FX/check-refs/bare-external.md"
expect_output "refs no-rg strips en-dash from LOGGING.md (default locale)" "outside-repo reference 'LOGGING.md'" norv bash "$RV" "$FX/check-refs/bare-external.md"
expect 0 "check-refs prefixed-external not flagged" bash "$RV" "$FX/check-refs/prefixed-external.md"
expect_no_output "refs prefixed-external silent" "outside-repo reference" bash "$RV" "$FX/check-refs/prefixed-external.md"
expect 0 "check-values clean"           bash "$VV" "$VM" "$FX/check-values/clean.md"
expect 0 "check-values allowlisted"     bash "$VV" "$VM" "$FX/check-values/allowlisted.md"
expect 1 "check-values violation"       bash "$VV" "$VM" "$FX/check-values/violation.md"
expect 1 "check-values unknown ref"     bash "$VV" "$VM" "$FX/check-values/unknown-ref.md"
expect 0 "check-values TBD tolerated"   bash "$VV" "$VM" "$FX/check-values/tbd.md"
expect 0 "check-values self-skip"       bash "$VV" "$VM" "$VM"
expect 1 "check-values missing target"  bash "$VV" "$VM" "$FX/does-not-exist.md"
expect 1 "check-refs missing target"    bash "$RV" "$FX/does-not-exist.md"
expect 1 "check-refs no args"           bash "$RV"
expect_output "refs violation flags ../"      "outside-repo reference '\.\./"  bash "$RV" "$FX/check-refs/violation.md"
expect_output "refs violation flags ~/"       "outside-repo reference '~/'"  bash "$RV" "$FX/check-refs/violation.md"
expect_output "refs violation flags /root/"   "outside-repo reference '/root/'"  bash "$RV" "$FX/check-refs/violation.md"
expect_output "refs violation flags blob URL" "outside-repo reference 'github"  bash "$RV" "$FX/check-refs/violation.md"
expect_output "refs violation flags /home/" "outside-repo reference '/home/'"  bash "$RV" "$FX/check-refs/violation.md"
expect_output "values violation flags 120s"   "undeclared magic number '120s'"  bash "$VV" "$VM" "$FX/check-values/violation.md"
expect_output "values violation flags 2 rounds" "undeclared magic number '2 rounds'"  bash "$VV" "$VM" "$FX/check-values/violation.md"
expect_output "values violation flags 30 times" "undeclared magic number '30 times'"  bash "$VV" "$VM" "$FX/check-values/violation.md"
expect_output "values unknown ref named"      "unknown values.md reference 'nonexistent.value'"  bash "$VV" "$VM" "$FX/check-values/unknown-ref.md"
expect_output "refs no-rg flags ../" "outside-repo reference" norv bash "$RV" "$FX/check-refs/violation.md"
expect_output "values no-rg flags 120s" "undeclared magic number '120s'" norv bash "$VV" "$VM" "$FX/check-values/violation.md"
expect 1 "check-refs no-rg violation"   norv bash "$RV" "$FX/check-refs/violation.md"
expect 0 "check-refs no-rg clean"       norv bash "$RV" "$FX/check-refs/clean.md"
expect 1 "check-values no-rg violation" norv bash "$VV" "$VM" "$FX/check-values/violation.md"
expect 0 "check-values no-rg clean"     norv bash "$VV" "$VM" "$FX/check-values/clean.md"
expect 0 "check-refs no-rg tmp-scratch" norv bash "$RV" "$FX/check-refs/tmp-scratch.md"
expect 1 "check-refs no-rg tmp-bare"   norv bash "$RV" "$FX/check-refs/tmp-bare.md"
expect 1 "check-refs no-rg tmp-mixed"   norv bash "$RV" "$FX/check-refs/tmp-mixed.md"
expect 1 "check-refs no-rg src-violation" norv bash "$RV" "$FX/check-refs/source-violation.md"
expect_output "refs no-rg bare-external flags MCP-SECURITY.md" "outside-repo reference 'MCP-SECURITY.md'" norv bash "$RV" "$FX/check-refs/bare-external.md"
expect_output "refs no-rg bare-external strips '(' from DEBUGGING.md" "outside-repo reference 'DEBUGGING.md'" norv bash "$RV" "$FX/check-refs/bare-external.md"
expect_output "refs no-rg bare-external strips ',' from SECRETS.md" "outside-repo reference 'SECRETS.md'" norv bash "$RV" "$FX/check-refs/bare-external.md"
expect_output "refs no-rg bare-external strips quote from WORKFLOW.md" "outside-repo reference 'WORKFLOW.md'" norv bash "$RV" "$FX/check-refs/bare-external.md"
expect 0 "check-refs no-rg prefixed-external" norv bash "$RV" "$FX/check-refs/prefixed-external.md"
expect_no_output "refs no-rg prefixed-external silent" "outside-repo reference" norv bash "$RV" "$FX/check-refs/prefixed-external.md"
expect 0 "check-refs no-rg source bare-external" norv bash "$RV" "$FX/check-refs/source-bare-external.md"
expect 1 "check-values no-rg unknown-ref" norv bash "$VV" "$VM" "$FX/check-values/unknown-ref.md"
expect 0 "check-values no-rg allowlisted" norv bash "$VV" "$VM" "$FX/check-values/allowlisted.md"
expect 1 "check-values cofire"          bash "$VV" "$VM" "$FX/check-values/cofire.md"
expect_output "check-values cofire ref" "unknown values.md reference 'nope.value'" bash "$VV" "$VM" "$FX/check-values/cofire.md"
expect_output "check-values cofire num" "undeclared magic number '90s'" bash "$VV" "$VM" "$FX/check-values/cofire.md"
expect 1 "check-values tbd-ref"         bash "$VV" "$VM" "$FX/check-values/tbd-ref.md"
expect_output "check-values tbd-ref named" "unknown values.md reference 'missing.entry'" bash "$VV" "$VM" "$FX/check-values/tbd-ref.md"
# Self-hosting: the lints must pass on the shipped docs themselves.
expect 0 "values lint clean on docs" bash "$VV" "$VM" "$dir"/../hub.md "$dir"/../values.md "$dir"/../README.md "$dir"/../HARNESS.md "$dir"/../principles-distilled.md "$dir"/../references/eval-protocol.md "$dir"/../references/routing-fixtures.md
expect 0 "values lint clean on runbooks" bash "$VV" "$VM" "$dir"/../runbooks/*.md "$dir"/../runbooks/examples/*.md
expect 0 "values lint clean on skills" bash "$VV" "$VM" "$dir"/../skills/*/SKILL.md
expect 0 "frontmatter clean fixture" bash "$FF" "$FX/check-frontmatter/clean.md"
expect 0 "frontmatter block-scalar rule not a delimiter" bash "$FF" "$FX/check-frontmatter/block-scalar-rule.md"
expect 1 "frontmatter bad-colon fixture" bash "$FF" "$FX/check-frontmatter/bad-colon.md"
expect_output "frontmatter bad-colon reports line" "bad-colon.md:3:" bash "$FF" "$FX/check-frontmatter/bad-colon.md"
expect 1 "frontmatter missing file" bash "$FF" "$FX/check-frontmatter/nonexistent.md"
expect 1 "frontmatter unclosed fixture" bash "$FF" "$FX/check-frontmatter/missing-close.md"
expect_output "frontmatter unclosed reports" "never closed" bash "$FF" "$FX/check-frontmatter/missing-close.md"
expect 0 "frontmatter no-frontmatter fixture" bash "$FF" "$FX/check-frontmatter/no-frontmatter.md"
expect_no_output "frontmatter no-frontmatter silent" "no-frontmatter.md" bash "$FF" "$FX/check-frontmatter/no-frontmatter.md"
# check-frontmatter's PyYAML guard: a python3 that fails `import yaml`
# must trip the exit-2 arm and name PyYAML — never report files as bad.
noyamlroot=$(mktemp -d)
printf '#!/usr/bin/env bash\nexit 1\n' > "$noyamlroot/python3"
chmod +x "$noyamlroot/python3"
noyaml() { PATH="$noyamlroot:$PATH" "$@"; }
expect 2 "frontmatter PyYAML guard fires" noyaml bash "$FF" "$FX/check-frontmatter/clean.md"
expect_output "frontmatter PyYAML guard names PyYAML" "PyYAML" noyaml bash "$FF" "$FX/check-frontmatter/clean.md"
expect 0 "frontmatter empty file" bash "$FF" "$FX/check-frontmatter/empty.md"
expect 1 "frontmatter mixed files exit 1" bash "$FF" "$FX/check-frontmatter/clean.md" "$FX/check-frontmatter/bad-colon.md"
expect_output "frontmatter mixed reports bad file" "bad-colon.md:3:" bash "$FF" "$FX/check-frontmatter/clean.md" "$FX/check-frontmatter/bad-colon.md"
expect_no_output "frontmatter mixed silent on clean file" "clean.md" bash "$FF" "$FX/check-frontmatter/clean.md" "$FX/check-frontmatter/bad-colon.md"
expect 0 "frontmatter clean on docs" bash "$FF" "$dir"/../hub.md "$dir"/../values.md "$dir"/../README.md "$dir"/../HARNESS.md "$dir"/../principles-distilled.md "$dir"/../references/eval-protocol.md "$dir"/../references/routing-fixtures.md
expect 0 "frontmatter clean on runbooks" bash "$FF" "$dir"/../runbooks/*.md "$dir"/../runbooks/examples/*.md
expect 0 "frontmatter clean on skills" bash "$FF" "$dir"/../skills/*/SKILL.md
expect 0 "refs lint clean on docs" bash "$RV" "$dir"/../hub.md "$dir"/../values.md "$dir"/../README.md "$dir"/../HARNESS.md "$dir"/../principles-distilled.md "$dir"/../references/eval-protocol.md "$dir"/../references/routing-fixtures.md
expect 0 "refs lint clean on runbooks" bash "$RV" "$dir"/../runbooks/*.md "$dir"/../runbooks/examples/*.md
expect 0 "refs lint clean on skills" bash "$RV" "$dir"/../skills/*/SKILL.md
expect 0 "refs lint no-rg clean on runbooks" norv bash "$RV" "$dir"/../runbooks/*.md "$dir"/../runbooks/examples/*.md
expect 0 "refs lint no-rg clean on skills" norv bash "$RV" "$dir"/../skills/*/SKILL.md
expect 0 "values lint no-rg clean on runbooks" norv bash "$VV" "$VM" "$dir"/../runbooks/*.md "$dir"/../runbooks/examples/*.md
expect 0 "values lint no-rg clean on skills" norv bash "$VV" "$VM" "$dir"/../skills/*/SKILL.md
expect 1 "check-values no-rg tbd-ref" norv bash "$VV" "$VM" "$FX/check-values/tbd-ref.md"
expect_output "check-values no-rg tbd-ref named" "unknown values.md reference 'missing.entry'" norv bash "$VV" "$VM" "$FX/check-values/tbd-ref.md"
expect 1 "check-refs mixed targets" bash "$RV" "$FX/does-not-exist.md" "$FX/check-refs/clean.md" "$FX/check-refs/violation.md"
expect_output "check-refs mixed targets report" "violation.md:3:" bash "$RV" "$FX/does-not-exist.md" "$FX/check-refs/clean.md" "$FX/check-refs/violation.md"
expect 1 "check-values no values file"  bash "$VV" "$FX/does-not-exist.md" "$FX/check-values/clean.md"
expect 0 "check-fixtures clean fixture" bash "$CF" "$FX/check-fixtures/clean.md"
expect 1 "check-fixtures violation fixture exit 1" bash "$CF" "$FX/check-fixtures/clean.md" "$FX/check-fixtures/violation.md"
expect_output "check-fixtures bad prefix reported" "lacks P/F prefix" bash "$CF" "$FX/check-fixtures/violation.md"
expect_output "check-fixtures bad verdict reported" "not in {CLEAN, PROCEED, CONFIRM, BLOCKING, DESIRE, NEVER-ASKED}" bash "$CF" "$FX/check-fixtures/violation.md"
expect_output "check-fixtures duplicate reported" "duplicate row id 'P1'" bash "$CF" "$FX/check-fixtures/violation.md"
# Self-hosting: the shipped fixture must be structurally sound, and the
# router docs must actually reference it (a fixture nobody cites is a wish).
expect 0 "check-fixtures clean on routing-fixtures" bash "$CF" "$dir/../references/routing-fixtures.md"
expect 0 "fixture referenced in hub" grep -q "routing-fixtures" "$dir/../hub.md"
expect 0 "fixture referenced in skill-authoring-run" grep -q "routing-fixtures" "$dir/../runbooks/skill-authoring-run.md"
expect 0 "fixture referenced in values" grep -q "routing-fixtures" "$dir/../values.md"
# Apology-comment check (CODE-QUALITY section 4): planted apologies flag,
# shortcut:-marked and why-comments pass, quoted examples in docs pass,
# unknown or missing targets fail closed.
CA="$dir/check-apology-comments.sh"
expect 1 "apology violation.py flagged" bash "$CA" "$FX/check-apology-comments/violation.py"
expect_output "apology violation.py line reported" "violation.py:2: apology comment" bash "$CA" "$FX/check-apology-comments/violation.py"
expect 1 "apology violation.js flagged" bash "$CA" "$FX/check-apology-comments/violation.js"
expect 0 "apology clean fixture" bash "$CA" "$FX/check-apology-comments/clean.py"
expect 0 "apology quoted examples exempt" bash "$CA" "$FX/check-apology-comments/quoted.md"
expect 2 "apology unsupported type fails closed" bash "$CA" "$FX/check-apology-comments/unsupported.txt"
expect 2 "apology missing target fails closed" bash "$CA" "$FX/check-apology-comments/nope.py"
expect 2 "apology no args usage" bash "$CA"
expect_output "apology contraction line reported" "violation.py:8: apology comment" bash "$CA" "$FX/check-apology-comments/violation.py"
expect 1 "apology mixed marked and unmarked flagged" bash "$CA" "$FX/check-apology-comments/mixed.py"
expect_output "apology mixed prose mention reported" "mixed.py:3: apology comment" bash "$CA" "$FX/check-apology-comments/mixed.py"
expect_output "apology mixed bare line reported" "mixed.py:4: apology comment" bash "$CA" "$FX/check-apology-comments/mixed.py"
expect_no_output "apology mixed marked line silent" "mixed.py:2:" bash "$CA" "$FX/check-apology-comments/mixed.py"
expect_output "apology mixed late marker still reported" "mixed.py:5: apology comment" bash "$CA" "$FX/check-apology-comments/mixed.py"
expect 1 "apology violation.sql flagged" bash "$CA" "$FX/check-apology-comments/violation.sql"
expect_output "apology violation.sql line reported" "violation.sql:2: apology comment" bash "$CA" "$FX/check-apology-comments/violation.sql"
expect 1 "apology directory scan derived" bash "$CA" "$FX/check-apology-comments"
expect_output "apology directory scan reports violation.py" "violation.py:2: apology comment" bash "$CA" "$FX/check-apology-comments"
expect_output "apology directory scan reports violation.js" "violation.js:2: apology comment" bash "$CA" "$FX/check-apology-comments"
expect_output "apology directory scan reports violation.sql" "violation.sql:2: apology comment" bash "$CA" "$FX/check-apology-comments"
expect_no_output "apology directory scan silent on clean.py" "clean.py:" bash "$CA" "$FX/check-apology-comments"
expect_no_output "apology directory scan silent on quoted.md" "quoted.md:" bash "$CA" "$FX/check-apology-comments"
expect_output "apology block comment reported" "violation.js:4: apology comment" bash "$CA" "$FX/check-apology-comments/violation.js"
expect_output "apology block continuation reported" "violation.js:6: apology comment" bash "$CA" "$FX/check-apology-comments/violation.js"
expect_output "apology trailing comment reported" "violation.py:10: apology comment" bash "$CA" "$FX/check-apology-comments/violation.py"
expect 2 "apology mixed targets exit 2 wins" bash "$CA" "$FX/check-apology-comments/violation.py" "$FX/check-apology-comments/nope.py"
apology_all_hits() {
  local out n
  out=$(bash "$CA" "$FX/check-apology-comments/violation.py" 2>&1)
  for n in 2 4 6 8 10; do
    printf '%s\n' "$out" | grep -q "violation.py:$n: apology comment" || return 1
  done
}
expect 0 "apology single run reports every hit" apology_all_hits
apology_git_prune() {
  local root rc
  root=$(mktemp -d)
  mkdir -p "$root/.git"
  printf '# hacky but works\n' > "$root/.git/planted.py"
  printf '# The vendor returns an error body with a 200 status.\n' > "$root/clean.py"
  bash "$CA" "$root"
  rc=$?
  rm -rf "$root"
  return "$rc"
}
expect 0 "apology directory scan prunes .git" apology_git_prune
expect 0 "apology clean.js shortcut exempt" bash "$CA" "$FX/check-apology-comments/clean.js"
expect 0 "apology clean.sql shortcut exempt" bash "$CA" "$FX/check-apology-comments/clean.sql"
expect_no_output "apology directory scan silent on clean.js" "clean.js:" bash "$CA" "$FX/check-apology-comments"
expect_no_output "apology directory scan silent on clean.sql" "clean.sql:" bash "$CA" "$FX/check-apology-comments"
expect 1 "apology violation.toml flagged" bash "$CA" "$FX/check-apology-comments/violation.toml"
expect_output "apology violation.toml line reported" "violation.toml:2: apology comment" bash "$CA" "$FX/check-apology-comments/violation.toml"
expect 1 "apology violation.lua flagged" bash "$CA" "$FX/check-apology-comments/violation.lua"
expect_output "apology violation.lua line reported" "violation.lua:2: apology comment" bash "$CA" "$FX/check-apology-comments/violation.lua"
# Unreadable-file branch: a sed that fails must exit 2, never pass clean.
badsedroot=$(mktemp -d)
printf '#!/usr/bin/env bash\nexit 1\n' > "$badsedroot/sed"
chmod +x "$badsedroot/sed"
badsedv() { PATH="$badsedroot:$PATH" "$@"; }
expect 2 "apology unreadable file fails closed" badsedv bash "$CA" "$FX/check-apology-comments/clean.py"
expect_output "apology unreadable file named" "cannot read:" badsedv bash "$CA" "$FX/check-apology-comments/clean.py"
rm -rf "$badsedroot"
expect_output "apology violation.sql block line reported" "violation.sql:3: apology comment" bash "$CA" "$FX/check-apology-comments/violation.sql"
expect 0 "apology clean.c block shortcut exempt" bash "$CA" "$FX/check-apology-comments/clean.c"
expect_no_output "apology directory scan silent on clean.c" "clean.c:" bash "$CA" "$FX/check-apology-comments"
expect_output "apology directory scan reports violation.toml" "violation.toml:2: apology comment" bash "$CA" "$FX/check-apology-comments"
expect_output "apology directory scan reports violation.lua" "violation.lua:2: apology comment" bash "$CA" "$FX/check-apology-comments"
expect_output "apology directory scan reports mixed.py" "mixed.py:4: apology comment" bash "$CA" "$FX/check-apology-comments"
expect_no_output "apology directory scan silent on mixed marked line" "mixed.py:2:" bash "$CA" "$FX/check-apology-comments"
expect 1 "apology mixed.js late marker flagged" bash "$CA" "$FX/check-apology-comments/mixed.js"
expect_output "apology mixed.js late line reported" "mixed.js:3: apology comment" bash "$CA" "$FX/check-apology-comments/mixed.js"
expect_no_output "apology mixed.js leading marker silent" "mixed.js:1:" bash "$CA" "$FX/check-apology-comments/mixed.js"
expect_no_output "apology mixed.js trailing marker silent" "mixed.js:2:" bash "$CA" "$FX/check-apology-comments/mixed.js"
expect 0 "apology clean.sh identifier and hash-in-code pass" bash "$CA" "$FX/check-apology-comments/clean.sh"
expect_no_output "apology directory scan silent on clean.sh" "clean.sh:" bash "$CA" "$FX/check-apology-comments"
expect_output "apology directory scan reports mixed.js" "mixed.js:3: apology comment" bash "$CA" "$FX/check-apology-comments"
# Documented limitation pinned: heredoc bodies and multi-line string
# interiors are not stripped, so these flag today by design.
expect 1 "apology heredoc limitation pinned" bash "$CA" "$FX/check-apology-comments/limitation.sh"
expect_output "apology heredoc line reported" "limitation.sh:6: apology comment" bash "$CA" "$FX/check-apology-comments/limitation.sh"
expect 1 "apology docstring limitation pinned" bash "$CA" "$FX/check-apology-comments/limitation.py"
expect_output "apology docstring line reported" "limitation.py:4: apology comment" bash "$CA" "$FX/check-apology-comments/limitation.py"
apology_js_hits_exact() {
  local out lines
  out=$(bash "$CA" "$FX/check-apology-comments/violation.js" 2>&1)
  lines=$(printf '%s\n' "$out" | sed -n 's/.*violation\.js:\([0-9]*\):.*/\1/p' | tr '\n' ' ')
  [ "$lines" = "2 4 6 " ]
}
expect 0 "apology slash hits exact, deduped" apology_js_hits_exact
expect_output "apology directory scan recurses nested" "nested/violation.py:2: apology comment" bash "$CA" "$FX/check-apology-comments"
expect_output "apology directory scan reports limitation.sh" "limitation.sh:6: apology comment" bash "$CA" "$FX/check-apology-comments"
expect_output "apology directory scan reports limitation.py" "limitation.py:4: apology comment" bash "$CA" "$FX/check-apology-comments"
expect_no_output "apology directory scan skips unknown types" "unsupported.txt:" bash "$CA" "$FX/check-apology-comments"
apology_unknown_only_dir() {
  local root rc
  root=$(mktemp -d)
  printf 'not source, never scanned\n' > "$root/notes.txt"
  bash "$CA" "$root"
  rc=$?
  rm -rf "$root"
  return "$rc"
}
expect 0 "apology unknown-only directory passes" apology_unknown_only_dir
apology_dir_sed_failure() {
  local root stub rc out
  root=$(mktemp -d)
  stub=$(mktemp -d)
  printf '# clean\n' > "$root/unreadable.py"
  printf '# hacky but works\n' > "$root/sibling.py"
  printf '#!/usr/bin/env bash\ncase " $* " in *unreadable*) exit 1 ;;\nesac\nexec /usr/bin/sed "$@"\n' > "$stub/sed"
  chmod +x "$stub/sed"
  out=$(PATH="$stub:$PATH" bash "$CA" "$root" 2>&1)
  rc=$?
  rm -rf "$root" "$stub"
  [ "$rc" -eq 2 ] && printf '%s\n' "$out" | grep -q 'sibling.py:1: apology comment'
}
expect 0 "apology dir scan sed failure exits 2, sibling still reported" apology_dir_sed_failure
# Self-hosting + reachability: the shipped scripts pass their own check,
# and the rule's home and the README both name the check.
expect 0 "apology clean on shipped scripts" bash "$CA" "$dir"/*.sh
expect 0 "apology check named in CODE-QUALITY" grep -q "check-apology-comments" "$dir/../../standards/CODE-QUALITY.md"
expect 0 "apology check named in README" grep -q "check-apology-comments" "$dir/../README.md"
expect_output "check-values zero args usage" "usage:" bash "$VV"
expect 1 "check-refs tmp-mixed flagged" bash "$RV" "$FX/check-refs/tmp-mixed.md"
expect 0 "decades allowlisted" bash "$VV" "$FX/check-values/values-allow-1970s.md" "$FX/check-values/decades.md"
expect 1 "decades flagged without allowlist" bash "$VV" "$VM" "$FX/check-values/decades.md"
expect 0 "tbd suppresses number" bash "$VV" "$VM" "$FX/check-values/tbd-number.md"
# Script-behavior tests use self-contained fixtures only, so a script
# regression is distinguishable from documentation drift.
expect 0 "matrix clean fixture" bash "$MX" "$FX/check-matrix/clean.md"
expect 1 "matrix mismatch flagged" bash "$MX" "$FX/check-matrix/mismatch.md"
expect 1 "matrix split mismatch flagged" bash "$MX" "$FX/check-matrix/split-mismatch.md"
expect 0 "matrix unsupported cell clean" bash "$MX" "$FX/check-matrix/unsupported-clean.md"
expect 1 "matrix missing notes flagged" bash "$MX" "$FX/check-matrix/no-notes.md"
expect_output "matrix missing notes message" "no 'cells filled' notes line" bash "$MX" "$FX/check-matrix/no-notes.md"
expect 1 "matrix malformed notes flagged" bash "$MX" "$FX/check-matrix/malformed-notes.md"
expect_output "matrix malformed notes message" "unparseable notes line" bash "$MX" "$FX/check-matrix/malformed-notes.md"
expect 1 "matrix unsupported mismatch flagged" bash "$MX" "$FX/check-matrix/unsupported-mismatch.md"
expect_output "matrix unsupported mismatch message" "unsupported mismatch" bash "$MX" "$FX/check-matrix/unsupported-mismatch.md"
expect 0 "matrix two tables clean" bash "$MX" "$FX/check-matrix/two-tables-clean.md"
expect 1 "matrix unknown status flagged" bash "$MX" "$FX/check-matrix/unknown-status.md"
expect_output "matrix unknown status message" "unrecognized cell status" bash "$MX" "$FX/check-matrix/unknown-status.md"
expect 1 "matrix usage error on no arg" bash "$MX"
expect_output "matrix usage message" "usage:" bash "$MX"
expect 0 "matrix first notes line wins" bash "$MX" "$FX/check-matrix/two-notes-lines.md"
# Docs-consistency check (separate): the live HARNESS.md matrix must match
# its own notes line. Fails on docs drift, not script bugs.
expect 0 "docs: matrix totals match notes" bash "$MX" "$dir"/../HARNESS.md

# Rules-file integrity gate (standards/RULES-FILE-INTEGRITY.md rule 1):
# extract both grep -P patterns from the doc itself — never a copy here —
# so a range typo in the doc fails this suite. Fixtures under
# fixtures/rules-integrity/ carry exact invisible codepoints on purpose.
RFI="$dir/../../standards/RULES-FILE-INTEGRITY.md"
rfi_hard=$(sed -n '/grep -rqP "\[/{s/.*grep -rqP "//; s/" <rules-dir>.*//; p;}' "$RFI")
rfi_guarded=$(sed -n '/grep -rqP "(?</{s/.*grep -rqP "//; s/" <rules-dir>.*//; p;}' "$RFI")
# Fingerprint guard: extraction drift (an earlier matching line, a reformat)
# must fail loudly here instead of silently testing the wrong regex, and the
# extracted patterns are validated before any is executed as PCRE.
rfi_fingerprint() {
  case "$rfi_hard" in *'\x{200B}'*'\x{2060}'*) ;; *) return 1 ;; esac
  case "$rfi_guarded" in '(?<!'*'\x{FE00}'*) ;; *) return 1 ;; esac
  [ "${#rfi_hard}" -ge 50 ] && [ "${#rfi_hard}" -le 2000 ] &&
    [ "${#rfi_guarded}" -ge 50 ] && [ "${#rfi_guarded}" -le 2000 ]
}
expect 0 "rfi gate extraction fingerprints" rfi_fingerprint
rfi_gate() { # exit 0 pass, 1 flagged, 2 pattern extraction failed
  [ -n "$rfi_hard" ] && [ -n "$rfi_guarded" ] || return 2
  if LC_ALL=C.UTF-8 grep -qP "$rfi_hard" "$1"; then return 1; fi
  if LC_ALL=C.UTF-8 grep -qP "$rfi_guarded" "$1"; then return 1; fi
  return 0
}
expect 0 "rfi gate pass emoji variation selectors" rfi_gate "$FX/rules-integrity/pass-emoji-vs.md"
expect 0 "rfi gate pass subdivision flag" rfi_gate "$FX/rules-integrity/pass-subdivision-flag.md"
expect 0 "rfi gate pass Mongolian letter+FVS" rfi_gate "$FX/rules-integrity/pass-mongolian-fvs.md"
expect 0 "rfi gate pass plain ASCII" rfi_gate "$FX/rules-integrity/pass-plain-ascii.md"
expect 1 "rfi gate flags bare VS after ASCII" rfi_gate "$FX/rules-integrity/fail-bare-vs-ascii.md"
expect 1 "rfi gate flags VS chained after FVS" rfi_gate "$FX/rules-integrity/fail-vs-after-fvs.md"
expect 1 "rfi gate flags tag chars outside subdivision" rfi_gate "$FX/rules-integrity/fail-tag-outside-subdivision.md"
expect 1 "rfi gate flags garbled subdivision tag" rfi_gate "$FX/rules-integrity/fail-garbled-subdivision.md"
expect 1 "rfi gate flags FVS+VS bypass" rfi_gate "$FX/rules-integrity/fail-fvs-vs-bypass.md"
expect 1 "rfi gate flags hard-class zero-width" rfi_gate "$FX/rules-integrity/fail-hard-zero-width.md"
expect 1 "rfi gate flags FVS after Mongolian birga" rfi_gate "$FX/rules-integrity/fail-birga-fvs.md"
expect 1 "rfi gate flags VS after Mongolian birga" rfi_gate "$FX/rules-integrity/fail-birga-vs.md"
# Extraction-failure branch: empty patterns must exit 2, never pass.
rfi_gate_no_patterns() { (rfi_hard=''; rfi_guarded=''; rfi_gate "$1"); }
expect 2 "rfi gate extraction failure exits 2" rfi_gate_no_patterns "$FX/rules-integrity/pass-plain-ascii.md"

# Shipped instruction surface: rule 1 applies to this repo's own rules
# files, not only fixtures. Rule 3 (bypass phrases) stays human-review:
# quoted security-education examples would ship red.
rfi_shipped() {
  local f bad=0
  for f in "$dir/../../AGENTS.md" "$dir/../../AGENTS-PUBLIC.md" \
           "$dir/../../standards/"*.md "$dir/../../standards/languages/"*.md \
           "$dir/../../skills/"*/SKILL.md "$dir/../../skills/"*/references/*.md \
           "$dir/"*.md "$dir/skills/"*/SKILL.md \
           "$dir/skills/"*/references/*.md "$dir/runbooks/"*.md \
           "$dir/runbooks/examples/"*.md "$dir/references/"*.md; do
    rfi_gate "$f" || { echo "rfi flagged: $f"; bad=1; }
  done
  return $bad
}
expect 0 "rfi gate clean on shipped instruction surface" rfi_shipped

# Root<->mstack copy parity (hunt-bugs, simplify): root is canonical, the
# mstack copy is a declared delta. Normalized diff must be empty outside
# path prefixes, declaration lines, and the declared disposition lines.
copy_norm() {
  sed -E 's#skills/(hunt-bugs|simplify|demo)/references/#references/#g' "$1" \
    | grep -vE 'Canonical copy|Declared self-contained delta|^- Disposition: |^- Keep a trigger that takes the form' \
    | sed -e 's/[[:space:]]*$//' | grep -v '^$'
}
copy_parity() { diff <(copy_norm "$1") <(copy_norm "$2") >/dev/null; }
expect 0 "copy parity clean fixture" copy_parity "$FX/copy-parity/clean-root.md" "$FX/copy-parity/clean-mstack.md"
expect 1 "copy parity planted drift flagged" copy_parity "$FX/copy-parity/clean-root.md" "$FX/copy-parity/planted-mstack.md"
for pair in \
  "skills/hunt-bugs/SKILL.md mstack/skills/hunt-bugs/SKILL.md" \
  "skills/hunt-bugs/references/bug-classes.md mstack/skills/hunt-bugs/references/bug-classes.md" \
  "skills/simplify/SKILL.md mstack/skills/simplify/SKILL.md" \
  "skills/simplify/references/signals.md mstack/skills/simplify/references/signals.md" \
  "skills/simplify/references/checklist.md mstack/skills/simplify/references/checklist.md"; do
  set -- $pair
  expect 0 "copy parity $1" copy_parity "$dir/../../$1" "$dir/../../$2"
done
DP="$dir/check-declared-delta-parity.sh"
expect 0 "declared-delta parity real tree" bash "$DP"
expect 0 "declared-delta parity clean fixture" bash "$DP" "$FX/check-declared-delta-parity/clean"
expect 1 "declared-delta parity drift fixture" bash "$DP" "$FX/check-declared-delta-parity/drift"
expect_output "declared-delta parity names drifted file" "drift outside declared deltas" bash "$DP" "$FX/check-declared-delta-parity/drift"
expect 2 "declared-delta parity missing root exit 2" bash "$DP" "$FX/check-declared-delta-parity/no-such"
expect 1 "declared-delta parity file-set drift fixture" bash "$DP" "$FX/check-declared-delta-parity/extra-file"
expect_output "declared-delta parity names extra file" "file sets differ" bash "$DP" "$FX/check-declared-delta-parity/extra-file"
expect 2 "declared-delta parity usage error exit 2" bash "$DP" arg1 arg2
expect 1 "declared-delta parity body disposition line not masked" bash "$DP" "$FX/check-declared-delta-parity/reworded-delta"
expect 2 "declared-delta parity missing skill tree exit 2" bash "$DP" "$FX/check-declared-delta-parity/missing-tree"
expect 1 "declared-delta parity write-handoff seams not masked in hunt-bugs" bash "$DP" "$FX/check-declared-delta-parity/seam-isolation"
expect 0 "declared-delta parity reworded seam/header tolerated" bash "$DP" "$FX/check-declared-delta-parity/reworded-seam"
expect 1 "declared-delta parity write-handoff body drift detected" bash "$DP" "$FX/check-declared-delta-parity/write-handoff-drift"
expect 0 "declared-delta parity write-handoff reference prefix normalized" bash "$DP" "$FX/check-declared-delta-parity/reference-path"
expect 1 "declared-delta parity body seam line past header not masked" bash "$DP" "$FX/check-declared-delta-parity/write-handoff-body-seam"
# handoff.note-words SSOT vs canonical skill literal: a values edit must not
# leave skills/write-handoff's hard-coded budget silently stale.
expect 0 "handoff note-words value matches canonical skill literal" bash -c 'v=$(awk "/^### handoff.note-words/{f=1} f && /^Value:/{print \$2; exit}" "$1"); grep -q "Stay inside $v words" "$2"' _ "$VM" "$dir/../../skills/write-handoff/SKILL.md"

# AGENTS twin parity: root AGENTS.md / AGENTS-PUBLIC.md must not drift.
AP="$dir/check-agents-parity.sh"
expect 0 "agents parity clean fixture" bash "$AP" "$FX/agents-parity/clean-a.md" "$FX/agents-parity/clean-b.md"
expect 1 "agents parity drift flagged" bash "$AP" "$FX/agents-parity/clean-a.md" "$FX/agents-parity/drift-b.md"
expect 1 "agents parity inline-pointer tail drift flagged" bash "$AP" "$FX/agents-parity/inline-drift-a.md" "$FX/agents-parity/inline-drift-b.md"
expect 0 "agents parity starter-local annotation normalized" bash "$AP" "$FX/agents-parity/starter-local-a.md" "$FX/agents-parity/starter-local-b.md"
expect 0 "agents parity repo-specific content ignored" bash "$AP" "$FX/agents-parity/repo-specific-a.md" "$FX/agents-parity/repo-specific-b.md"
expect 0 "agents parity end-of-line pointer normalized" bash "$AP" "$FX/agents-parity/eol-pointer-a.md" "$FX/agents-parity/eol-pointer-b.md"
expect 0 "agents parity multi-section pointer normalized" bash "$AP" "$FX/agents-parity/multi-section-a.md" "$FX/agents-parity/multi-section-b.md"
expect 2 "agents parity missing inputs exit 2" bash "$AP" "$FX/agents-parity/no-such-a.md" "$FX/agents-parity/no-such-b.md"

HP="$dir/check-help-parity.sh"
expect 0 "help parity clean fixture" bash "$HP" "$FX/check-help-parity/clean/skills"
expect 1 "help parity missing row flagged" bash "$HP" "$FX/check-help-parity/missing-row/skills"
expect 1 "help parity extra row flagged" bash "$HP" "$FX/check-help-parity/extra-row/skills"
expect 1 "help parity duplicate row flagged" bash "$HP" "$FX/check-help-parity/duplicate-row/skills"
expect 1 "help parity bad frontmatter flagged" bash "$HP" "$FX/check-help-parity/bad-frontmatter/skills"
expect_output "help parity names unrouted skill" "beta has 0 routing rows" bash "$HP" "$FX/check-help-parity/missing-row/skills"
expect 2 "help parity missing dir exit 2" bash "$HP" "$FX/check-help-parity/no-such/skills"
expect 1 "help parity missing SKILL.md flagged" bash "$HP" "$FX/check-help-parity/missing-skillmd/skills"
expect 1 "help parity empty description flagged" bash "$HP" "$FX/check-help-parity/empty-description/skills"
expect 2 "help parity empty skills dir exit 2" bash "$HP" "$FX/check-help-parity/empty/skills"
expect 0 "help parity clean on shipped tree" bash "$HP"
expect 0 "agents parity clean on root pair" bash "$AP"

# Wiring guards (check-wiring.sh): derived routing/contract consistency.
# Each fixture tree plants one recurrence class; clean must pass, each
# planted tree must fail — a check that cannot fail proves nothing.
CW="$dir/check-wiring.sh"
expect 0 "wiring clean fixture" bash "$CW" "$FX/check-wiring/clean"
for fx in steering-drift steering-second-block principle-charset five-principle-bogus orphan-skill route-only allowlist-missing inline-negation frontmatter-body unrouted-runbook reply-slot enum enum-zero enum-metachar gate-enum resume-schema park-state fixture-coverage intake-arm stale-allowlist allowlist-redundant allowlist-duplicate allowlist-thin-reason readme-scripts readme-version readme-list; do
  expect 1 "wiring $fx flagged" bash "$CW" "$FX/check-wiring/$fx"
done
expect_output "wiring steering names missing principle" "new-principle" bash "$CW" "$FX/check-wiring/steering-drift"
expect_output "wiring enum names bogus value" "report-only" bash "$CW" "$FX/check-wiring/enum"
expect_output "wiring gate-enum names bogus value" "bogus-gate" bash "$CW" "$FX/check-wiring/gate-enum"
expect_output "wiring enum-zero named" "zero values" bash "$CW" "$FX/check-wiring/enum-zero"
expect_output "wiring allowlist-redundant named" "redundant" bash "$CW" "$FX/check-wiring/allowlist-redundant"
expect_output "wiring park-state names owner" "state-owning runbook alpha" bash "$CW" "$FX/check-wiring/park-state"
expect 2 "wiring no-hub exits 2" bash "$CW" "$FX/check-wiring/no-hub"
expect_output "wiring five-principle names bogus token" "bogus-principle" bash "$CW" "$FX/check-wiring/five-principle-bogus"
expect_output "wiring allowlist-missing names route-only skill" "skill why route-only" bash "$CW" "$FX/check-wiring/allowlist-missing"
expect_output "wiring enum-metachar literal plus required" "fix+regate" bash "$CW" "$FX/check-wiring/enum-metachar"
expect 0 "wiring inline-substring negation words whole-word only" bash "$CW" "$FX/check-wiring/inline-substring"
expect 0 "wiring enum value at predicate end token" bash "$CW" "$FX/check-wiring/enum-end-token"
expect 0 "wiring clean on shipped tree" bash "$CW"
expect 0 "wiring no-rg clean on shipped tree" norv bash "$CW"

# Deterministic shape lints (2026-12-26 bundle): budget, pointers,
# description shape, superseded patterns. Planted-fail fixtures per
# defect class + clean on shipped tree.
SB="$dir/check-skill-budget.sh"; RP="$dir/check-reference-pointers.sh"
DS="$dir/check-description-shape.sh"; SP="$dir/check-superseded-patterns.sh"
expect 0 "skill budget clean fixture (help exempt)" bash "$SB" "$FX/check-skill-budget/clean"
expect 1 "skill budget over flagged" bash "$SB" "$FX/check-skill-budget/over"
expect_output "skill budget names count" "is 5[0-9][0-9] words" bash "$SB" "$FX/check-skill-budget/over"
expect 2 "skill budget missing root exit 2" bash "$SB" "$FX/check-skill-budget/no-such"
expect 0 "skill budget clean on shipped tree" bash "$SB"
expect 0 "reference pointers clean fixture" bash "$RP" "$FX/check-reference-pointers/clean"
expect 1 "reference pointers dangling flagged" bash "$RP" "$FX/check-reference-pointers/dangling"
expect 1 "reference pointers dangling mstack/references flagged" bash "$RP" "$FX/check-reference-pointers/dangling-mstack"
expect 1 "reference pointers ambiguous flagged" bash "$RP" "$FX/check-reference-pointers/ambiguous"
expect_output "reference pointers ambiguous named" "ambiguous pointer" bash "$RP" "$FX/check-reference-pointers/ambiguous"
expect 1 "reference pointers bad anchor flagged" bash "$RP" "$FX/check-reference-pointers/bad-anchor"
expect 2 "reference pointers missing root exit 2" bash "$RP" "$FX/check-reference-pointers/no-such"
expect 0 "reference pointers clean on shipped tree" bash "$RP"
expect 0 "description shape clean fixture" bash "$DS" "$FX/check-description-shape/clean"
expect 1 "description shape bad name flagged" bash "$DS" "$FX/check-description-shape/bad-name"
expect 1 "description shape non-kebab directory flagged" bash "$DS" "$FX/check-description-shape/bad-dir"
expect 1 "description shape bad start flagged" bash "$DS" "$FX/check-description-shape/bad-start"
expect 1 "description shape missing Not-for flagged" bash "$DS" "$FX/check-description-shape/missing-notfor"
expect_output "description shape missing Not-for named" "lacks 'Not for'" bash "$DS" "$FX/check-description-shape/missing-notfor"
expect 2 "description shape missing root exit 2" bash "$DS" "$FX/check-description-shape/no-such"
expect 0 "description shape clean on shipped tree" bash "$DS"
expect 0 "superseded patterns clean fixture" bash "$SP" "$FX/check-superseded-patterns/clean" "$FX/check-superseded-patterns/denylist.txt"
expect 1 "superseded patterns violation flagged" bash "$SP" "$FX/check-superseded-patterns/violation" "$FX/check-superseded-patterns/denylist.txt"
expect_output "superseded patterns names hit" "docs/plan.md" bash "$SP" "$FX/check-superseded-patterns/violation" "$FX/check-superseded-patterns/denylist.txt"
expect 0 "superseded patterns historical marked line exempt" bash "$SP" "$FX/check-superseded-patterns/historical" "$FX/check-superseded-patterns/denylist.txt"
expect 2 "superseded patterns empty denylist exit 2" bash "$SP" "$FX/check-superseded-patterns/clean" "$FX/check-superseded-patterns/empty-denylist.txt"
expect 0 "superseded patterns clean on shipped tree" bash "$SP"

echo "test-lints: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
