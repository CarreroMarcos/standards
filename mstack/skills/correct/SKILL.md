---
name: correct
description: Use when a mistake repeats — the second occurrence of a failure class, a correction you've already given once — and the fix must be structural instead of another paragraph.
---

## When to use

A mistake has repeated, or is about to. Reach for `correct` when the same correction is needed a second time, when a failure class hits its second occurrence, or when a fix is about to ship as prose that agents will skim past. This skill places the fix at the highest pyramid layer that can hold it and mines the lesson into structure instead of text.

## Procedure

1. **State the fix contract first** (`loop-contract-first`). Before touching anything: name the failure class, cite the occurrences (commits, reverts, corrections), name the pyramid layer you are attempting and why the higher layers can't hold it, and name what the proof will look like. A fix with no contract is a guess.
2. **Place the correction at the highest layer that can hold it.** Work down the pyramid and stop at the first layer that actually carries the fix; every layer below it is a weaker promise:
   - **Codebase.** Restructure so the bad state cannot be written: one owner per piece of state, one supported way per task, internals hidden so the wrong import fails. **Structure beats discipline** — a state that cannot be represented needs no one's cooperation. An API whose correct use needs nuance agents keep missing is banned in product code and permitted only inside its named wrapper or framework module, with a lint enforcing the boundary — deleting the review class beats re-reviewing it forever.
   - **Static analysis.** Types, lints, and schema checks that reject the mistake before anything runs. The failure message names the right file, type, or function. A new check ships with an inventory of the old occurrences and a plan to clean them: left in place, they keep teaching the next agent the banned pattern is the house style. Ratchet-only enforcement — failing only on new occurrences — is the exception, and it needs a named reason and expiry, never the default.
   - **Verification.** Tests and executable checks that exercise the behavior. Rewrite or delete any test whose assertions survive every callee returning nothing. This license covers only tests that meet this criterion. Anything else you want gone — product code, config, fixtures this run didn't create — goes through destructive-scope confirmation: state the exact scope and wait for the human.
   - **Prose.** Docs and agent rules, only for judgment no layer above can encode: nothing fails when an agent skips them.
   - **Human review.** The last resort, not a layer to design for: a correction that only a reviewer can catch will eventually meet a tired reviewer.
   **Skip a layer only with a reason** — record why it couldn't hold the fix in the Output.
3. **Delete the prose the fix replaces.** When a correction lands at codebase, static-analysis, or verification layer, search the rules, docs, and comments for the prose that used to carry it and remove that prose in the same change. **Prose left behind after its enforcer ships is a second source that will drift** — and it teaches the next agent that the paragraph, not the check, is the rule. Keep only the why that explains the enforcer itself.
4. **Count the class — never at one.** A failure class counts at `values.md#correct-mining.class-threshold` occurrences. **One occurrence is an anecdote, not a rule** — and not a basis for a new check. Group the evidence before you mine: commits, reverts, review comments, corrections. Periodically sweep the records agents leave behind — review comments, bot ledgers, session transcripts — for the pitfalls agents fall into most, rank them by recurrence, and place each at its pyramid layer; a sweep that only re-reads commits misses the mistakes that never landed.
5. **Prove the check on a real past mistake.** Every new check must fail on a real past mistake before it ships: run it against the old code and watch it fire. **A check that never failed proves nothing.** The check must fire identically locally and in CI.
6. **Pair every rule with its enforcer.** Keep the rule↔enforcer table: each rule names what enforces it — lint, type gate, test, or human. **A rule with no enforcer is a wish.** When a correction arrives for a rule that's already there with no enforcer, that's a repeat — move it to the highest layer that can hold it, in the same change, and delete the prose it replaces. Retire a rule once its mistake is unrepresentable. Park exceptions on the offending line itself — reason, expiry date, and whose approval — never in a side document.

7. **Measure guard yield by action rate; demote on evidence, not vibes.** An "effective false positive" is a finding seen with no positive action taken (Google, CACM 2018) — the quote defines the metric; demotion is the corpus derivation. Sweep dispositions periodically (step 4's records): a guard whose findings are mostly not acted on, over an owner-set minimum sample, is demoted to non-blocking with human sign-off — never auto-deleted, and never demoted on rate alone when severity or deterrence is the point (a guard that stops a rare catastrophic class earns its noise).
8. **Ship a near-miss valid fixture where a guard has a boundary.** Beside the clean case and the planted-fail case, include the valid case nearest the line. **Sensitivity without specificity is a noise generator** — the near-miss proves the guard rejects the defect, not the neighborhood.
9. **Quarantine flaky guards visibly, with an expiry.** Entry requires pass and fail on the same SHA — flake proven, not suspected. The quarantined lane stays counted and named, with an owner and expiry; expiry forces fix-or-delete, never silent renewal. A flaky guard left blocking teaches agents to ignore red; one silently disabled teaches nothing.

## Output

- **The fix** — the class, the pyramid layer taken, why the higher layers couldn't hold it, and the check itself.
- **Deleted prose** — each rule, doc line, or comment the fix replaced, or `none — no prose carried this`.
- **Old occurrences** — cleaned, or each survivor with its named exception and expiry.
- **The mined lesson** (only when the class counted) — class, occurrences with evidence pointers, the proof (the past mistake the check fails on), and the rule↔enforcer row.
- **Skipped layers** — each with its reason.
- **Removed tests** — each with the criterion it met.
