---
name: architect
description: Use when non-trivial work needs a shape before code — sketching types, signatures, and module boundaries, comparing structurally distinct candidates, design ideation and brainstorming — and recording why one won. Not for stress-testing a settled design (interrogate), explaining existing code (how), or digging up why existing code is shaped as it is (why).
---

## When to use

When the design itself is the risky part — new modules, changed
boundaries, a wrong structure costing more than a wrong line.

## Procedure

1. **Ground before sketching.** Map every touched system by reading its
   code — a filename list is not a map. Unfamiliar territory: run `how`;
   ownership/layering moves: run `why`. Brief names the exact surfaces:
   reading them satisfies this. Only genuinely greenfield work skips.
2. **Sketch competing shapes.** Produce at least two candidates with
   genuinely different structures — different boundaries, different
   ownership. Start each from the caller's usage; derive types,
   signatures, boundaries, `not implemented` bodies. Who produces them
   is HARNESS.md's business; two-and-structurally-different is protocol. Screen each candidate against the eight tripwires in
   `references/tripwires.md` (shallow module, information leakage,
   temporal decomposition, pass-through method, split ownership, two
   ways to do one task, importable internals, hand-synced list).
   Judge from the next contributor's chair (detail: references).
3. **Lock the synthesis.** Pick the candidate that buries the most
   complexity behind the narrowest public surface. Write the synthesis
   decision down — chosen, rejected, why — and say every assumption out
   loud (`state-assumptions`); nothing builds until the decision is on
   record (`recorded-decisions`). To stress-test the sketch before
   building, run the `interrogate` skill on it. Pushback after the fact
   is new evidence: return to step 1, then step 2, before writing more
   code.
4. **Build to the sketch.** Fill `not implemented` bodies with code and
   pseudocode with logic. The sketch binds both sides. When reality
   diverges — a function needs something the sketch never drew — stop and
   name it: wrong sketch, missed requirement, or overreaching
   implementation. Absorbing it quietly is not an option.
5. **Kill a bad sketch.** Repeating friction the sketch cannot absorb
   means the design is wrong, not the code (signals + restart protocol:
   references). Restart smaller than what it replaces; wider scope gets
   destructive-scope confirmation.

## Output

The design package:

- The caller's usage sketch first, types derived from it
- The candidates with each one's tripwire screening
- The rationale — chosen, rejected, why — with the synthesis decision
- Assumptions stated out loud, decision on record before building
- Deleted paths named — the duplicate paths migrated and deleted together, and the implementation the restart replaced
- The package lives in a named report file (the run's report, or the brief's named artifact) — it outlives the session

For analysis-only runs (brainstorm, no implementation follows): end at step 3's locked synthesis; steps 4–5 and the implementation-bound Output lines are N/A by license, not by judgment. The `interrogate` stress-test is optional — skip it on bounded deliverables.
