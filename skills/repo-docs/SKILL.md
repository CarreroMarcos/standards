---
name: repo-docs
description: "Use when setting up, auditing, splitting, or naming repository docs for software engineers and AI coding agents (README.md, ARCHITECTURE.md, CONTRIBUTING.md, ADRs, RFCs, runbooks, AGENTS.md) when docs are hard to find, duplicated between engineer and agent files, or inconsistently named."
---

# Repo Docs

**Core principle:** Humans need narrative and intent; agents need exact commands and boundaries. Separate the entrypoints, name files predictably, and link instead of copying.

## Purpose

Design, organize, name, and audit host-agnostic repo docs for engineers and coding agents (Opus 5.5, ChatGPT 6.2 Sol, Gemini 4 Neon) using Hybrid SSoT and progressive disclosure.

## Workflow

### 1. Map audiences and ownership (Hybrid SSoT)

**Assign one owner per fact** (`references/repo_layout.md`; copy-paste templates in `references/templates.md`):
- **Human docs (`README.md`, `ARCHITECTURE.md`, `CONTRIBUTING.md`, `SECURITY.md`, `CHANGELOG.md`):** Product overview, quickstart, topology, governance, release history.
- **Agent entrypoints (`AGENTS.md`, `<pkg>/AGENTS.md`):** Exact build/test/lint commands, quirks, inline 1-line safety guardrails, pointers to human docs. Omit `CLAUDE.md` (native fallback) or keep it `@AGENTS.md`.
- **Institutional memory (`docs/adr/` or `docs/decisions/`, `docs/design/` or `docs/rfcs/`, `docs/runbooks/`, `docs/plans/`):** Durable *why*, proposals, and operational checklists for both audiences.
- **Public web docs (`llms.txt`):** Site-root crawler index only — never a repo-root substitute for `AGENTS.md`.

*Why: copying prose across human and agent files drifts; linking keeps one owner while inline guardrails prevent retrieval failure.*

### 2. Enforce naming and shallow layout

**Use predictable filenames** (`references/repo_layout.md`):
- **Root control files:** `UPPERCASE.md` (`README.md`, `AGENTS.md`, `ARCHITECTURE.md`, `CONTRIBUTING.md`, `SECURITY.md`).
- **Topic & runbook docs:** lowercase `kebab-case.md` (`docs/auth-flow.md`, `docs/runbooks/database-failover.md`).
- **ADRs:** `0NNN-kebab-slug.md` (`docs/adr/0001-use-postgres.md`).
- **Designs / plans:** `YYYY-MM-topic-slug.md` or `RFC-NNN-slug.md`; archive completed/superseded files in `archive/`.
- **Depth & index:** Keep `docs/` **≤ 2–3 levels deep** with a `docs/README.md` index (relative paths + 1-line descriptions).

```text
# ❌ Unfindable — forces blind grep
docs/eng/backend/v2/notes.md, docs/2026-06-06.md, docs/User Guide.md
# ✅ Self-describing — glob and human scannable
docs/auth-flow.md, docs/plans/2026-06-06-auth-refactor.md, docs/runbooks/deploy.md
```

*Why: humans and agents (`ls`/`glob`) pick files by filename before reading bodies.*

### 3. Split and prevent rot

**Split on observable triggers:** separate `README.md` from `AGENTS.md` once non-obvious commands or guardrails exist; add `<pkg>/AGENTS.md` deltas in monorepos; move multi-step agent procedures to `SKILL.md`. Link to code instead of volatile snippets; update docs in the same PR.

### 4. Verify

- **Single owner:** Zero duplicated command/rule blocks across `README.md`, `AGENTS.md`, `CLAUDE.md`.
- **Naming & depth:** Zero spaces, vague catch-alls (`notes.md`, `misc.md`), or `docs/` depth > 3.
- **Budgets & links:** Root `AGENTS.md` ≤ 150 lines; nested ≤ 100; every linked path exists.

## Output Contract

- Proposed or updated repo doc tree and index (`docs/README.md` + `AGENTS.md` pointers).
- Audit summary: moves, renames, archives, splits, and links applied.

## Operating Rules

1. **Match existing conventions.** Keep `docs/decisions/` or `docs/adr/` if established — never mass-rename working trees unasked.
2. **Harden agent prose separately.** For rule wording, hedges, and rationalizations, use `followable-docs`.
3. **Never hide truth in images.** Pair diagrams with Mermaid or text tables for `grep` and agents.

**Start now:** Inspect root and `docs/` (`ls`), map duplicates, and list renames, splits, or missing docs (`references/templates.md`) before writing.
