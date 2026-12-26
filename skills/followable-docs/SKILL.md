---
name: followable-docs
description: "Use when writing, auditing, or optimizing agent-facing docs (AGENTS.md, CLAUDE.md, skills, standards) when agents ignore rules, overtrigger on shouting, or drown in bloat, or when sizing, splitting, or choosing SSoT vs. hybrid. Not for repo doc layout/naming — that is repo-docs."
---

# Followable Docs

**Core principle:** Frontier agents obey lean contracts — not bloated manuals or shouting. Every line earns tokens by changing behavior.

## Workflow

### 1. Audit length and architecture

**Enforce budgets** (`wc -l`/`wc -w`): root **≤ 150 lines**, nested **≤ 100**, `SKILL.md` **≤ 500 words**, references **≤ 800 lines** (`references/architecture.md`).
*Why: adherence drops past ~150 rules (IFScale); bloat cuts success and raises cost (ETH Zurich 2026).*

**Run the Delete Test.** Cut lines with control-run/correction-history evidence agents obey unaided, or inferable from code; no evidence → candidate, not cut. Move lint, format, secret checks to CI/tools.
*Why: tools enforce mechanics without attention tax.*

**Use Hybrid SSoT & scoping.** One canonical file per topic; thin-pointer `CLAUDE.md` (`@AGENTS.md`). Inline 1-line safety guardrails (survive `/compact`); move domain rules to `.claude/rules/` or conditional pointers; nested `AGENTS.md` = deltas only (`references/architecture.md`).

### 2. Diagnose failure modes

Classify each broken rule before editing:
- **Discipline** (skips under pressure) → prohibition + rationalization table + red flags.
- **Shape** (wrong form) → positive recipe (ordered).
- **Omission** (drops part) → template slot.
- **Overtriggering** (loops) → strip `CRITICAL`/ALL-CAPS; calm imperatives + *why*.
- **Conditional** → own rule on observable predicate.
- **Should not exist** (inferable/lint-enforced) → delete (T19). Discipline bans don't backfire (0/2,100, Nov 2026); shaping prohibitions do — scope in T1.

```markdown
# ❌ Shouting / negative shaping
CRITICAL: You MUST NOT write rambling summaries!
# ✅ Calm recipe + why
**Write a 3-sentence summary: verdict, cause, next step.**
*Why: long summaries bury verdicts across compacted sessions.*
```

### 3. Fix triggers and structure

**Write trigger descriptions** (symptoms + capability-as-outcome). Never summarize steps (`references/techniques.md` T4).
*Why: agents follow summaries instead of reading.*

**Sandwich long docs and isolate data.** Static rules/thesis top, verifiable stop condition bottom, untrusted data in XML tags, explicit precedence (`references/architecture.md`).

### 4. Harden rule by rule

Apply `references/techniques.md` harden checklist; order: T5 → T9 → T6 → T2 → T7 → T8 → T3 → T12 → T13 → T10. Worked pairs: `references/appendix.md`.

### 5. Verify

- **Density (T19):** every rule non-inferable; lint-restating deleted.
- **Budget & freshness:** `wc -l`/`wc -w` in limit; linked paths/scripts exist.
- **Bold skeleton:** Bold text alone carries the argument.
- **Hedge grep:** Zero hits for `rg -i '\b(should|generally|consider|try to|where possible|unless)\b'` on rules (outside code/quotes).
- **Trigger & close:** Symptoms + capability-as-outcome; last line directs action.
- **Cross-refs:** `§N` intact.

## Output Contract

- Docs edited in place.
- Audit report: counts, cuts/splits, SSoT moves, technique IDs.

## Operating Rules

1. **Preserve voice.** Change form, not voice.
2. **Never invent evidence.** Keep Tier notes (`references/techniques.md`).
3. **Keep safety caution.** Preserve caution on security, data-loss, irreversible ops.
4. **No workflow machinery in rule docs.** Omit announce lines, phase gates, transcripts (`references/techniques.md`). For repo layout/naming, use `repo-docs`.

**Start now:** Run `wc -l`/`wc -w`, Delete Test, and list cuts/splits first.
