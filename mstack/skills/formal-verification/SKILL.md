---
name: formal-verification
description: "Use when the risk is ordering — races, retries, duplicate delivery, stale writes, state machines — and example-based tests cannot reach the interleavings that break it. Builds and maintains an optional exhaustive check of one stated property; ordinary behavior stays with tdd and verify-app. Not for ordinary behavior tests."
---

# formal-verification

## When to use

A promise depends on ordering or every input in a class, and the failing
case is one nobody thought to test. Optional tier above tests when the
missed interleaving's cost is real and the surface models honestly.
User-drivable behavior: `verify-app`; single known bug: `tdd`.

## Procedure

### Create the check

1. **Pick the target by harm times reach** — promise whose break hurts most, breaking case tests reach least. Operator-named area first; else strongest, not easiest. One property per check.
2. **State the property in one sentence** (code's own nouns) plus one harm sentence. Needs a paragraph = target too big; cut it.
3. **Let the question pick the mechanism** (detail:
   `references/mechanisms.md`): ordering → exhaustive model (TLA+
   default); every-input claim → verifier on the code, or generated-input
   testing on the real code (Python: Hypothesis). Say why this mechanism.
4. **Keep the model honest to the code.** Modeled steps point at openable
   code, names from the repo, indivisible steps indivisible in code;
   bounds + assumptions stated beside the result.
5. **Prove the check can fail.** Before trusting a pass, break the guarded behavior on purpose — remove the guard, reorder the steps, drop the deduplication — and watch the check catch it. Then restore and confirm it returns to its prior verdict. A check never seen failing is decoration (`falsifiable-tests`).
6. **Findings stay findings.** When current code breaks the property, report the counterexample as a short sequence of steps in the code's words, with the harm sentence. Never weaken the property or shrink the model until it passes, and never fix product code inside this skill — the fix is its own change with its own authorization.
7. **Leave a rerunnable record in the target repo** — one rerun command; property, harm, mechanism + why, bounds, covered files/functions, sync commit. Never in mstack/.

### Maintain the check

Mirrors `verify-app` Phase B — one outcome per check (**in-sync** /
**updated** / **bug** / **blocked**; updated-and-bug is real), edit scope
confined to the verification, product gaps reported never papered,
never weaken a property to turn failure green. Full loop (sync-commit
diff, update-from-code, drift-versus-bug): `references/maintenance.md`.

## Output

- **Property and harm** — one sentence each.
- **Mechanism** — what runs the check, why it fits the question, and its bounds and assumptions.
- **Verdict** — holds/broken; in-sync/updated/bug/blocked; evidence + commits read; counterexample as steps with introducing commit; broken-variant run named; drift-vs-bug stated outright.
- **Record** — where the check and its coverage/sync record live in the target repo, and the one command that reruns it.
- **Not covered** — what the check does not reach, including new code that should be covered and is not.
