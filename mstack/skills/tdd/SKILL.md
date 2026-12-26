---
name: tdd
description: >
  Use when a known bug or new behavior has a cheap, local test path — write the failing test first, confirm it fails for the intended reason, then fix. Not for latent bugs with no reported symptom — those go to hunt-bugs.
---

## When to use

A known bug (or new behavior) can be made executable before the fix —
a unit, a focused regression check, anything fast and local. The test
exists before the fix, not after it.

**Boundary:** known bug with a symptom → here. Latent bugs hiding in
working code, no symptom yet → `hunt-bugs`, which hands proven triggers
back here as regression tests.

Do not force it. When the test path is unclear, expensive,
integration-heavy, or needs production-only state, use the skip
contract below instead.

## Procedure

1. **Name the intended behavior** in one sentence first. A test from a
   vague intention encodes the vagueness.
2. **Write the failing test first** — the smallest check implicating
   the bug, encoding intended behavior, never mirroring the current
   implementation. Passing against broken code = describing the bug.
3. **Run it before the fix — and read the failure.** It must point at
   the code you are about to change, not a test typo, bad fixture, or
   setup error. Red for the wrong reason proves nothing
   (`loop-before-theory`).
4. **Make the smallest fix that turns it green.** Change production
   code, not the test. Never edit a test to match a wrong
   implementation; never weaken an assertion unless the expected
   behavior genuinely changed and you can say why.
5. **Rerun and bracket.** Failing-before and passing-after, each
   observed directly (`prove-completion`). Run the nearby tests too; a
   fix that breaks its neighbors is not a fix.

## Bad tests

**A bad test is worse than no test** — kill or rewrite on sight. The
criteria: cannot fail, tests the mock, encodes implementation, flaky
by construction, expensive for a small fix, redundant with a kept
test's assertion. Load `references/bad-tests.md` when
judging whether a test earns its place.

The license covers bad tests by those criteria only. Deleting
anything outside them — a test that merely fails, product code,
config — requires destructive-scope confirmation first: state the
exact scope and wait for the human.

## The skip contract

When TDD does not apply, **state why in one sentence** — "no cheap
local path: needs the staging cluster" — then use and name the closest
executable check (script, repro command, log assertion). Skipping
silently is the failure mode; an unstated skip is indistinguishable
from laziness.

## Output

Per fix, report the evidence:

- **Failing-before** — which check, and what broke where, read directly.
- **Passing-after** — same check green, plus nearby validation.
- **Skipped-with-reason** — the one-sentence reason + closest check used.
- **Removed-on-criterion** — each test killed/rewritten + its criterion.
