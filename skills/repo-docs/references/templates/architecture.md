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
