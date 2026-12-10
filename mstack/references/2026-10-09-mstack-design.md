# mstack — Design Record

- **Date:** 2026-10-09 (v0.0.1 design; compressed 2026-12-09)
- **Status:** historical design record — superseded where live files differ.
  Live runbooks, skills, `hub.md`, `HARNESS.md`, and `values.md` govern.
- **Reference:** pstack (backnotprop/pstack) — format/architecture only; never cloned.

## Intent

Build the portable **procedures layer** the standards library lacks:
principles say what to do, runbooks say how to run the loop. One hub entry
point takes "goal + done-check" and drives the right runbook, so an agent
owns a whole loop (design, build, verify, report) while human holds stay
encoded as blocking steps. Success: one prompt plus a checkable finish
condition, same artifacts a manual run would produce, at most one intake
round of questions, zero bypassed gates. Three layers: hub (routes, never
works), runbooks (loops), skills (situational tools a runbook step names;
the hub never auto-invokes them).

## Locked decisions (2026-10-09)

| # | Decision | Why |
|---|----------|-----|
| 1 | Build from scratch; pstack is format/architecture reference only | His gates and voice, not a fork's |
| 2 | Home: `mstack/` at standards repo root | Easy push via dated branch + PR |
| 3 | Hub: yes, invoked `/mstack`, routing only | One entry point; routing ≠ doing |
| 4 | Multi-harness: Muse agents, Claude Code, OpenCode, Cursor, Codex | Runbooks stay harness-neutral; `HARNESS.md` translates verbs |
| 5 | Approach A: self-contained `mstack/`; nothing references outside the folder (lint-enforced; `values.md` source pointers are provenance, exempt) | Portable-core bar: cloneable into other repos |
| 6 | Principles enter only via `principles-distilled.md`, stable named vocabulary, re-distilled biweekly | One name = one rule; hub cites names, never paraphrases |
| 7 | `values.md` is SSOT for magic numbers (name, value, unit, why, used-in); runbooks reference by name; `check-values.sh` enforces across hub, runbooks, skills, principles-distilled | Inline numbers go stale silently |
| 8 | `mstack/VERSION` file; patch = wording, minor = new runbook/skill/values entry, major = hub or Reply contract | Version meaning stays legible |
| 9 | HARNESS.md claims grounded in web research (official docs), never memory; includes wake-on-event requirement and per-runbook capability matrix with fallbacks | Unsupported harness = declared, not silently broken |
| 10 | V1 scope grew by sim-mining (4 agents over pstack clone): 7 runbooks (incl. `figure-it-out` fallback, in runbooks/ to keep hub never-names-skills intact), 13 skills; autonomy machinery folds into existing runbooks, not new files | No high-impact piece missed; no file sprawl |
| 11 | Skill selection bar = principle bar (survives any stack; changes behavior under pressure, verified) + no duplication: skills reference standards by pointer, never restate | Standards are rules; skills are tools |
| 12 | Adaptation rule: pstack content rewritten in his voice, harness/model coupling stripped, his gates fitted, measurement clause where relevant. Adapted, never copied | Portable and his |
| 13 | Deliberately not taken: `tdd`, `no-comments` (standards own them), `teach`/`recall`/`bro`, `automate-me`, harness-coupled skills/config, owner-merges-own-PR, never-block-on-the-human looseness | Already owned or conflicts with holds |
| 14 | Holds are numbered blocking steps, never ambient context: human merge gate, dated branch + PR never direct to main, destructive-scope confirmation, freeze rule, unmasked verify, off-thread coordination, bot infra-failure confident-stop | Divergence from pstack looseness is the point |
| 15 | Intake gate: BLOCKING (missing/uncheckable goal or done-check; ambiguous scope + irreversible action) asks once, batched; vague-but-reversible proceeds with logged assumptions; never ask for the how. Holds beat session overrides — park, don't ask into the void | A correction costs one message; a misread costs a run |
| 16 | File format: triggers/symptoms descriptions, exit predicate first, imperative steps, bolded constraints, visible `skip: <reason>`, closing Reply contract; runbooks open with `Requires` + `Inputs` | Followable under pressure; `Requires` is the seam a foreign repo adapts |
| 17 | Validation: two-stage eval (playground + pilot), bar = artifact parity, zero clarifying questions, zero bypassed gates; failure means the runbook is the defect. Pilot before fanout | Prove the procedure, not the agent |
| 18 | Growth governor: new skill only when the same failure shows twice; `reflect` Backlog counts occurrences | Selection bar, not enthusiasm, admits the next skill |
| 19 | Sync vehicle: biweekly standards-research run re-distills principles, re-runs lints, reconciles `values.md`; dated branch + PR, his veto | One cadence, one gate |
| 20 | Taste-mining out of scope (hub routes to external skill); no transcript miner, no model-role config, no drift monitoring beyond biweekly, manual-copy distribution first | v0.0.1 stays the procedures layer |

Layout, runbook/skill inventories, and mechanics live in the live files
(`README.md`, `hub.md`, `runbooks/`, `skills/`) — this record keeps only
the intent and the decisions with their whys.
