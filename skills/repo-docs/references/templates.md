# Dual-Audience Document Templates (Engineers + Agents)

Standard, host-agnostic templates for software repository docs, optimized for engineers and Dec 2026 frontier coding agents (Opus 5.5, ChatGPT 6.2 Sol, Gemini 4 Neon). Load on demand when creating or standardizing a specific doc.

---

## 1. `README.md` (Human Front Door + Agent Router)

**Include & why:** 1-sentence value prop at top (satisfies 30-second rule for humans; anchors domain terms for agents), copy-pasteable quickstart with language-tagged fences (deterministic bootstrap), and a documentation map routing agents to `AGENTS.md` and humans to `docs/`.
**Leave out:** Directory trees (rot fast; agents run `ls`), API flag tables (move to `docs/`), coding style rules (belong in `AGENTS.md`/linters), badge walls, and contributor grids.

````markdown
# <Project Name>

<One sentence: what this does and for whom.>

## Quickstart
```bash
<install command>
<run or verify command>
```

## Key Capabilities
- <Capability 1>
- <Capability 2>
- <Capability 3>

## Documentation
- **AI Agents:** Read [AGENTS.md](./AGENTS.md) before editing code.
- **Architecture:** [ARCHITECTURE.md](./ARCHITECTURE.md)
- **Guides, ADRs & Runbooks:** [docs/README.md](./docs/README.md)
- **Contributing & Security:** [CONTRIBUTING.md](./CONTRIBUTING.md) · [SECURITY.md](./SECURITY.md)

## License
<License name> — see [LICENSE](./LICENSE).
````

---

## 2. `AGENTS.md` (Root) & Nested `<pkg>/AGENTS.md` (Delta)

**Include & why:** Exact commands at the top (primacy bias; prevents slow full-suite runs or guessed flags), non-obvious stack traps, conditional pointers (progressive disclosure), and inline 1-line safety guardrails (survives `/compact`, prevents retrieval failure). Nested files carry **deltas only** to avoid duplicating root rules under cumulative byte caps. Length budgets: the `followable-docs` skill's architecture reference.
**Leave out:** Generic platitudes ("write clean code"), file trees, rules enforced by formatters/linters, and pasted code examples.

````markdown
# AGENTS.md

## Commands
- Install: `<cmd>` | Lint/Format: `<cmd>` | Typecheck: `<cmd>`
- Single test: `<cmd path/to/test>` | Full test: `<cmd>`

## Stack & Non-Obvious Constraints
- <Runtime/version + exact package manager, e.g., "pnpm only, never npm">
- <Legacy trap or non-obvious library rule, e.g., "Use Drizzle, not Prisma">

## Safety & Hard Boundaries (Inline — Non-Overridable)
- **Never** commit secrets, edit generated dirs (`<dir>/`), or run destructive commands against production.
- **Precedence:** Hard hooks/CI > Safety invariants > User prompt > Nested `AGENTS.md` > Root defaults.

## Task-Specific Docs (Read Only When Relevant)
- **System boundaries & invariants:** Read `ARCHITECTURE.md` before cross-module changes.
- **<Domain, e.g., DB migrations>:** Read `docs/runbooks/migrations.md` before touching `prisma/schema.prisma`.
- **Full doc index:** `docs/README.md`

## Before Reporting Done
- Run `<lint + test command>` on the final diff and report executed results.
````

**Nested `<pkg>/AGENTS.md` delta header:**
````markdown
# <Package> AGENTS.md
> Scope: `packages/<name>`. Inherits root `/AGENTS.md`; lists local overrides and deltas only.

## Local Commands
- Test: `<scoped test cmd>` | Build: `<scoped build cmd>`

## Local Invariants & Boundaries
- <Package-specific rule or generated path not applicable repo-wide>
````

---

## 3. `ARCHITECTURE.md` (Bird's-Eye Map + Invariants)

**Include & why:** Plain-text Mermaid diagram (diffable in PRs, readable by agents), coarse module map using stable directory/symbol names (matklad anti-rot rule), and **explicit negative invariants** ("X never imports Y" — absences cannot be inferred by grepping code). Update in the same PR that changes a boundary.
**Leave out:** File-by-file inventories, line numbers, external wiki links (Notion/Jira), binary-only diagrams, and endpoint sequence diagrams.

