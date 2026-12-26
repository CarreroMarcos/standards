## 7. Design Doc / RFC (`docs/design/YYYY-MM-DD-slug.md`)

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
