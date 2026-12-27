---
name: why
description: Use when "why does X work this way" needs evidence, not a guess — design rationale, regressions, postmortems, data-backed thresholds. Investigates the forces behind a shape and converts them into constraints before anyone changes it. Not for how it works (how), adversarial review (interrogate), or shaping new work before code (architect).
---

## When to use

Reach for `why` when design rationale stands between you and a safe
change — a regression smelling like a violated tradeoff, a magic
number needing its origin, a postmortem needing the real forcing
function. Sourced evidence answers; guesses about intent do not.

**Boundary:** `how` explains what the code does and how it flows — a
read, no rationale hunt. `interrogate` attacks a change, design, or
claim adversarially before it ships. `why` reconstructs the forces
that produced the current shape, from evidence, so a change can
respect or deliberately break them.

## Procedure

1. **Pin target + question.** The exact behavior, design choice,
   threshold, or regression, and the precise question. Vague target:
   state your reading so the caller can redirect. No gathering before
   the question is sharp.
2. **Build the coverage map.** List every evidence factor the question
   could touch — change history, review discussion, design docs,
   incident record, runtime signals, product/data reality — search
   each, and record the result. **A searched-and-absent factor is a
   finding, not a gap:** an unchecked row is a hole; a checked-empty
   row is a result. Load `references/coverage-map.md` when
   building the map or grading tiers.
3. **Grade every factor into a confidence tier:** **Found** (direct
   evidence; quote the source), **Infer** (shape suggests a cause, no
   source states it; reasoning stays visible), **Competing** (sources
   point different ways; hold both), **Unknown** (no evidence, no
   responsible inference; say so). **Never present an Infer as a
   Found** — promoting one needs new evidence, not stronger wording.
   An honest Unknown outranks a confident guess every time.
4. **Say assumptions out loud** (`state-assumptions`) before
   concluding: sources treated as complete, silent by design, where
   the record ends. Unstated assumptions rot into facts.
5. **Convert the map into constraints.** When the why-question
   precedes a change, translate the graded map into the four kinds:
   **Preserve** — what the rationale requires the change to keep;
   **Change** — what it licenses or demands to move; **Avoid** —
   approaches the record shows already failed or were ruled out;
   **Risk** — where the record is silent or competing, so the change
   carries unpriced exposure. **Every constraint traces to its map
   entries** — a constraint without a trace is opinion. Map and
   constraints go on the record together (`recorded-decisions`): they
   are the decision the change will be judged against.

## Output

The investigation's hand-back:

- **Coverage map** — every factor, each with its tier (Found / Infer /
  Competing / Unknown) and its evidence pointer, or its
  searched-and-absent mark
- **Constraints** — the Preserve / Change / Avoid / Risk list, each
  traceable to its map entries
- **Assumptions** — stated out loud, with where the record ends
