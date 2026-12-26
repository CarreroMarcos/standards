---
name: "skill-authoring"
description: "Use when creating or editing a workspace skill — or when a skill isn't triggering, SKILL.md is bloated past 500 words, or you're tempted to ship an untested edit. Not for hardening prose in existing docs — followable-docs."
---

# Skill Authoring

**Core principle:** An untested skill is a rumor. Ship smallest core that loads cheaply, passes its evidence bar.

## Workflow

### 1. Scope: one skill, one job

**Assign one job per skill** — split unrelated jobs. Name by capability, not mechanism (`skill-authoring`, not `skill-stuff`). Naming: `references/authoring_guide.md`; discovery: `references/discovery_guide.md`.
*Why: vague or multi-job names dilute triggers.*

### 2. Draft: the smallest core that teaches

**Use your kind's template** (`references/authoring_guide.md`). Budget by load frequency (`wc -w`): always-loaded **<150**, frequent **<200**, other (incl. this SKILL.md) **<500**; overage splits to `references/` first, remainder needs named justification or blocks ship (SkillsBench compact +18.9pp vs comprehensive +5.7pp, arXiv:2602.12670); move detail to `references/`, outputs to `assets/`, protocol/parsing to `bin/`. Link references by name; never force-load.
*Why: extra tokens compete with task.*

**Write trigger descriptions** (symptoms + capability-as-outcome). Never summarize steps.

```yaml
description: "Use when executing plans - dispatches subagents, code review between tasks" # ❌
description: "Use when executing implementation plans with independent tasks" # ✅
```

*Why: agents followed ❌ summary, ran one review where two required.*

**Delete Test:** cut paragraphs obeyed unprompted.

### 3. Verify: tiered evidence bar

**Match evidence to kind** (`references/testing_method.md`): discipline = RED-GREEN pressure scenario, verbatim rationalizations; workflow = dry-run/eval report before or after ship, deviations named; reference = trigger probe only. *Why: SkillsBench — self-generated skills no benefit, curated +16.2pp; a bar every ship violates trains silent non-compliance.*
- **Exempt:** one-word spelling / one-path correction only — exact predicate in `references/testing_method.md`.

**Trigger probe (default):** positive queries (expect this skill first/near-first) + negative neighbor queries (expect neighbor to win); record rankings; collision → fresh-agent probe. *Why: positive-only probes miss interference.*

### 4. Harden the wording

**Apply the wording checklist** (`references/authoring_guide.md`):
- **Calm imperatives, zero hedges.** Ration MUST/NEVER; strip stacked `CRITICAL`/ALL-CAPS (frontier models overtrigger). Zero `should`, `generally`, `consider`, `try to`, `where possible`, `unless` in rules.
- **Bold marks the rule;** plain text explains.
- **Realistic bad/good pair** beside load-bearing rules.
- **One-line mechanistic why** after each rule.
- **Match form to failure:** shape → recipe; discipline → prohibition + rationalization table + red flags; overtriggering → calm imperative + *why*; conditional → own rule on observable predicate.
- **Close with next action,** never a summary.

### 5. Deploy

**Pass the deploy gate** (`references/authoring_guide.md`); behavioral edits without their tier's evidence never go to main.

## Output Contract

- Self-contained directory (`SKILL.md` ≤ 500 words; needed `references/`, `assets/`, `bin/`).
- Verification log: `wc -w`, hedge grep, trigger/test pass-fail, token tally.

## Operating Rules

1. **Preserve runtime mechanics.** Keep commands, paths, auth real; never invent binaries/endpoints.
2. **Scaffold connector auth.** Generate Tooling/Auth from runtime scaffold; never hand-write it. No scaffold available → stop and report; do not hand-write auth.
3. **Compile Python helpers.** Run `python3 -m py_compile` on `bin/*.py` before reporting success.

**Start now:** Name the job, name its kind and evidence tier, then draft.
