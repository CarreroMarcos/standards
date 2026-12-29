# mstack

A portable runbook system — the **procedures layer** a standards library doesn't have. Principles say what to do; runbooks say how to run the loop. One hub entry point takes "goal + done-check" and drives the right runbook, so an agent owns the whole loop (design, build, verify, report) while the human's holds stay encoded as blocking steps.

## Usage

```
/mstack <goal>. done means <checkable conditions>.
```

Give the goal and a checkable finish condition. Leave out the how and your theory of the cause. If the prompt can't form a checkable exit predicate, the hub asks — once, for exactly what's missing.

## Layout

| Path | What |
|---|---|
| `README.md` | This file — what mstack is, usage, install |
| `VERSION` | Current version (`0.14.0`) |
| `hub.md` | The router: matches your prompt to a runbook, copies its steps (or phase checklist) into the todo list. Thin — it never does the work itself |
| `values.md` | SSOT for magic numbers. Every number lives here as a named entry; runbooks reference it by name, never inline literals |
| `principles-distilled.md` | Distilled principle pointers — the named vocabulary the hub cites. Re-distilled on the biweekly sync; no-change is valid |
| `HARNESS.md` | Per-harness translation notes (Muse agents, Claude Code, OpenCode, Cursor, Codex, Antigravity). Runbooks stay harness-neutral |
| `runbooks/` | Loop procedures: bot-review-loop, overnight-orchestrator, skill-authoring-run, biweekly-standards-research, measurement-eval, final-gate, figure-it-out (fallback), deep-work, debugging, rebuild-from-contract |
| `runbooks/examples/` | Worked examples — concrete instantiations of a portable runbook, labeled non-portable |
| `skills/` | Situational tools invoked by runbook steps, one directory per skill (`skills/<name>/SKILL.md`, the standard Agent Skills layout): validate, measure, prove-it, interrogate, show-work, correct, verify-app, architect, how, why, blast-radius, reflect, mstack-help, tdd, verification-planning, simplify, hunt-bugs, formal-verification, ketchup, write-handoff |
| `scripts/` | `check-values.sh` (magic-number lint), `check-refs.sh` (self-containment lint), `check-frontmatter.sh` (YAML frontmatter lint), `check-fixtures.sh` (routing-fixtures structural lint), `check-matrix.sh` (HARNESS capability-matrix totals), `check-wiring.sh` (routing/wiring consistency, derived from the tree), `check-agents-parity.sh` (AGENTS twin parity — guards repo-root files, inert in a standalone copy), `check-apology-comments.sh` (apology-comment lint), `check-help-parity.sh` (mstack-help routing-table parity), `check-declared-delta-parity.sh` (declared-delta mirror parity), `check-skill-budget.sh` (SKILL.md word budget), `check-reference-pointers.sh` (skill-relative reference resolution), `check-description-shape.sh` (trigger description shape), `check-superseded-patterns.sh` (superseded-pattern denylist), `test-lints.sh` (asserts the lints behave) |
| `references/` | `eval-protocol.md` — how a runbook or skill earns its place; `routing-fixtures.md` — the router's expected-route fixtures; `2026-10-09-mstack-design.md` — the design record |

## Dependencies

Runbooks and skills are standalone unless noted. Two real dependencies: `overnight-orchestrator.md` delegates its delegation machinery to `deep-work.md` — read deep-work first when running or editing the orchestrator; and `deep-work.md` test-writing lanes load the external `standards/TESTING.md` (§4, §9, §12), declared in its Requires. The hub routes to runbooks; it doesn't execute them.

## Install

Copy the `mstack/` folder into the target repo. Nothing references outside the folder except deep-work's declared `standards/TESTING.md` dependency for test-writing lanes — a copied folder works standalone apart from that lane type. Automating distribution comes later.

## Versioning

`mstack/VERSION` holds the version. Patch = wording/fix-level changes. Minor = new runbook, new skill, or new `values.md` entry. Major = hub contract or Reply-contract change; pre-1.0, contract changes bump minor. A principles re-distillation alone does not bump.

## Enforcement

`scripts/test-lints.sh` is the gate (full check list in the table above). In this repo CI runs it on every push and PR (`.github/workflows/mstack-lints.yml` at the repo root). Locally it also works as a pre-commit hook where commits are made locally — API-committed repos never fire hooks, so CI is the enforcement there:

```
# .git/hooks/pre-commit
#!/bin/sh
exec bash mstack/scripts/test-lints.sh
```

## Design rationale

See the mstack design spec (`references/2026-10-09-mstack-design.md`) — decisions, the three-layer architecture, holds-as-blocking-steps, and the audit trail that shaped v0.0.1.
