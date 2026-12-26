## 9. Plan (`docs/plans/YYYY-MM-DD-slug.md`)

**Include & why:** **Settled Decisions & Scope Boundaries** (prevents re-litigation across compactions/sessions), ordered steps with **per-step verifiable done commands**, a living **Surprises & Decisions** log for clean handoffs, and an explicit **Rollback & Archive Rule** (move to `docs/plans/archive/` on completion so agents never treat finished plans as active work).
**Leave out:** Long architectural essays (ADRs/RFCs), raw terminal transcripts, and unverifiable steps ("clean up code").

````markdown
---
status: active # active | blocked | completed | abandoned
created: YYYY-MM-DD
updated: YYYY-MM-DD
owner: <name>
related: [<RFC/ADR/PR link>]
---

# Plan: <Short Goal>

## Goal & Success Criteria
<1–2 sentences + observable test/behavior definition of done.>

## Settled Decisions & Scope Boundaries
- **Settled (do not re-evaluate):** <locked choices>
- **Out of scope:** <files/areas not to touch>

## Ordered Steps & Verification
- [ ] **Step 1 — <Action>:** Target `<files>`. Verify: `<exact command + expected pass>`.
- [ ] **Step 2 — <Action>:** Target `<files>`. Verify: `<exact command + expected pass>`.

## Progress & Living Log
- **Current state:** <last done, next step, blockers>
- **Surprises & decisions:** <mid-flight discoveries + rationale>

## Rollback & Archive Rule
- **Rollback:** `<how to revert partial work>`
- **On completion:** Record final verification output, move this file to `docs/plans/archive/`, and promote any lasting architectural decision to an ADR.
````
