---
name: verification-planning
description: >
  Use before implementing a non-trivial change — a feature, bug fix, refactor, or cross-system edit — to decide how it will be verified: the claims, the evidence path, the budget, and what each piece of evidence must show. Small mechanical changes skip this skill: ordinary project checks are already the evidence path.
---

## When to use

The work hasn't started and the question is "how will we know it
worked" — not "did it work." Use it when the verification itself needs
designing.

**Boundary — this skill plans; the others execute and judge:**
- `measure` runs numbers and vets headline claims; this skill decides
  *which* numbers would count, before anyone runs them.
- `prove-it` owns the verdict on a "done" claim against real state;
  this skill designs the evidence it will demand and hands claims over
  (step 6) — it never judges its own plan.
- `verify-app` builds durable verification machinery; affordances
  outliving the change hand off there deliberately, never by drift.

Detail and examples: load
`skills/verification-planning/references/evidence-path.md` when
designing a path, weighing an affordance, or sharpening a claim.

## Procedure

1. **Frame claim + uncertainty.** The behavior that must become true,
   and separately what could make a confident conclusion wrong
   (`state-assumptions`): what changes, what must remain true, boundary
   crossings, the failure that matters most. No uncertainty = a wish.
2. **Design the evidence path from the system itself** — controllable
   inputs, observable effects, invariants, boundaries, repeatability.
   Generate alternatives before choosing; prefer the path yielding a
   trustworthy conclusion at proportionate cost, recording each
   alternative's limits.
3. **Set the budget.** One owner per claim; minimum non-duplicative
   evidence covering claims and important boundaries. Reuse evidence
   only while code, inputs, environment, and state remain valid — a
   pre-change green run is not evidence for the change. Required repo/
   release checks still apply; broaden only on a stated condition.
4. **Build an affordance only when the path is indirect** — the
   smallest capability making the relevant state controllable,
   observable, and repeatable. **Decide temporary vs durable before
   building:** temporary is removed once served; durable is a product
   or project decision, not a side effect.
5. **Research the unfamiliar before committing.** When the path
   depends on an unfamiliar dependency, framework, or external
   service, research its official facilities, constraints, and
   trade-offs first. A path built on assumption is a plan to be
   surprised.
6. **Hand claims to the verdict owner.** Each claim earns
   **established**, **limited**, or **refuted**, facts separated from
   remaining uncertainty (`prove-completion`) — judged by `prove-it`
   (or `measure` for numeric claims) against real state, not by this
   skill. A check that could not have failed does not count
   (`falsifiable-tests`); the plan states each check's failure mode.

## Output

A verification plan, per claim:

- **Claim** + uncertainty; **evidence path** + limits + rejected
  alternatives; **owner** per claim.
- **Affordances** — temporary/durable lifecycle + owner each.
- **Verdict slot** — established / limited / refuted, filled by the
  verdict owner.
