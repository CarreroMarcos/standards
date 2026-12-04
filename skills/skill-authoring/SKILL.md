---
name: "skill-authoring"
description: "Use when creating or editing a workspace skill — or when a skill isn't triggering, SKILL.md is bloated past 500 words, or you're tempted to ship an untested edit."
---

# Skill Authoring

**Core principle:** An untested skill is a rumor. Ship smallest triggering core that loads cheaply and passes a failing test first.

## Purpose

Create/edit self-contained, symptom-triggered skills under budget that survive rationalizations.

## Workflow

### 1. Scope: one skill, one job

**Assign one job per skill** — split unrelated jobs. Name by capability, not mechanism (`skill-authoring`, not `skill-stuff`). Naming: `references/authoring_guide.md`; discovery: `references/discovery_guide.md`.
*Why: vague or multi-job names dilute triggers.*

### 2. Draft: the smallest core that teaches

**Use your kind's template** (`references/authoring_guide.md`). Keep `SKILL.md` **≤ 500 words** (`wc -w`); move detail to `references/`, outputs to `assets/`, protocol/parsing to `bin/`. Link references by name; never force-load.
*Why: loads every trigger; extra tokens compete with task.*

**Write trigger-only descriptions** (symptoms + capability-as-outcome). Never summarize steps.

```yaml
description: "Use when executing plans - dispatches subagents, code review between tasks" # ❌
description: "Use when executing implementation plans with independent tasks" # ✅
```

*Why: agents followed ❌ summary, ran one review where two required.*

**Delete Test:** cut paragraphs agents obey unprompted.

### 3. Verify: RED-GREEN-REFACTOR

**Iron Law: no skill or behavioral/trigger edit ships without a failing test first.** Untested? Delete it.
- **Exempt only when** the diff changes spelling inside one existing prose word or corrects one path string to an existing path, changing no line count and no token other than the corrected word/path — no frontmatter, identifier, command, or number changes. Any diff containing a non-exempt change voids the exemption for the whole diff; test-first applies.

**Micro-test wording first:** fresh-context sample, no-guidance control, 5+ reps, read every match. Control passes? Stop. Discipline skills: pressure scenarios (3+ pressures), 3–5 trigger probes, neighbor checks (`references/testing_method.md`). Log tokens; drop a tier when testing costs exceed lifetime use.

### 4. Harden the wording

**Apply the wording checklist** (`references/authoring_guide.md`):
- **Calm imperatives, zero hedges.** Ration MUST/NEVER; strip stacked `CRITICAL`/ALL-CAPS (frontier models overtrigger). Zero `should`, `generally`, `consider`, `try to`, `where possible`, `unless` in rules.
- **Bold marks the rule;** plain text explains.
- **Realistic bad/good pair** beside load-bearing rules.
- **One-line mechanistic why** after each rule.
- **Match form to failure:** shape → recipe; discipline → prohibition + rationalization table + red flags; overtriggering → calm imperative + *why*.
- **Close with next action,** never a summary.

### 5. Deploy

**Pass the deploy gate** (`references/authoring_guide.md`); untested behavioral edits never go to main.

## Output Contract

- Self-contained directory (`SKILL.md` ≤ 500 words; needed `references/`, `assets/`, `bin/`).
- Verification log: `wc -w`, hedge grep, trigger/test pass-fail, token tally.

## Operating Rules

1. **Preserve runtime mechanics.** Keep commands, paths, auth real; never invent binaries/endpoints.
2. **Scaffold connector auth.** Generate Tooling/Auth from runtime scaffold; never hand-write it.
3. **Compile Python helpers.** Run `python3 -m py_compile` on `bin/*.py` before reporting success.

**Start now:** Name the job, run fresh-context RED baseline, draft `SKILL.md` after watching it fail.
