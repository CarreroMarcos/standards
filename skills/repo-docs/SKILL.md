---
name: repo-docs
description: "Use when setting up, auditing, splitting, or naming repository docs (README, ARCHITECTURE, CONTRIBUTING, ADRs, RFCs, runbooks, AGENTS.md) — which files exist, who owns each fact, how they're named and linked. Not for hardening wording of existing agent rules; use followable-docs for prose, hedges, and rationalizations."
---

# Repo Docs

**Core principle:** Humans need narrative/intent; agents need exact commands/boundaries. Separate entrypoints, name files predictably, link instead of copying.

## Purpose

Design, organize, name, and audit host-agnostic repo docs for engineers and coding agents using Hybrid SSoT and progressive disclosure.

## Workflow

### 1. Map audiences and ownership (Hybrid SSoT)

**Assign one owner per fact** (`references/repo_layout.md`; templates: load `references/templates.md` index, then only the one `references/templates/<doc>.md` you need):
- **Human docs (`README.md`, `ARCHITECTURE.md`, `CONTRIBUTING.md`, `SECURITY.md`, `CHANGELOG.md`):** Product overview, quickstart, topology, governance, release history.
- **Agent entrypoints (`AGENTS.md`, `<pkg>/AGENTS.md`):** Exact build/test/lint commands, quirks, inline 1-line safety guardrails, human-doc pointers. Omit `CLAUDE.md` or keep `@AGENTS.md` import (fallback behavior is a dated claim — see `references/repo_layout.md`).
- **Institutional memory (`docs/adr/` or `docs/decisions/`, `docs/design/` or `docs/rfcs/`, `docs/runbooks/`, `docs/plans/`):** Durable *why*, proposals, and operational checklists for both audiences.
- **Public web docs (`llms.txt`):** Site-root index only, never a repo-root `AGENTS.md` substitute (proposal, not a standard — dated claim in `references/repo_layout.md`).

*Why: copied prose drifts; linking keeps one owner; inline guardrails prevent retrieval failure.*

### 2. Enforce naming and shallow layout

**Use predictable filenames** (`references/repo_layout.md`):
- **Root control files:** `UPPERCASE.md` (`README.md`, `AGENTS.md`, `ARCHITECTURE.md`, `CONTRIBUTING.md`, `SECURITY.md`).
- **Topic & runbook docs:** lowercase `kebab-case.md` (`docs/auth-flow.md`, `docs/runbooks/database-failover.md`).
- **ADRs:** `0NNN-kebab-slug.md` (`docs/adr/0001-use-postgres.md`).
- **Designs / plans:** `YYYY-MM-DD-slug.md` or `RFC-NNN-slug.md`; archive completed/superseded files in `archive/`.
- **Depth & index:** Keep `docs/` **≤ 2–3 levels deep** with a `docs/README.md` index (relative paths + 1-line descriptions).

```text
# ❌ Unfindable — forces blind grep
docs/eng/backend/v2/notes.md, docs/2026-06-06.md, docs/User Guide.md
# ✅ Self-describing — glob and human scannable
docs/auth-flow.md, docs/plans/2026-06-15-auth-refactor.md, docs/runbooks/deploy.md
```

*Why: humans and agents (`ls`/`glob`) pick files by filename before reading bodies.*

### 3. Split and prevent rot

**Split on observable triggers:** separate `README.md` from `AGENTS.md` once non-obvious commands or guardrails exist; add `<pkg>/AGENTS.md` deltas in monorepos; move multi-step agent procedures to `SKILL.md`. Link code, not volatile snippets; update docs in same PR.

### 4. Verify

- **Single owner:** Zero duplicated command/rule blocks across `README.md`, `AGENTS.md`, `CLAUDE.md`.
- **Naming & depth:** Zero spaces, vague catch-alls (`notes.md`, `misc.md`), or `docs/` depth > 3.
- **Budgets & links:** `AGENTS.md` files meet budgets in the `followable-docs` skill's architecture reference; linked paths exist.

## Output Contract

- Proposed or updated repo doc tree and index (`docs/README.md` + `AGENTS.md` pointers).
- Audit summary: moves, renames, archives, splits, and links applied.

## Operating Rules

1. **Match existing conventions.** Keep `docs/decisions/` or `docs/adr/` if established — never mass-rename working trees unasked.
2. **Harden agent prose separately.** For rule wording, hedges, and rationalizations, use `followable-docs`.
3. **Never hide truth in images.** Pair diagrams with Mermaid or text tables for `grep` and agents.

**Start now:** Inspect root/`docs/` (`ls`), map duplicates, list renames/splits/missing docs (template index: `references/templates.md`) before writing.
