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
