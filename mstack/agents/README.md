---
last_reviewed: 2026-12-09
---

# Agents

A persistent chief-of-staff orchestrator that does not code. It directs subagents and is the only agent the user talks to. Builder, architect, debugger, and auditor are distilled role slices under it, reusing mstack instead of duplicating it.

## Why this lives in `mstack/`

Chief and roles are mstack machinery, not a second system beside it. The chief evolves the hub router and the deep-work orchestrator; the roles formalize fixer, verifier, and adversary. Putting them here keeps one portable, self-contained folder: copy `mstack/` and the agents travel with the runbooks and skills they reuse.

**Standards slices stay distilled, with `source:` anchors as provenance, following `principles-distilled.md`.** That preserves self-containment — no runtime dependency on paths outside `mstack/` — while the standards library remains the single source of truth for the full treatment. A copied rule is a second source, and it will drift.

## Status

Design in progress (see `last_reviewed` frontmatter): chief plus distilled roles, reuse mstack. Role files drafted and followable-docs audit fixes applied; draft, not harness-enforced. **Until harness enforcement exists, compliance is observed, not enforced:** the chief verifies lane file lists post-hoc, and an auditor approve carries that evidence caveat. Manifest, sync generator, and eval not yet built.

## Files

- [chief-of-staff.md](chief-of-staff.md) — chief contract: intake, routing, briefs, verification, reporting.
- [decision-rights.md](decision-rights.md) — what the chief may decide alone, what it brings back, what it never does.
- [builder.md](builder.md) — bounded implementation against a settled spec; lane files only.
- [architect.md](architect.md) — shape-before-code decisions; read-only, returns a decision package.
- [debugger.md](debugger.md) — unknown-cause diagnosis; repro and evidence before theory, fix spec out.
- [auditor.md](auditor.md) — independent check in fresh context; evidence-cited verdict, fixes nothing.

## Reuse map

- Chief reuses the mstack hub (`hub.md`) and the deep-work orchestrator (`runbooks/deep-work.md`).
- Builder reuses the deep-work fixer.
- Architect reuses the architect skill (`skills/architect/SKILL.md`).
- Debugger reuses the debugging runbook (`runbooks/debugging.md`).
- Auditor reuses verifier, adversary, and final-gate (`runbooks/final-gate.md`).

## Source of truth

The standards library remains the single source of truth. Role files carry distilled rules plus `source:` anchors into it. **No hand-copied anthologies.**
