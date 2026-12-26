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
