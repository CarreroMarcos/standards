---
name: interrogate
description: "Use when a change, design, or claim needs adversarial review — 'tear this apart', 'find the blind spots', 'stress-test this before it ships'. Multiple independent reviewers attack the artifact from separate angles; the skill reports, never applies. Not for opencode-session adversarial review (local-adversarial-review)."
---

# interrogate

## When

An artifact about to be trusted — diff, design, runbook, skill, claim — where friendly review would miss what an adversary finds.

## Procedure

1. **State the intent under attack first.** Write one paragraph: what the artifact is supposed to achieve. Attack the premise before the implementation (`attack-the-premise`) — a flawless execution of the wrong intent is still a failure. If the intent is unclear, ask before convening anyone.
2. **Convene ≥ `values.md#interrogate.min-reviewers` independent reviewers** — no shared context beyond artifact + intent, same brief to all, prefer different model families. Spawning is HARNESS.md's; independence is protocol.
3. **Each reviewer attacks separately.** The brief: find real problems — bugs, design flaws, security issues, maintainability concerns. Each finding names a severity (`critical` | `warning` | `nit`), the concrete location, the evidence (why it matters — never an assertion without reasoning), and a suggestion only when one is concrete. Correctness/security findings carry a proof bar (detail: `references/filtering.md`): run it where runnable, else label hypothesis. A reviewer who finds nothing says "no findings" and stops — an empty review is a valid outcome, not a failure.
4. **Synthesize.** Dedupe, note raisers; **consensus = 2+ reviewers across model families** (same-family agreement counts as one); weight lone findings lower; note explicit disagreements.
5. **Lead judgment.** You are the lead: filter, don't just aggregate. Bucket every finding:
   - **Act on.** Real issues against correctness, security, or maintainability given the actual goals. More than 5 Act Ons means the filter is too loose — cut harder.
   - **Consider.** Legitimate, but the cost of addressing it now may outweigh the gain. Worth attention, not a blocker.
   - **Noted.** Technically valid but not actionable — premature, context-dependent, low impact at this stage.
   - **Dismissed.** Wrong, nitpicky, or missing context — with a one-line reason. Dismissals are a trust mechanism: show what was rejected and why, so the reader can override.

   Filtering rules + proof-rerun gate: `references/filtering.md`.
6. **Build the Agreement Map.** Where reviewers agreed, where they diverged, and what the pattern means. Agreement across independent reviewers is the verdict's load-bearing evidence; a lone critical finding with a named evidence chain outranks a consensus of nits.
7. **Report — never auto-apply.** The skill hands over the verdict. The human or the gate decides what changes. Applying findings is a separate act with its own authorization.

## Output

- **Intent** — the stated paragraph from step 1.
- **Reviewers** — one line each: reviewer, model family, finding count.
- **Act on / Consider / Noted / Dismissed** — every finding bucketed, each with which reviewers raised it and the lead's one-line rationale. Correctness and security findings in Act on carry their proof command and the lead's rerun result.
- **Agreement Map** — consensus points, divergences, and what the pattern means for trust in the artifact.
