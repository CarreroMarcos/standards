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
