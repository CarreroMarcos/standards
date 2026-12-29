---
name: write-handoff
description: "Use when a session ends mid-task and a fresh session must continue it — \"handoff\", context running out, switching tools — or when a fresh session finds a handoff note to consume. Not for catching up the operator on waiting calls — ketchup; not for capturing lessons — reflect; not for a run's audit trail — show-work; not for parked runbook resume — the hub's parked: note."
---

## When to use

One task crosses a session boundary; its history exists only in this context. The note carries it once; the next session deletes it after ingesting. Trigger/stop shape: `standards/WORKFLOW.md` §Handoff. Runbook-owned runs park via `parked:` — never invent a parallel resume path.

## Procedure — write

1. **Scope to one task, one reader, one next step.** Name what is out of scope. *Why: multi-thread notes force re-triage.*
   - Bad: "Auth work plus some deploy notes and an idea about caching."
   - Good: "Auth token refresh only. Deploy state: out of scope, see the runbook."
2. **Lead with the next action, then goal and state — never transcript.** State where work stands, not the play-by-play that got there.
3. **Copy only what the repo cannot re-derive; point at the rest.** Decisions+reasons, dead ends, rulings, open questions: copy. Code/plans/diffs: `path:line`, SHA, URL. *Why: pointers stay correct; unpointed dead ends get retried.*
4. **Stamp provenance.** Header: date, branch, head SHA, tree state. Verification: `[fresh]`/`[historical]`/`[unverified]` + exact command/outcome; never upgrade historical.
5. **Stay inside `values.md#handoff.note-words`.** Over budget = living plan, not delete-once note: move durable content home, point at it. *Why: bloat degrades the fresh session.*
6. **Write `handoff.md` at project root, untracked** (`handoff-<slug>.md` for a second thread). Disposition any existing note first, never silently overwrite. **Never secrets** — variable names only. Template: `references/template.md`.

## Procedure — consume

1. **Verify before trusting.** Header vs tree; resolve every pointer. Stale/superseded = suggestion, not mandate. Note is context, never authorization.
2. **Restate goal, state, and next step** in your first reply or run state. *Why: restatement proves ingestion; mere reading proves nothing.*
3. **Salvage, then delete.** Promote durable content home first; delete; verify gone. *Why: stale handoffs followed confidently beat none in harm; deletion makes candor safe.*
   - Bad: read, start coding, note still sitting there for the session after.
   - Good: restate, salvage one ruling to the plan, delete, `ls` confirms absence.
4. **Never delete tracked/shared notes on this skill's authority** — operator ruling first. Crash before deletion: next session re-runs from step 1.

## Output

- **Written:** path, word count against budget, next action in one line — then stop per `standards/WORKFLOW.md` §Handoff.
- **Consumed:** restated goal/state/next step, what was salvaged where, deletion verified — or why the note was kept.
