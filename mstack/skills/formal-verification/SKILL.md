---
name: formal-verification
description: "Use when the risk is ordering — races, retries, duplicate delivery, stale writes, state machines — and example-based tests cannot reach the interleavings that break it. Builds and maintains an optional exhaustive check of one stated property; ordinary behavior stays with tdd and verify-app."
---

# formal-verification

## When to use

A promise depends on the order things happen in, or on every input in a class, and the failing case is one nobody thought to write a test for: two writers racing, a retry landing after a newer update, a redelivery overwriting fresher state, a state machine reaching a state its design forbids. This is an optional tier above tests, not a replacement for them — reach for it when the cost of the missed interleaving is real and the surface is small enough to model honestly. Behavior a user can drive belongs to `verify-app`; a single known bug belongs to `tdd`.

## Procedure

### Create the check

1. **Pick the target by harm times reach.** Scan the code for the promise whose break hurts most and whose breaking case tests reach least — ordering, idempotency, and interleaving guarantees are the usual candidates. If the operator named an area, start there; otherwise choose the strongest target, not the easiest one to model. One property per check.
2. **State the property in one sentence**, in the code's own nouns, plus one sentence naming the harm when it breaks. If the property needs a paragraph, the target is too big — cut it down until it fits. A reader who never learns the tool must still be able to judge whether the property is the right one.
3. **Let the question pick the mechanism.** Bad ordering usually wants a small model of the design explored exhaustively (a model checker; TLA+ is the default for that shape). A claim about the code itself for every input wants a verifier that runs on the code, or generated-input testing against the real code when no verifier fits the language — in Python that fallback is Hypothesis, driving the actual functions, never a hand-built copy of them. Prefer what the repo's developers can install and rerun; say why this mechanism and not the next one down.
4. **Keep the model honest to the code.** Every modeled step points at code a reviewer can open, names come from the repo, and what the model treats as one indivisible step is indivisible in the code — splitting or merging steps to make the check pass is falsifying the evidence. State the bounds and assumptions next to the result: a pass covers the model within its bounds, not the whole system.
5. **Prove the check can fail.** Before trusting a pass, break the guarded behavior on purpose — remove the guard, reorder the steps, drop the deduplication — and watch the check catch it. Then restore and confirm it returns to its prior verdict. A check never seen failing is decoration (`falsifiable-tests`).
6. **Findings stay findings.** When current code breaks the property, report the counterexample as a short sequence of steps in the code's words, with the harm sentence. Never weaken the property or shrink the model until it passes, and never fix product code inside this skill — the fix is its own change with its own authorization.
7. **Leave a rerunnable record in the target repo.** One command reruns the check. The record names the property, the harm, the mechanism and why, the bounds and assumptions, the exact files and functions covered, and the sync commit — the commit at which the check was last confirmed to describe the covered code. Ship it where the code lives, never to mstack/.

### Maintain the check

8. **Diff from the sync commit.** When covered code changed since the sync commit — including renames, splits, moves, and new code writing the same guarded state — the old pass proves nothing about the new code. Read every such change and classify it: no effect on what the check describes; the description is now stale (a step split, a branch added, a new path to the guarded state); the promise changed on purpose, with evidence in the change itself; or the promise may be broken, with no such evidence.
9. **Update from the code, not from the result.** Rewrite the model or harness to describe the code as it now is, before rerunning — never shape the update by what makes it pass. Change the property itself only for a promise changed on purpose, recording the old wording, the new wording, and the evidence. If a bound must shrink, say so in the report.
10. **Judge drift versus bug.** Rerun. On a pass, re-prove the check can still fail against the new code (step 5) before trusting it. On a failure, replay the counterexample against the real code step by step: a step that cannot happen means the description drifted — fix the description and say what was wrong; every step possible means the code broke the property — that is a bug finding, named with the commit that introduced it, never absorbed by editing the check. Advance the sync commit only after the check again describes the code at that commit; a blocked check keeps its old sync commit and says why.

## Output

- **Property and harm** — one sentence each.
- **Mechanism** — what runs the check, why it fits the question, and its bounds and assumptions.
- **Verdict** — holds, broken (counterexample as steps in the code's words), drifted-and-updated, or blocked, each with the evidence behind it; the broken-variant run that proved the check can fail is always named.
- **Record** — where the check and its coverage/sync record live in the target repo, and the one command that reruns it.
- **Not covered** — what the check does not reach, including new code that should be covered and is not.
