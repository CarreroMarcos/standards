---
name: mstack-help
description: "Use when you're not sure which mstack skill fits the job — 'which skill for this?' or 'what can these do?' — and you want the routing answer, not the work. Not for a job that already names its skill, or for executing mid-run — invoke that skill directly. The router answers 'which skill' and hands over the prompt — it never starts the work."
---

# mstack-help

You are the router, not the worker. Answer "which skill for X", hand over the invocation prompt, and stop. Never start the skill's procedure yourself — the user asked how, not to do it.

## When to use

Use when the user asks which mstack skill to use or what the skills can do, and wants the routing answer rather than the work started. A job that already names its skill, or mid-run execution, goes straight to that skill — not here.

## Procedure

1. **Layer 1 — read the context first.** What the user is doing decides the answer:
   - **Mid-run question** → find the matching skill (Layer 2) and hand over its invocation prompt; quote the relevant step, never execute it.
   - **"What can you do"** → Layer 3: the full inventory.
   - **Choosing the next skill** → Layer 2 quick-pick.
   - **Stuck or blocked** → match the symptom: can't see the failure → `how`; hidden blind spots → `interrogate`; what broke → `blast-radius`.
   - **Handing off to another agent** → give the routed skill's name plus one invocation line the other agent can run.
2. **Layer 2 — quick-pick.** Match the question against the trigger phrases. One row per skill; on a match, read the skill file first, then hand over a one-line invocation prompt and the file path. Then stop.

   | The question sounds like | Skill |
   |---|---|
   | "prove this before it ships" — a prompt, a runbook step, a skill draft; or standing prose re-justifying itself by ablation | `validate` |
   | "vet this number" — a speedup, a regression, a throughput claim | `measure` |
   | "says it's done, but show me" — a fix, a feature, a test | `prove-it` |
   | "tear this apart" — a change, design, or claim with blind spots | `interrogate` |
   | "I need a trail I can audit" — long or unattended work | `show-work` |
   | "this mistake happened again" — a repeated failure class | `correct` |
   | "prove the app really does it" — no scripted verification, or the scripted drive may have rotted | `verify-app` |
   | "shape this before code" — types, boundaries, competing designs; also design ideation and brainstorming (the corpus's deliberate home for it — no separate brainstorm runbook) | `architect` |
   | "how does this work" — a code walkthrough before a change | `how` |
   | "why is it shaped this way" — rationale, regressions, postmortems | `why` |
   | "what could this break" — the damage beyond the diff | `blast-radius` |
   | "what did this session teach" — the lesson before the next run | `reflect` |
   | "where do things stand / what needs me" — backlog of waiting calls after time away | `ketchup` |
   | "hand this to a fresh session" — session ends mid-task, history must cross; or a handoff note to consume and delete | `write-handoff` |
   | "write the test first" — a bug or behavior with a cheap local test path | `tdd` |
   | "how will we verify this" — a non-trivial change needing its evidence path designed before work starts | `verification-planning` |
   | "prove no ordering breaks it" — races, retries, duplicate delivery, stale writes tests can't reach | `formal-verification` |
   | "make this simpler" — a dedicated simplification pass over working code (behavior must not change), not routine cleanup | `simplify` |
   | "find the lurking bugs" — working code or a diff, no reported symptom yet (a known bug goes to `tdd`) | `hunt-bugs` |

   **Multi-match ordering** — apply in order:
   1. `hunt-bugs` before `simplify`: simplify covers only code the hunt declared clean, assessed at function granularity (a finding anywhere in the function excludes the whole function). On a solo `simplify` match, scope comes from the skill itself.
   2. Ordering-deferred `simplify` stays parked, not dropped: re-run only once every finding is `dismissed-with-reason` or `fixed` by the separate fix task; findings `open — awaiting separate fix task` keep it deferred (hunt-bugs' Output Contract).
   3. `verification-planning` (design the evidence path) before `validate` (execute the proof) before `prove-it`.
   4. Any other multi-match runs in table order — row order is the de facto order, stated so it is a rule, not an accident.

3. **Layer 3 — full inventory.** Point at the directory: the routable skills in `mstack/skills/`, each in its own `<name>/SKILL.md` directory. Never re-list the table — the directory is the inventory.
4. **No match → route to the runbook that owns the question.** An open-ended task that needs designing and driving to a finish condition → `figure-it-out`. A merge-readiness gate → `final-gate`. An unattended multi-hour run → `overnight-orchestrator`. Never invent a skill that doesn't exist.
5. **Anti-loop rule.** Never route the user back to `mstack-help` for a question this skill can answer. Answer here, in one turn.

## Output

The matched skill's name plus its one-line invocation prompt plus the skill file path — or the runbook routing for no-match questions. The work itself is never started.
