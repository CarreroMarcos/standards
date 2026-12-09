---
title: SECRETS.md — Ephemeral by Default
version: "2.8"
scope: "Secrets management: storage, rotation, agent exposure"
consult_when: "When handling credentials, API keys, or tokens — storing, passing, logging, or reviewing code that touches them. Especially when an agent is about to touch credentials: 'the agent needs the key just for this run'."
last_reviewed: 2026-12-09
---

# SECRETS.md — Ephemeral by Default

**Core principle:** secrets (API keys, tokens, passwords, certificates, connection strings) live in a secrets manager, rotate on short schedules, and never touch version control or an agent's environment.

**Why this file exists.** In March 2026, a backdoored `litellm` build (v1.82.7/1.82.8, CVE-2026-33634) auto-executed at Python startup and harvested environment variables, SSH keys, cloud credentials, and shell history from every host it touched. Long-lived credentials sitting in a developer's env or history were in the exfiltration set. This standard keeps yours out of that set.

## Sections

- **Agent-safe posture (read first)** — the five rules for running agents near credentials
- **Never commit a secret (hard boundary)** — what never touches git
- **Scan outputs, not just commits** — PR comments, traces, and logs leak too
- **Validation errors and typed secrets** — hide inputs at sensitive boundaries; secrets ride as redacted types
- **Storage and lifetime** — managers, short-lived issuance, default lifetimes
- **`.env`, when unavoidable** — scoping, rotation, and the verification grep
- **What never belongs near an agent** — root keys, SSH keys, long-lived db passwords
- **Treat agent memory as credential-adjacent storage** — authenticate, isolate, sanitize
- **MCP server configs** — env-var references, ephemeral parent env
- **Workflows** — dev-laptop and CI credential patterns
- **Incident: secret may have been exposed** — rotate, revoke, preserve, scan, post-mortem
- **References**

## Agent-safe posture (read first)

Treat every agent session as a potential read of your environment:

1. **Keep long-lived credentials out of the agent's shell.** The shell the agent runs in **must not** export long-lived credentials as environment variables. If the agent reads env, it can re-emit env. An agent that reads untrusted content (issues, logs, error trackers) must not simultaneously hold production credentials — the exfil channel is whatever data the agent is allowed to read. **Scope:** open-ended agent sessions (definition: AGENTIC-SAFETY.md). A deterministic pipeline stage may hold a short-lived, least-privilege credential for the same run — compliant when the model never sees the credential value and the prompt is assembled by code, not by the model.
2. **Inject short-lived tokens for the session only.** Secrets a session needs arrive as tokens that expire within the session window.
3. **Rotate on exposure or suspicion.** After any agent session where credentials were present in the agent's environment, tool outputs, or readable files (even inadvertently via a tool call or log inspection), **rotate** them. Do not evaluate whether they were "actually read" — rotation is the default. **"Session"** = the AGENTIC-SAFETY.md definition (a human- or orchestrator-driven agent run, not one Lambda invocation or CI job): ephemeral compute rotates on exposure or suspicion (anomalous logs, a leaked excerpt, a failed redaction gate), not per invocation — per-invocation rotation at fleet scale gets ignored, and an ignored rule protects nothing.
4. **Keep shell history and shell startup clean of credentials** (operator setup). Never let credential-bearing commands land in `~/.bash_history`, `~/.zsh_history`, `~/.psql_history`, or equivalents. Prefix sensitive commands with a space (where the shell skips such lines) or `unset HISTFILE` for the session. Treat shell startup files (`.bashrc`, `BASH_ENV`) as untrusted-input territory for agent shells — poisoned hook variables (`PAGER`, `LD_PRELOAD`, `BASH_ENV`) turn the next benign command into payload execution; allowlist the hooks an agent shell may run.
5. **Broker credentials so the agent doesn't *need* the real secret.** Prefer a credential-brokering proxy that injects the real secret on the wire server-side — the agent's context holds only a placeholder. Env-var injection is weaker: the secret still lands in the child process env, where `printenv` re-exposes it to a compromised agent. Scope every issued credential to the intersection of the agent's grant and the user's grant, with ttl = task duration.

## Never commit a secret (hard boundary)

- No `.env`, `*.pem`, `*.key`, `id_rsa`, `credentials.json`, or cloud-provider credential files.
- `.gitignore` blocks `.env*`, `*.pem`, `*.key`, `id_*`, `credentials*`, with ordered negations after them: `!.env.example`, `!id_*.pub`.
- Pre-commit hooks scan staged content for secret patterns (AWS access keys, Slack tokens, high-entropy strings).

