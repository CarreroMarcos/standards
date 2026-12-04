# Document Architecture: Length, Splitting, SSoT vs. Hybrid, and 2026 Models

Detail for Steps 1, 3, and 5 of `SKILL.md`. Load when sizing, splitting, scoping, or auditing an agent-facing doc.

## Optimal length budgets

Instruction adherence degrades as active context and simultaneous rule count grow (IFScale benchmark: sharp drop-offs past ~150–200 concurrent constraints; ETH Zurich 2026: bloated auto-generated repo context files cut task success by ~3% and raised token cost >20%).

| Doc class | Target budget | Why this limit |
|---|---|---|
| Always-loaded root (`AGENTS.md`, `CLAUDE.md`) | **≤ 150 lines** (~600–800 words) | Loaded every turn; competes with system prompt and tool schemas. |
| Nested package (`<pkg>/AGENTS.md`) | **≤ 100 lines** (deltas only) | Concatenated root → leaf under cumulative byte caps (~32 KiB). |
| Triggered skill (`SKILL.md`) | **≤ 500 words** (≤ 200 if frequent) | Loaded on every trigger; excess tokens dilute the active task. |
| On-demand reference (`docs/`, `references/`) | **≤ 800 lines** (~2,000 words) | Loaded selectively, but long files still suffer mid-file attention drop. |

**Apply the Delete Test to every line.** If deleting a line leaves agent behavior unchanged — or if the agent can discover the fact from code, `package.json`, linters, or `ls` — delete it. Keep only *non-discoverable* facts: exact build/test commands, legacy traps not to copy, invisible constraints, and corrections repeated across sessions.

**Move mechanical rules out of prose.** Formatting, linting, type rules, secret scanning, and forbidden paths belong in linters, pre-commit hooks, or CI — not markdown. Prose is non-deterministic; tools are deterministic.

## When to split a doc

Split when **any** observable trigger fires:

1. **Over budget** for its doc class (root > 150 lines, nested > 100 lines, `SKILL.md` > 500 words, reference > 800 lines).
2. **Mixed load frequency:** Universal rules (needed every turn) sit beside situational rules (DB migrations, releases, UI).
3. **Multiple domains:** An agent working on Topic A pays attention tax for Topic B.
4. **Mixed doc types:** Sequential procedures (workflows with phase gates) mixed with non-linear reference rules.
5. **Heavy examples or schemas:** Examples/schemas exceed ~30% of an always-loaded file → move to `references/` or `docs/`.

**How to split:** Prefer harness-enforced path/glob scoping over prose pointers whenever the runtime supports it:
- **Path-scoped rules (deterministic):** `.claude/rules/*.md` with YAML `paths:` globs or `.cursor/rules/*.mdc` with `globs:`. Rules load automatically on matching file touch with zero root token tax.
- **Conditional prose pointers (fallback):** Extract into `references/<topic>.md` or `docs/<topic>.md` and leave a 1-line conditional pointer (`Read docs/db-migrations.md before editing prisma/schema.prisma`). Never force-load a reference file.

## SSoT vs. Hybrid architecture

**Verdict: Hybrid (Canonical SSoT + Thin Pointers + Critical Inlining).**

- **Why pure SSoT with pointers fails:** *Retrieval failure.* If a non-negotiable guardrail (security, data loss, irreversible ops) lives only behind a link, an agent working on an adjacent task won't trigger the read and will violate it.
- **Why full duplication fails:** *Silent drift.* Two copies diverge; agents obey the stale copy or stall on contradictions.

### The 3-layer Hybrid pattern

1. **Canonical SSoT:** One authoritative file per topic (`AGENTS.md` for repo rules; `docs/<topic>.md` or `references/<topic>.md` for deep dives). Parallel tool entrypoints (`CLAUDE.md`) stay omitted (native fallback) or thin pointers (`@AGENTS.md`) — never duplicated prose. Watch for silent shadowing: a standalone `CLAUDE.md` without `@AGENTS.md` overrides `AGENTS.md`.
2. **Critical Inlining (the hybrid exception):** Non-negotiable guardrails (security boundaries, destructive-action limits, high-frequency landmines) stay **inline as 1-line rules** in the always-loaded hub, linked to the canonical doc for details (`→ docs/security.md`), and backed by hooks or CI.
3. **Progressive Disclosure:** Situational workflows, schemas, and long examples live in path-scoped rules, linked sub-files, or skills, loaded only when their trigger condition matches.

