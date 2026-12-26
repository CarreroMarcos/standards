# Dual-Audience Document Templates (Engineers + Agents)

Standard, host-agnostic templates for software repository docs, optimized for engineers and Dec 2026 frontier coding agents. Load on demand when creating or standardizing a specific doc.

**Load only the one template you need** — do not load the whole set:

| Doc | Load |
|---|---|
| `README.md` | `references/templates/readme.md` |
| `AGENTS.md` (+ nested delta) | `references/templates/agents-md.md` |
| `ARCHITECTURE.md` | `references/templates/architecture.md` |
| `CONTRIBUTING.md` & `SECURITY.md` | `references/templates/contributing-security.md` |
| `docs/README.md` index | `references/templates/docs-index.md` |
| ADR (MADR 4.0) | `references/templates/adr.md` |
| Design doc / RFC | `references/templates/design-doc.md` |
| Runbook | `references/templates/runbook.md` |
| Plan | `references/templates/plan.md` |

**Next step:** Pick the template matching the doc you are creating or auditing, strip unused optional sections, and verify every linked path exists before merging.