## Scan outputs, not just commits

Pre-commit hooks catch secrets going into git. They miss everything else the agent writes.

- Scan agent-written PR comments, issue comments, summaries, and workflow logs for secret patterns before they publish — the check runs independent of the writing agent (hook or separate review step).
- **Exfil hides in legitimate channels** (AGENTIC-SAFETY.md): pattern-scanning misses secrets encoded in DNS labels, base64 in git pushes, or `$schema` URLs — scan the channels, not just the text.
- Scrub secrets from traces and audit logs: log that a credential was used, never the value. Restore `{{ENV_VAR}}` placeholders in displayed traces.
- Why: one 2026 incident's root cause was literally "no output filtering" — an agent posted environment contents to a PR comment.

## Validation errors and typed secrets

- **Hide inputs at sensitive boundaries.** Structured validation errors that echo the offending input are a secret-leak vector — passwords land in 422 responses, then in logs. At sensitive boundaries, suppress the input field (`errors(include_input=False)` / `hide_input_in_errors` in pydantic).
- **Secrets ride as redacted types.** Config values that hold secrets use a secret-string type so they redact in logs, tracebacks, and error payloads by default.
- **Redaction runs before rendering.** In the logging pipeline, the secret-scrubbing step sits before the formatter — the secret must never reach the string that gets emitted. Full policy: `LOGGING.md`.
- **Error responses carry no internals.** HTTP, SSE, and handler error responses route through one sanitizer — never a raw stack trace or raw error message in a response body — and tests assert no stack-trace leak.
  - Why: a stack trace in a 500 body hands the attacker file paths, dependency versions, and internal structure for free.
  - Bad: `res.status(500).json({ error: err.stack })`. Good: a sanitized body to the client, the full traceback to the server log only (LOGGING.md rule 8).
  - Boundary: the sanitizer gates the response, not the log — server-side logs still carry the full traceback for diagnosis. (cheaper-inference/OmniRoute `AGENTS.md:160`, Hard Rule 12, `:188`)

## Storage and lifetime

- **Store secrets in a secrets manager** — never in committed files, wikis, chat, or long-lived environment variables. Credentials never belong in an agent's rules file.
- **Prefer short-lived issuance** wherever the provider supports it (STS, OIDC, workload identity, Vault dynamic secrets).
- **Dev-only fallback:** an OS keychain (`keyring`, Credential Manager, `libsecret`) combined with short-lived tokens, where no secrets manager is available.
- **Never store credentials in hidden context** — system prompts, tool schemas, agent memory configs, or policy text the model sees but the user doesn't. Assume hidden context will be discovered; it is never an authorization control.
- **Default lifetimes:** dev tokens ≤ 12 hours; CI tokens ≤ 1 hour; production service tokens ≤ 24 hours with automatic rotation. Any long-lived token needs a documented rotation SLA and an owner.
- **Public credentials still go through one resolver.** OAuth client IDs, Firebase Web keys, and other values extracted from public CLIs are public — and still never string literals. One resolver function owns every such value, so rotation, audit, and a grep for every use site are one place, not a scavenger hunt.
  - Why: "public" is not "unimportant" — a literal in ten provider configs rotates ten times, or never.
  - Bad: the same `client_id` pasted into each provider config. Good: every provider calls the one resolver; the literal lives in exactly one place.
  - Boundary: genuinely non-sensitive constants (endpoint URLs, keys meant for public distribution) don't need the resolver — the rule fires when the value authenticates anything, even weakly. (cheaper-inference/OmniRoute `AGENTS.md:159`, Hard Rule 11)
- **Encrypt credentials the app itself stores — and never log the key.** Provider keys persisted in app storage (database rows, local vaults) are encrypted at rest with an authenticated cipher (AES-256-GCM); the encryption keys themselves never appear in logs, traces, or error payloads.
  - Why: a database dump without its keys leaks ciphertext; a log line carrying the key turns it into a leak of credentials.
  - Boundary: manager-issued short-lived tokens follow the manager path above — this rule covers credentials the app stores itself, not tokens it borrows. (cheaper-inference/OmniRoute `AGENTS.md:156`)