### Monorepo inheritance & conflict precedence

- **Split nested `AGENTS.md` inheritance into two classes:**
  - *Operational rules (cascade & override):* test runner, build flags, local stack — closest `AGENTS.md` wins.
  - *Governance/safety rules (cascade & accumulate):* security boundaries, migration/deploy gates — root invariants are additive and non-overridable.
- **Keep nested files as deltas only** — never copy root rules into package files.
- **State explicit conflict precedence** when layers can collide: `Hard hooks/CI > Safety invariants > Explicit user prompt > Local scope > Root defaults`. Move non-negotiables into harness config (`settings.json`, pre-tool hooks) so precedence is never left to LLM judgment.

## Compaction survival, subagent isolation, and doc rot

- **Compaction survival:** Root `AGENTS.md`/`CLAUDE.md` is re-injected across `/compact`, while loaded sub-files and chat directives get summarized away. Keep session-critical invariants in root or hooks, never only in linked references.
- **Subagent isolation:** Spawned subagents do not inherit parent conversation rules — only repo files plus what is restated in their prompt. Docs that delegate to subagents must require self-contained handoff constraints.
- **Prevent doc rot:** Link to canonical source files instead of pasting volatile multi-line snippets or brittle file trees. Add CI freshness checks on PRs touching manifests (`package.json`, `pyproject.toml`, `Makefile`) to verify referenced paths and script names still exist, and update `AGENTS.md` in the same PR as command or boundary changes.

## Frontier model calibration (Dec 2026)

Calibrated for **Claude Opus 5.5**, **ChatGPT 6.2 Sol**, and **Gemini 4 Neon**:

- **Dial back shouting.** Modern frontier models are hyper-responsive to system prompts. Legacy `CRITICAL: YOU MUST` and stacked ALL-CAPS cause **overtriggering**, redundant tool loops, and the "Obedience Trap." Use calm, direct imperatives + a 1-line mechanistic *why*. Reserve ALL-CAPS / Iron Law blocks strictly for the single true non-negotiable per doc.
- **Drop legacy reasoning hacks.** Delete "think step-by-step" or "take a deep breath" — they conflict with native reasoning loops and effort knobs (`medium`/`high`/`xhigh`).
- **Use structural boundaries & machine-readable contracts.** Separate instructions from data with clear markdown headers (`#`, `##`) or XML tags (`<rules>`, `<examples>`, `<untrusted_input>`). Prefer compact tables, checklists, and explicit input/output schemas over narrative prose for routing matrices and handoffs.
- **Sandwich long docs + explicit stop conditions.** Put thesis and static prefixes at the top (keeps prompt caches warm); put the next action and a verifiable stop condition (exact command + pass criterion) at the bottom.
- **Mark settled ground.** In state/handoff docs, explicitly label settled decisions ("X is settled; do not re-evaluate") so reasoning models do not re-litigate closed choices.
- **Close the loop with a check.** Pair prose rules with an objective verification command (`pnpm test`, `rg ...`, `wc -w`) — closed-loop checks outperform prose reminders alone.

## Existing-doc audit checklist

Run this pass before rewriting any existing doc:

1. **Measure:** `wc -l` and `wc -w`. Compare against the doc-class budget above.
2. **Delete Test:** Cut every line the agent already obeys unaided or can infer from code/files (directory trees, obvious style advice, framework tutorials, stale code snippets).
3. **Offload mechanics:** Flag rules a linter, formatter, hook, or CI check can enforce deterministically.
4. **Check SSoT, scoping & precedence:** Replace parallel duplicates with thin pointers (`@AGENTS.md`); move domain rules to path-scoped rules (`.claude/rules/`, `.cursor/rules/`) or conditional pointers; keep critical guardrails inline for compaction survival; check monorepo deltas and conflict precedence.
5. **De-escalate shouting:** Strip decorative `CRITICAL`/`IMPORTANT`/ALL-CAPS; replace with calm imperatives + mechanistic *why*.
6. **Check boundaries & stop conditions:** Static rules and thesis at top; untrusted data isolated; verifiable stop condition at bottom.
7. **Proceed to `references/techniques.md`** for rule-level wording hardening. (For repo-wide human + agent doc layout and naming, see the `repo-docs` skill.)
