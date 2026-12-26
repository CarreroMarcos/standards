---
name: hunt-bugs
description: Use when you want latent bugs found in working code or a diff under review — no reported symptom yet (a known bug goes to tdd) — a systematic hunt that reports only bugs it can prove with a concrete trigger. Not for a known bug — that goes to tdd.
---

# Hunt Bugs

Declared self-contained delta of the canonical root `skills/hunt-bugs/` copy — mstack carries its own so it makes no functional references outside itself; root wins on conflict. Declared deltas: the Output Contract disposition lines (`open — awaiting separate fix task` / `dismissed-with-reason`, regression-test handoff) — mstack routing depends on that vocabulary. Everything else mirrors from the canonical copy in the same PR; reference paths are skill-relative in both copies.

## Purpose
Find real bugs hiding in working code — every finding proven, none speculative.

## Workflow
1. **Charter.** State the scope (files or diff) and the bug classes under hunt. Time-box the hunt — default 10 minutes per class in scope unless the charter states otherwise. If the box expires mid-lens, report the remaining classes as "not examined", never as clean.
2. **Hunt with lenses.** Read the code once per bug class in `references/bug-classes.md` — one lens per class. A lens you skip is reported as "not examined", never as clean.
3. **Prove each candidate.** A finding needs a concrete trigger: an input, a trace, or a failing test that demonstrates the bug. "Might fail if…" without the trigger is not a finding — file it as a hypothesis or drop it.
4. **Report.** File:line, bug class, the trigger that proves it, severity. Order findings by proof strength (rule 3); severity — data loss > security > crash > wrong behavior — breaks ties.

## Output Contract
- Findings: file:line + bug class + concrete trigger + severity.
- Non-findings: bug classes examined and declared clean, one line each.
- No fix code unless asked — findings first; fixes are a separate task.
- Disposition: every finding ends `open — awaiting separate fix task` / `dismissed-with-reason`, with the reason recorded. `fixed` is recorded only by the separate fix task that closes it, as a post-hunt handoff — the hunt itself never fixes.
- Keep a trigger that takes the form of a failing test as a regression test (via `tdd`), routed through that separate fix task — proof that evaporates with the session is not proof.

## Operating Rules
1. No speculative findings. If you cannot name the input or trace that triggers it, it is not a bug report.
2. Do not fix while hunting — a hunt that edits code is a refactor wearing a hunt's clothes.
3. Rank by proof strength, not scariness. A proven crash beats a hypothetical exploit.
4. If the code is clean, say so — an empty findings list is a valid result.

Bug-class catalog → `references/bug-classes.md`.
