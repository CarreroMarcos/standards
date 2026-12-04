# Repository Documentation Layout, Naming, and Hybrid SSoT

Detail for Steps 1–3 of `SKILL.md`. Load when scaffolding a repo's doc tree, choosing between doc types, or auditing naming and human↔agent duplication.

## Canonical repository documentation matrix

Length budgets live in the `followable-docs` skill (`references/architecture.md`); budget cells point there instead of copying values.

| File / Path | Primary Audience | Purpose / Job | Budget | SSoT Role |
|---|---|---|---|---|
| `README.md` | Engineers | 30-second front door: what it is, why, quickstart, topology link, links to `docs/` | Short & scannable | SSoT for project identity & engineer quickstart |
| `AGENTS.md` | AI coding agents (all tools) | Always-loaded exact build/test/lint commands, inline critical guardrails, quirks, doc pointers | `followable-docs` budget | Universal SSoT for repo-wide agent execution rules |
| `CLAUDE.md` | Claude Code *(optional)* | Omit by default (native `AGENTS.md` fallback); if Claude-only overrides exist, import `@AGENTS.md` + delta | Thin wrapper | Adapter pointing to `AGENTS.md` (never a copy) |
| `<pkg>/AGENTS.md` | AI agents (monorepos) | Package/service-specific commands, local stack quirks, subtree deltas | `followable-docs` budget | Local SSoT delta for subtree (never repeats root) |
| `ARCHITECTURE.md` | Humans + Agents (on-demand) | System topology, component boundaries, data flow (Mermaid), ADR summary — no volatile file-by-file map | Concise, high-level | SSoT for system design & invariants |
| `CONTRIBUTING.md` | Engineers + Agents (on-demand) | Branching, PR/MR review workflow, preflight checks, governance | Concise | SSoT for contribution & review process |
| `SECURITY.md` | Humans + Security agents | Vulnerability reporting policy, supported versions | ~1 page | SSoT for security disclosure policy |
| `CHANGELOG.md` | Humans + Agents (on-demand) | Chronological release notes, breaking changes, deprecations | Append-only | SSoT for version history |
| `docs/README.md` | Humans + Agents | Subfolder index: relative paths + 1-line factual purpose per doc | Short index | Navigation map (eliminates blind directory scans) |
| `docs/decisions/` or `docs/adr/` | Humans + Agents (on-demand) | Immutable ADRs recording *why* key choices were made & rejected options | 1–2 pages / ADR | SSoT for architectural rationale & constraints |
| `docs/design/` or `docs/rfcs/` | Humans (+ Agents drafting) | Pre-implementation proposals and trade-off analyses; archive once shipped/superseded | Scoped per RFC | SSoT for in-flight design proposals |
| `docs/runbooks/` | Humans + Ops agents | Step-by-step deploy, failover, incident, and recovery checklists | Actionable checklists | SSoT for operational procedures |
| `docs/plans/` | Humans + Agents | Active multi-step rollout/migration plans; archive when done | Active only | Temporary execution plans |
| `.agents/skills/<name>/SKILL.md` | AI coding agents | Reusable multi-step procedures loaded on demand via YAML frontmatter | `followable-docs` budget + `references/` | SSoT for conditional task workflows |
| `llms.txt` *(docs site root)* | External AI crawlers/chatbots | Curated 10–50 link map of public `.md` docs at `https://site/llms.txt` | Concise index | External web-doc index (not a repo `AGENTS.md` substitute) |

## Hybrid SSoT between human docs and agent docs

- **One canonical owner per fact; link, never copy.**
  - Put narrative, onboarding, and governance in `README.md`, `ARCHITECTURE.md`, and `CONTRIBUTING.md`.
  - Put machine-executable commands, repo traps, and non-negotiable guardrails in `AGENTS.md`, and link out (`For PR/branch rules, see CONTRIBUTING.md`).
- **Critical Inlining exception:** Keep non-negotiable safety/destructive guardrails (e.g., prod DB protection, secret boundaries) inline as 1-line rules in `AGENTS.md` even when full policy lives in `SECURITY.md` or `docs/runbooks/` — pure pointers suffer retrieval failure.
- **Deterministic scoping over prose pointers:** When a harness supports path-scoped rules (`.claude/rules/*.md` `paths:`, `.cursor/rules/*.mdc` `globs:`), attach domain guides directly to file globs instead of bloating root `AGENTS.md`.
- **Keep authoritative docs in-repo:** Docs living only in external wikis (Notion, Confluence, Slack) are invisible to coding agents. Keep engineering truth in git and update it in the same PR as code changes.

## Canonical repo tree

```text
repo-root/
├── README.md                              # Human front door
├── AGENTS.md                              # Lean agent router (`followable-docs` budget)
├── CLAUDE.md                              # Optional 1-line adapter: `@AGENTS.md`
├── ARCHITECTURE.md                        # System topology & invariants (or in docs/)
├── CONTRIBUTING.md                        # PR & contribution workflow
├── SECURITY.md                            # Vulnerability disclosure policy
├── CHANGELOG.md                           # Release history
├── .agents/skills/<skill-name>/SKILL.md   # On-demand multi-step playbooks
├── docs/
│   ├── README.md                          # Index: relative paths + 1-line purpose
│   ├── adr/                               # (or docs/decisions/) 0001-use-postgres.md
│   ├── design/                            # (or docs/rfcs/) 2026-06-event-pipeline.md + archive/
│   ├── runbooks/                          # deployment.md, database-failover.md
│   └── plans/                             # 2026-11-v2-migration-plan.md + archive/
└── packages/                              # Monorepo localized deltas (`followable-docs` budget)
    ├── api/AGENTS.md
    └── ui/AGENTS.md
```

## Naming rules & discoverability anti-patterns

| Pattern | Rule | Examples |
|---|---|---|
| Root control files | `UPPERCASE.md` | `README.md`, `AGENTS.md`, `SECURITY.md` |
| Topic guides & runbooks | Lowercase `kebab-case.md` (verb or symptom-first for runbooks) | `docs/rate-limiting.md`, `docs/runbooks/troubleshooting-5xx.md` |
| ADRs | Zero-padded 4-digit prefix + `kebab-slug.md` (immutable; supersede, never overwrite) | `docs/adr/0014-token-bucket-limits.md` |
| Design docs / plans | `YYYY-MM-topic-slug.md` or `RFC-NNN-slug.md` | `docs/design/2026-06-redis-cache.md` |
| Optional frontmatter | `title`, `description`, `tags`, `last_updated` for fast header-only filtering | — |

**Anti-patterns to eliminate:**
- **Vague catch-alls:** `notes.md`, `misc.md`, `stuff.md`, `utils.md` — zero signal in `ls`/`glob`. Split by topic.
- **Date-only names:** `2026-06-06.md` — forces opening files blindly. Always append a topic slug.
- **Deep nesting (> 3 levels):** `docs/eng/backend/auth/v2/config/setup.md` — fragile links and higher agent path hallucination.
- **Spaces or mixed case:** `User Guide.md`, `DeployDetails.md` — breaks predictable globs and requires shell escaping.
- **Unarchived completed plans/RFCs:** Agents treat stale plans in active folders as live requirements. Move to `archive/` or mark `Superseded by ...` at line 1.
- **Image-only diagrams:** Pair diagrams with Mermaid or text tables so `grep` and text-first agents can parse them.

**Next step:** Audit the target repo's existing root and `docs/` files against the matrix above, then apply renames, archives, and pointers in one clean PR.