````markdown
# Architecture

<One paragraph: system purpose, runtime shape, primary constraints.>

## System Topology
```mermaid
flowchart LR
  Client --> API --> Domain --> Storage
```

## Module Map
- `src/domain/` — Core business rules and types.
- `src/adapters/` — External I/O (DB, HTTP, queues).

## Architectural Invariants (Never Violate)
- `domain/` never imports from `adapters/` or framework code.
- Only `billing/` writes to ledger tables.

## Core Data Flows
1. **<Critical flow>:** <Entry -> validation -> domain -> persistence>.

## Decided vs. Rejected
- **<Choice>** (see `docs/adr/0001-<slug>.md`) — rejected <alternative> because <constraint>.
````

---

## 4. `CONTRIBUTING.md` & `SECURITY.md`

**Include & why:** `CONTRIBUTING.md` gives one deterministic local preflight command + explicit AI-scope/disclosure expectations (stops drive-by refactors). `SECURITY.md` routes vulnerabilities to a private security channel (security email or your git host's private advisory intake) and sets contributor/agent security guardrails (no mock secrets, sandbox untrusted tools).
**Leave out:** Duplicated setup steps from `README.md`, Git-fork tutorials, full Code of Conduct text (link instead), and inline 50-line PGP ASCII blocks.

````markdown
# Contributing

- **AI-assisted / agent PRs:** Read [AGENTS.md](./AGENTS.md) and [ARCHITECTURE.md](./ARCHITECTURE.md) first. Keep diffs scoped to the request; disclose AI assistance and verification run.
- **Preflight check:** Run `<single CI-equivalent command, e.g., pnpm check>` before opening a PR.
- **PR bar:** Atomic diff, tests for behavioral changes, docs updated in the same PR when commands or boundaries change.
````

````markdown
# Security Policy

## Supported Versions
| Version | Supported |
|---|---|
| `main` / latest minor | Yes |
| Older releases | No |

## Reporting a Vulnerability
**Do not open a public issue or PR/MR.** Report privately via `<security@domain>` (or your git host's private security advisory channel). Include affected version, minimal reproduction, and impact. Target acknowledgement: `<48–72h>`.

## Contributor & Agent Guardrails
- Never commit secrets, tokens, or live credentials (even in tests).
- Run untrusted code, fixtures, or external tools inside a sandbox.
````

---

## 5. `docs/README.md` (Index Map)

**Include & why:** Relative links (CI-verifiable) + a **"When to Read (Trigger)"** column so agents load only task-relevant docs without guessing paths or scanning the whole tree.
**Leave out:** Duplicated rules from `AGENTS.md`, auto-dumped directory trees, and "TBD" placeholders.

````markdown
# Documentation Index

Authoritative map of repo docs. Read matching entries before modifying related code. Root agent rules live in [../AGENTS.md](../AGENTS.md).

| Path | Type | When to Read (Trigger) |
|---|---|---|
| [../ARCHITECTURE.md](../ARCHITECTURE.md) | Architecture | Before cross-module refactors or adding dependencies |
| [./adr/](./adr/) | Decisions | Before reversing a tech choice or data-model constraint |
| [./runbooks/deploy.md](./runbooks/deploy.md) | Runbook | Deploying releases or rolling back a bad deploy |

## Maintenance
- Update this index in the same PR when adding, renaming, or archiving a doc.
- Archive completed plans and superseded RFCs under `archive/`.
````

---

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

---

## 7. Design Doc / RFC (`docs/design/YYYY-MM-topic-slug.md`)

**Include & why:** **Explicit Non-Goals** (highest-leverage scope guardrail for agents), concrete module paths/contracts + text/Mermaid flow, **Alternatives & Trade-offs**, **Security/Failure Modes**, **Rollout/Rollback**, and **Verification Plan**. Resolve all Open Questions before marking `approved`.
**Leave out:** Line-by-line code dumps, daily status logs, vague questions ("Thoughts?"), and binary-only diagrams.

````markdown
---
status: draft # draft | in-review | approved | implemented | abandoned
date: YYYY-MM-DD
author: <name>
related: [<ADR or issue link>]
---

# <RFC Title>

## 1. Problem & Context
<Current state with concrete paths/metrics + 2-sentence proposal.>

## 2. Goals & Non-Goals
- **Goals:** <observable outcomes>
- **Non-Goals:** <explicitly out of scope — do not refactor or expand here>

## 3. Proposed Design
<Affected modules, interface/schema contracts, and Mermaid/ASCII data flow.>

## 4. Alternatives & Trade-offs
- **Do nothing:** <why insufficient>
- **<Alternative>:** <pros, cons, why rejected>

## 5. Security, Privacy & Failure Modes
<Trust boundaries, input validation, data handling, blast radius.>

## 6. Rollout, Migration & Rollback
<Flags, backward-compatible migration steps, exact revert path.>

## 7. Verification Plan
<Tests, exact verification commands, metrics/alerts.>

## 8. Open Questions
- <Concrete choice + trade-offs; clear before `approved`.>
````

---

## 8. Runbook (`docs/runbooks/<symptom-or-service>.md`)

**Include & why:** Exact alert names/error signatures (deterministic triage match), **read-only diagnostics separated from mutating mitigations** (safe for autonomous agent diagnostics while gating destructive ops on human approval), explicit "recent deploy → rollback" branch, and measurable **Recovery Criteria** + `last_verified` date.
**Leave out:** Architecture essays, hardcoded secrets/ephemeral pod IDs, and vague commands ("check logs").

````markdown
---
service: <service-name>
owner: <team-or-channel>
severity: P1 # P1 | P2 | P3
last_verified: YYYY-MM-DD
---

# Runbook: <Symptom or Alert Name>

## 1. Symptoms & Triggers
- **Alert / Error:** `<exact alert name or log signature>`
- **Healthy baseline:** `<metric threshold>`

## 2. Impact
<User-facing effect, affected tenants/regions, data-integrity risk.>

## 3. Diagnostic Commands (Read-Only)
```bash
<copy-pasteable read-only check>
```
- **Recent deploy in last 30m?** Jump directly to Section 5 (Rollback).

## 4. Mitigation (Mutating — Human Approval Gate for Destructive Ops)
1. <Ordered, idempotent containment step + exact command>

## 5. Rollback
```bash
<exact revert command for code/config/migration>
```

## 6. Verification & Escalation
- **Recovered when:** `<metric back to baseline for N min + synthetic check passes>`
- **Escalate after `<N>` min:** `<role/contact>`
````

---

## 9. Plan (`docs/plans/YYYY-MM-topic-slug.md`)

**Include & why:** **Settled Decisions & Scope Boundaries** (prevents re-litigation across compactions/sessions), ordered steps with **per-step verifiable done commands**, a living **Surprises & Decisions** log for clean handoffs, and an explicit **Rollback & Archive Rule** (move to `docs/plans/archive/` on completion so agents never treat finished plans as active work).
**Leave out:** Long architectural essays (ADRs/RFCs), raw terminal transcripts, and unverifiable steps ("clean up code").

````markdown
---
status: active # active | blocked | completed | abandoned
created: YYYY-MM-DD
updated: YYYY-MM-DD
owner: <name>
related: [<RFC/ADR/PR link>]
---

# Plan: <Short Goal>

## Goal & Success Criteria
<1–2 sentences + observable test/behavior definition of done.>

## Settled Decisions & Scope Boundaries
- **Settled (do not re-evaluate):** <locked choices>
- **Out of scope:** <files/areas not to touch>

## Ordered Steps & Verification
- [ ] **Step 1 — <Action>:** Target `<files>`. Verify: `<exact command + expected pass>`.
- [ ] **Step 2 — <Action>:** Target `<files>`. Verify: `<exact command + expected pass>`.

## Progress & Living Log
- **Current state:** <last done, next step, blockers>
- **Surprises & decisions:** <mid-flight discoveries + rationale>

## Rollback & Archive Rule
- **Rollback:** `<how to revert partial work>`
- **On completion:** Record final verification output, move this file to `docs/plans/archive/`, and promote any lasting architectural decision to an ADR.
````

**Next step:** Pick the template matching the doc you are creating or auditing, strip unused optional sections, and verify every linked path exists before merging.
