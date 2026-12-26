---
name: correct
description: Use when a mistake repeats — the second occurrence of a failure class, a correction you've already given once — and the fix must be structural instead of another paragraph. Not for capturing a session's lesson — that is `reflect`; correct prevents the recurrence, reflect records it.
---

## When to use

Same correction needed a second time, or a fix about to ship as prose
agents will skim past. Mine the lesson into structure, not text.

## Procedure

1. **State the fix contract first** (`loop-contract-first`). Before touching anything: name the failure class, cite the occurrences (commits, reverts, corrections), name the pyramid layer you are attempting and why the higher layers can't hold it, and name what the proof will look like. A fix with no contract is a guess.
2. **Place the correction at the highest layer that can hold it**
   (detail: `references/pyramid-and-guards.md`): **codebase** (bad state
   unrepresentable) → **static analysis** → **verification** → **prose**
   → **human review**. **Skip a layer only with a reason** recorded in
   the Output.
3. **Delete the prose the fix replaces**, same change; keep only the why explaining the enforcer. **Prose left behind is a second source that will drift.**
4. **Count the class — never at one.** Counts at `values.md#correct-mining.class-threshold`; **one occurrence is an anecdote**. Sweep records agents leave (reviews, ledgers, transcripts), rank by recurrence.
5. **Prove the check on a real past mistake.** Every new check must fail on a real past mistake before it ships: run it against the old code and watch it fire. **A check that never failed proves nothing.** The check must fire identically locally and in CI.
6. **Pair every rule with its enforcer** (rule↔enforcer table). **A rule with no enforcer is a wish.** Retire rules whose mistake is unrepresentable; exceptions parked on the line with reason, expiry, approver.

7. **Guard mechanics** (detail: references): measure yield by action
   rate, demote on evidence with human sign-off; ship a near-miss valid
   fixture beside clean + planted-fail; quarantine flaky guards visibly
   with owner + expiry forcing fix-or-delete.

## Output

- **The fix** — the class, the pyramid layer taken, why the higher layers couldn't hold it, and the check itself.
- **Deleted prose** — each rule, doc line, or comment the fix replaced, or `none — no prose carried this`.
- **Old occurrences** — cleaned, or each survivor with its named exception and expiry.
- **The mined lesson** (only when the class counted) — class, occurrences with evidence pointers, the proof (the past mistake the check fails on), and the rule↔enforcer row.
- **Skipped layers** — each with its reason.
- **Removed tests** — each with the criterion it met.