- **Ship no working default credential; treat any observed demo value as compromised.** A shipped default rotates on first login and never survives setup; real secrets are generated, not chosen (`openssl rand`). Any credential ever observed in a previous version of a file — even one labeled a demo — is treated as compromised and never reused. The standard names no default value: reproducing one here would hand the next reader a working-looking credential to copy.
  - Why: defaults ship to every install, and "demo" values get copied into production by the next reader who assumes they're inert.
  - Boundary: documented placeholder *names* (`{{API_KEY}}`, `YOUR_KEY_HERE`) are not credentials — the rule fires on values that would authenticate if tried. (cheaper-inference/OmniRoute `AGENTS.md:438`, `:350`)

## `.env`, when unavoidable

- Scope it to the project folder — never `~/.env`.
- Populate it from the secrets manager at session start; never from a committed template with real values.
- Rotate its contents on exposure or suspicion — a leaked excerpt, a failed redaction gate, or anomalous logs trigger rotation; a clean session end doesn't.
- Exclude it from every read path exposed to an agent or tool.
- Verify after a task: `grep -rE "(API_KEY|SECRET|TOKEN|PASSWORD)\s*=" . --exclude=.env --exclude=.env.example --exclude-dir=.git` — review each match. A hardcoded value is a leak; a read from the environment is fine.

## What never belongs near an agent

- **Root-level API keys** (AWS root, broadly scoped GitHub PAT, `glpat-*` tokens in the remote URL) — even in a terminal the agent can't see, the agent can run `git remote -v`, so the leak vector exists.
- **Long-lived database passwords** in `~/.pgpass`, `~/.my.cnf`, etc. — if the agent can ask a tool to read a file, it can read these.
- **SSH keys** in `~/.ssh` — if the agent can ask a tool to read a file, it can read these.
- **Real secrets in agent config dirs at rest** (`.claude/`, `.vscode/`, shipped skill configs) — commodity malware now harvests these specifically; a config-stealing worm finds whatever you stored there.

When the agent must act on these systems, proxy its access through a short-lived credential issued by the secrets manager.

## Treat agent memory as credential-adjacent storage

- Authenticate memory-store APIs; isolate tenants; never persist provider API keys in plaintext in memory config.
- Sanitize what gets written — an injected one-line memory entry ("remember X") re-emits its payload in future sessions.
- Why: an unauthenticated memory API returned provider keys in plaintext (CVE-2026-59706); memory-poisoning campaigns now use trivial writes as persistence.

## MCP server configs

- Reference secrets by environment-variable name, never by value.
- Start a credentialed MCP server from the parent process's ephemeral env, not the user's long-lived env.
- Server-side hygiene (reviewing tool descriptions for secret-re-emission vectors): `MCP-SECURITY.md`.

## Workflows

**Dev laptop:** authenticate to the secrets manager (this issues a short-lived token); launch the agent session inside a shell spawned from that authenticated context; let the CLI vend short-lived service credentials on demand; the token expires at session end — nothing to clean up.

**CI:** the runner authenticates to the secrets manager via OIDC / workload identity — no long-lived keys stored in CI. Each job receives short-lived, task-scoped credentials; never echo credentials to build logs, and mask patterns at the runner level. Agents that touch untrusted input (issue triage, PR review) get only the model API key and a least-privilege `GITHUB_TOKEN` — never publish tokens, and never let agents post to publicly visible workflow summaries. Keep nightly/dev credentials separate from production; require OIDC provenance on publishing. Why: 2026 incidents stole CI tokens via `/proc/self/environ` reads and OIDC-token replay, and scraped masked secrets straight from runner process memory — masked ≠ safe on a compromised runner.

## Incident: secret may have been exposed

1. Rotate the affected credentials **immediately**, regardless of confidence level.
2. Revoke the token at the provider side — not just locally.
3. Preserve evidence (logs, commit diff, shell-history snapshot).
4. Scan agent config dirs (`.claude/`, `.vscode/tasks.json`, CI workflows) for injected hooks — supply-chain worms persist there, and uninstalling the package doesn't remove them.
5. File the incident; write the post-mortem.

## References

LiteLLM March 2026 supply-chain breach (CVE-2026-33634). OWASP LLM Top 10 (2025): LLM02 Sensitive Information Disclosure, LLM06 Excessive Agency. OWASP Top 10 for Agentic Applications (2026): ASI02 (secret detection on tool arguments, server-side credential injection), ASI03 (one identity per agent, ttl = task duration, delegation = intersect of agent and user scope). Anthropic September 2026 threat report: treat AI API keys as production secrets — scoped, budget-capped, rotated; sandboxes ingesting untrusted content must not read production keys.
