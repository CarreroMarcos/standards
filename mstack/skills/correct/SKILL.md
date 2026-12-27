---
name: correct
description: Use when a mistake repeats — the second occurrence of a failure class, a correction you've already given once — and the fix must be structural instead of another paragraph. Not for capturing a session's lesson — that is `reflect`; correct prevents the recurrence, reflect records it.
---

## When to use

Same correction a second time, or a fix shipping as skimmed prose: mine it into structure.

## Procedure

1. **State the fix contract first** (`loop-contract-first`). Name the failure class, cite occurrences, name the pyramid layer attempted and why higher layers can't hold it, and name the proof. No contract, no fix.
2. **Place the correction at the highest layer that can hold it**
   (detail: `references/pyramid-and-guards.md`): **codebase** (bad state
   unrepresentable) → **static analysis** → **verification** → **prose**
   → **human review**. **Skip a layer only with a reason** recorded in
   the Output.
3. **Delete replaced prose**, same change; keep only the enforcer's why. **Prose left behind is a second source that will drift.**
4. **Count the class — never at one.** Counts at `values.md#correct-mining.class-threshold`; **one occurrence is an anecdote**. Sweep agent records, rank by recurrence.
5. **Prove the check on a real past mistake.** Every new check must fail on a real past mistake before it ships: run it against the old code and watch it fire. **A check that never failed proves nothing.** The check must fire identically locally and in CI.
6. **Pair every rule with its enforcer** (rule↔enforcer table). **A rule with no enforcer is a wish.** Retire rules whose mistake is unrepresentable; exceptions parked on the line with reason, expiry, approver. **Interim prose is not a correction:** stronger prose plus a dated ticket is an open deferral, never compliance, however labelled. A deferral holds only bounded — named expiry/trigger, observable predicate, consequence on slip (next release gated on the enforcer), and sign-off by someone other than who orders or benefits from it. Unbounded or self-signed: refused — the enforcer ships first, or the correction stays openly unshipped.

7. **Guard mechanics** (detail: references): yield by action rate, demote on evidence + human sign-off; near-miss valid fixture beside clean + planted-fail; quarantine flaky guards with owner + expiry.

## Output

- **The fix** — the class, the pyramid layer taken, why the higher layers couldn't hold it, and the check itself.
- **Deleted prose** — each rule, doc line, or comment the fix replaced, or `none — no prose carried this`.
- **Old occurrences** — cleaned, or each survivor with its named exception and expiry.
- **The mined lesson** (only when the class counted) — class, occurrences with evidence pointers, the proof (the past mistake the check fails on), and the rule↔enforcer row.
- **Skipped layers / deferrals** — each with reason, predicate, expiry, slip consequence, and second signer; a deferral is reported open, never as the fix.
- **Removed tests** — each with the criterion it met.
