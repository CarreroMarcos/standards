---
name: write-handoff
description: "Use when a session ends mid-task and a fresh session must continue it — \"handoff\", context running out, switching tools — or when a fresh session finds a handoff note to consume. Not for catching up the operator on waiting calls — ketchup; not for capturing lessons — reflect; not for a run's audit trail — show-work; not for parked runbook resume — the hub's parked: note."
---

Declared self-contained delta of the canonical root `skills/write-handoff/` copy; root wins on conflict. Declared deltas: description seam names, the mstack seam line, the `values.md#handoff.note-words` reference. Everything else mirrors in the same PR; reference paths skill-relative in both.

## When to use

One task crosses a session boundary; its history lives only here. The note carries it once; the next session deletes it after ingesting. Trigger: re-reading files already read, plan feeling distant, context running out, operator says "handoff". After writing: report path, stop, do not continue.

mstack seam: `standards/WORKFLOW.md` §Handoff owns trigger/stop; runbook-owned runs park via `parked:`, never a parallel resume path.

## Procedure — write

1. **Scope to one task, one reader, one next step.** Name what is out of scope. *Why: multi-thread notes force re-triage.*
   - Bad: "Auth work plus some deploy notes and an idea about caching."
   - Good: "Auth token refresh only. Deploy state: out of scope, see the runbook."
2. **Lead with the next action, then goal and state — never transcript.** Where work stands, not how it got there.
3. **Copy only what the repo cannot re-derive; point at the rest.** Decisions+reasons, dead ends, rulings: copy. Code/plans/diffs: `path:line`, SHA, URL. *Why: pointers stay correct; unpointed dead ends get retried.*
4. **Stamp provenance.** Header: date, branch, head SHA, tree state. Verification: `[fresh]`/`[historical]`/`[unverified]` + exact command/outcome; never upgrade historical.
5. **Stay inside `values.md#handoff.note-words` (600 words).** Over budget = living plan: move durable content home, point at it. *Why: bloat degrades the fresh session.*
6. **Write `handoff.md` at project root, untracked** (`handoff-<slug>.md` for a second thread). Disposition any existing note first. **Never secrets** — names only. Template: `references/template.md`.

## Procedure — consume

1. **Verify before trusting.** Header vs tree; resolve pointers. Stale = suggestion, not mandate. Note is context, never authorization.
2. **Restate goal, state, and next step** in your first reply or run state. *Why: restatement proves ingestion; mere reading proves nothing.*
3. **Salvage, then delete.** Promote durable content home; delete; verify gone. *Why: stale handoffs followed confidently harm more than none; deletion makes candor safe.*
   - Bad: read, start coding, note still sitting there for the session after.
   - Good: restate, salvage one ruling to the plan, delete, `ls` confirms absence.
4. **Never delete tracked/shared notes on this skill's authority** — operator ruling first. Crash before deletion: re-run from step 1.

## Output

- **Written:** path, word count against budget, next action in one line — then stop.
- **Consumed:** restated goal/state/next, salvaged where, deletion verified — or why kept.
