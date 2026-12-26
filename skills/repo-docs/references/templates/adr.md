## 6. ADR Template (`docs/adr/0000-template.md` — MADR 4.0)

**Include & why:** Machine-parseable YAML `status` (stops agents from enforcing `rejected` or `superseded` ADRs), **Decision Drivers** (tells agents which constraints are non-negotiable), **Considered Options** (stops re-proposing rejected ideas), and **Consequences + Confirmation** (documents accepted trade-offs and verification checks). Never edit accepted ADRs to reverse them — write a new ADR and mark the old one `superseded by [NNNN]`.
**Leave out:** Implementation checklists (`docs/plans/`), full API specs (`docs/design/`), and meeting transcripts.

````markdown
---
status: proposed # proposed | accepted | rejected | deprecated | superseded by [NNNN](NNNN-slug.md)
date: YYYY-MM-DD
decision-makers: [name-or-role]
---

# <Short Title of Solved Problem and Solution>

## Context and Problem Statement
<2–3 sentences or the concrete question being decided.>

## Decision Drivers
- <Hard constraint, e.g., p99 latency < 50ms, compliance, team ownership>

## Considered Options
1. <Chosen option>
2. <Alternative A>
3. <Alternative B>

## Decision Outcome
Chosen option: **<Option 1>**, because <mechanistic tie to decision drivers>.

### Consequences
- **Good:** <benefit>
- **Bad:** <accepted trade-off — not a bug>

### Confirmation
<How compliance is verified: test, lint rule, or review gate.>
````
