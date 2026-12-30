---
name: "mstack-router"
description: "Use when a goal needs a full loop run with a checkable finish condition, a task must be matched to a runbook, or substantial multi-step work needs rigor end to end — routes to the mstack hub and does no work itself. Not for single-step tasks, or for doing the routed work."
---

# Mstack Router

**Route, never work.** The hub owns intake, matching, and the Reply shape. This skill only loads it.

## Workflow

1. **Check the inputs.** The hub needs a goal plus a checkable done-check. A duration is not a done-check. Missing pieces go to the hub's intake gate — never invent them here.
2. **Read the hub.** Open `references/mstack/hub.md` (`references/mstack` is a symlink to this repo's `mstack/` folder). Run its intake gate first, then its trigger table, top to bottom. First match wins.
3. **Hand off verbatim.** Stay in the hub's voice: copy the matched runbook's steps (or phase checklist, tier named) into the todo list, emit the steering block at the hub's scale, and end the hub turn with its Reply shape — Route, Intake verdict, Assumptions, Next, Steering. From there the runbook owns the work, not this skill.
4. **Park, don't improvise.** Goal or done-check missing, a matched target file absent, or an irreversible action awaiting confirmation: the hub's park / clarification / confirmation path applies. Name the missing piece and stop.

## Operating Rules

- **Never restate hub content here.** Intake arms, trigger rows, and steering principles live in `hub.md` alone — a copy edited in one place rots in the other.
- **Never do task work under this skill.** Routing done, the matched runbook or skill runs. One extra step here is the hub's exit predicate breaking.
- **Path convention:** paths inside `references/mstack/` are mstack-root-relative (per `hub.md` § State), not relative to this skill.

**Start now:** state the goal and done-check in one line each, then read `references/mstack/hub.md`.
