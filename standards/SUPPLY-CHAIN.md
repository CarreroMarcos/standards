---
title: Supply Chain Security
version: "2.12"
scope: "Supply chain security: dependencies, provenance, SBOM"
consult_when: "When adding, upgrading, or reviewing a dependency, package, skill, or any third-party code — 'it's just a patch bump', 'the model recommended this package'."
last_reviewed: 2026-12-21
---

# Supply Chain Security

**Core principle:** a familiar name is not evidence of a clean artifact — resolve every suggested package at the registry before installing.

Applies to: adding, upgrading, or regenerating dependencies in AI-assisted development.

## Sections

- **The attack: slopsquatting** — hallucinated package names as the delivery mechanism
- **The second attack: poisoning the real package** — the 2026 worm wave through legitimate packages
- **Upstream triage capacity is a supply-chain dependency** — an overwhelmed project's review availability is degraded
- **Verify every suggested package at the registry — before installing** — resolve first, install second; release-age gating for new versions too
- **Treat the model as a supply-chain artifact** — pin model IDs; model change = dependency update
- **Make dependency additions explicit and pinned** — manifests and lockfiles, reviewed diffs
- **Adding a dependency is a last resort** — platform API, stdlib, or inline first; every dep traceable to a consumer
- **A dependency bump is a repo-wide, verified operation** — no ephemeral pins, every duplicate in one commit
- **Pin policy follows the audience** — exact pins internal, wide ranges published
- **Vendored and copied code is read-only** — no fixes to the baseline; small patches with upstream links, license attribution in the same PR
- **The artifact your gates measure against is a trust root** — eval corpora and ground-truth sets get lockfile treatment
- **The agent never adds a dependency on its own** — propose; human approves
- **Deny install-time execution by default** — scripts off, sandboxed installs
- **Repo config is an outbound channel** — repo-controlled config must not expand your secrets into requests or bind your credentials to its endpoints
- **Treat agent config and skill supply chain as executable** — MCP servers and skills are supply-chain artifacts
- **Scan what you pull in** — what to scan, when, and how to triage what it returns
- **References**

## The attack: slopsquatting

AI assistants hallucinate package names. Research across 17 LLMs (2025) found that ~20% of AI-generated code samples referenced packages that do not exist. Of those, 43% recurred across multiple queries — meaning attackers can predict which names to register.

An attacker registers a hallucinated name on PyPI/npm, and `pip install <hallucinated-name>` installs their code. The hallucination is the delivery mechanism.

## The second attack: poisoning the real package

Slopsquatting is the 2025 threat. The 2026 threat is the real package going bad: maintainer-account compromise, CI/OIDC abuse, and trusted publishing minting malware with valid Sigstore provenance — provenance attests build identity, not source honesty.

The 2026 worm wave proved it: ChainDrop (Oct 2025), Mini Shai-Hulud (Aug 2026), and the axios compromise via TanStack (Sep 2026) all shipped hostile code through legitimate packages with valid provenance. Every check in the old playbook passed; the artifact was hostile anyway.

Treat every dependency update with the same suspicion as a new dependency. A familiar name is not evidence of a clean artifact.

## Upstream triage capacity is a supply-chain dependency

**Treat an upstream triage backlog as a signal, not just the absence of a CVE.** A project drowning in invalid AI-generated reports has degraded review availability — real fixes land slower, and refresh decisions should weight that alongside the vulnerability count.

- Why: 2026: Google paused new OSS VRP product-vulnerability submissions after invalid automated reports overwhelmed maintainers (supply-chain reports stayed open); curl and the Internet Bug Bounty reportedly cut payouts for the same reason within nine months. Unverified output is a systems problem, not a prompting problem — and it degrades the review surface every dependency counts on.

## Verify every suggested package at the registry — before installing

Resolve the name against the official registry first:

```bash
pip index versions <package-name>  # Python
npm view <package-name> version    # Node
```

For a package name the agent is introducing: if it does not resolve on the official registry, do not install it. Resolve first, install second — no exceptions for "it looks legitimate" or a plausible repo URL. Dependencies already declared in the repo's manifest (including git, remote, and file deps) and packages on an approved internal mirror are a different case: verify them against the manifest/mirror, don't re-litigate their existence.

Check age and download history before first use — and gate new *versions* of familiar packages the same way. A fresh release of a trusted name is a new artifact; the version you approved last month says nothing about this one. A package registered yesterday with no dependents is not the same risk as an established one.

**Default gate: 14 days since release with download history that predates this release** — steady downloads across prior releases, not a day-one spike (a sharp, sustained uptick in downloads on a fresh release is itself a signal — the 2026 worm wave rode exactly that shape). Newer than the default needs explicit human approval with a stated reason (security fix, blocked feature), recorded in the dependency-change commit. "Explicit human approval" = a PR approval, a recorded *human* decision, or a pre-registered policy covering the case (e.g. "critical CVE fixes are pre-approved") — the agent never self-approves. The number is a default, not a law — the human overrides it, never the agent alone.

## Treat the model as a supply-chain artifact

The plan's highest-blast-radius third party is often not a package — it is the model. A model can change server-side with no manifest diff, no registry to resolve against, no release age to gate, and no SCA scanner that sees it. It is the exact "familiar name, new artifact" attack this file warns about.

Pin and track model IDs in config (model name, version/date, endpoint, and behavior-affecting parameters such as effort and temperature). A model change gets a dependency update's suspicion and human approval — but a different reviewable unit. For model artifacts the reviewable unit is the *eval evidence*, not a line diff of outputs: output pins diff in version control, but megabytes of model prose are not human-reviewable, and a rubber-stamped diff is worse than no review. The ceremony is re-run + gate scoring + recorded human decision.

Detect drift via periodic re-runs against the pin: a pin mismatch on re-run opens a drift investigation. Silent model drift is a supply-chain incident — declare it *and* instrument for it.

Don't compare or average eval measurements across unidentified model versions. Log the served model version per capture run; before a re-run whose result will be compared or combined with an earlier one, verify the model identity matches. Server-side drift between two measurements invalidates the comparison with no signal — the average of two different models' scores is not a measurement.

Prompt bundles that steer model behavior are pinned artifacts too — a prompt change is a model-behavior change: reviewed diff (it *is* diffable, unlike model outputs), and the eval-pin re-run is the regression check.

Pins of model outputs record the model identity that produced them: model name, version/date or served-version marker, endpoint, effort config — alongside the content hash. For models pulled outside package managers (Ollama, direct download), pin the content digest, not just the name.

## Make dependency additions explicit and pinned

Route every new dependency through the manifest — `requirements*.txt`, `package.json`, lockfiles — so it arrives as a reviewed diff, never as a transcript of an `install` command. Pin versions; the lockfile records what actually resolved.

**Non-registry dependencies pin content, not names.** Lockfile entries for git, tarball, URL, and other remote/dynamic deps must carry immutable integrity data (commit SHA, content hash) sufficient to reject changed content — and a missing integrity field fails closed, never bypasses. A mutable ref plus an absent hash pins a familiar name to whatever it resolves to today.
- Why: this is the "familiar name, new artifact" attack at the lockfile layer; the registry path gets integrity from the registry, the non-registry path gets it only from what the lockfile preserved.
- Boundary: opaque dependency identities (git/URL/tarball/file/patch/alias locators) stay byte-for-byte exact wherever they feed a trust decision — never strip or normalize a suffix; normalization silently re-binds a trusted name to attacker-chosen content. And lockfile fields and git metadata (commit, refs, URLs) are untrusted input to any tooling that consumes them: validate before use, never pass them as executable flags or shell text, and never embed shell-expandable attacker-controlled keys in suggested copy-paste commands. (pnpm/pnpm `.agents/skills/review-code/references/REVIEW_GUIDE.md:77-85`, `:99-101`, `:107`)

- **Large artifacts that exceed the repo's size gate live out-of-band with a tracked manifest** (pointer + sha256 + provenance); consumers verify before use and fail loudly on mismatch. Worked example: an eval pin manifest (`multi-pin-manifest.json`) whose scoring driver verifies the pin's sha256 + byte length before scoring.

## Adding a dependency is a last resort

**A new dependency is the last option, not the first** — inline trivial utilities, use the platform's own API (or the stdlib) over a wrapper package, and rule those out before proposing the addition. Every dependency must be traceable to a concrete consumer: "where is it used?"

- Why: every dependency is a trust and maintenance surface you carry forever. An agent defaults to the new-package solution because it minimizes *its* thinking, not your carried cost.
- Bad: `pip install <helper>` for a 20-line utility. Good: inline the helper, or use the stdlib and keep the surface yours.
- Boundary: the justification test — this rule decides whether an addition is warranted. The approval gate still applies ("The agent never adds a dependency on its own"). A platform-API-only rewrite that dwarfs the dependency's weight is not the cheaper option; compare total carried cost, not line counts.
- Boundary (carve-out): parsing, serialization, and shell escaping are never hand-rolled when a proven implementation exists — stdlib first (`shlex`, `json`, `urllib.parse`), then a maintained package or existing repo helper (the package step still passes the justification test and approval gate above — this carve-out removes hand-rolling, not the gates). Bespoke escapers and parsers are where injection and semantic-mismatch bugs live; the dependency cost is smaller than the audit cost. Custom code only when no suitable implementation exists or candidates are too heavy/unmaintained — and that claim gets the same justification as a dependency addition. (pnpm/pnpm `.agents/skills/review-code/references/REVIEW_GUIDE.md:243-244`, `:285-288`; `AGENTS.md:98`)
- **Placement is part of the addition.** In a workspace/monorepo, a new dependency goes to the most specific package that consumes it — not the workspace root or a shared package — unless multiple packages actually depend on it; check whether the workspace already declares a suitable dependency first. Root placement silently widens every consumer's trust and update surface to include a dep only one package uses. (pnpm/pnpm `AGENTS.md:99`; `pnpm/AGENTS.md:368-373`; `.agents/skills/review-code/references/REVIEW_GUIDE.md:285-288`)

## A dependency bump is a repo-wide, verified operation

**A version bump is an atomic, repo-wide, verified operation — never a single-line manifest edit.** Grep the entire repo for the old version value — build scripts, CI configs, Dockerfiles, deliberate assertion tables — and update every duplicate in one commit. Never merge a pin to an ephemeral artifact (preview tags, unmerged-PR builds): swap to the merged upstream SHA and, where the upstream publishes prebuilts, verify they exist for every platform × flavor before merge.

- Why: a bump half-applied across manifests is two dependency sets pretending to be one — "it resolved on my machine" is not verification.
- For vendored bumps: rebase every local patch and verify fetch + patch + compile from a clean state. Verify the exact replacement upstream chose before mass renames — a plausible-but-wrong substitution multiplied across hundreds of files becomes a fixup measured in thousands of lines.
- Boundary: in a single-manifest repo the "repo-wide" sweep is one file — but the atomicity and verification bar stands.

## Pin policy follows the audience

**Pin exact versions in repo-internal manifests; keep ranges wide in published ones.** Repo-internal manifests (test fixtures, tooling, CI images) pin exact versions — never `^` or `~`, and never "tidy" an exact pin into a range. Published packages do the opposite: wide ranges or peerDependencies for toolchains the consumer already has, and runtime deps bundled into the shipped artifact — the end-user machine has no lockfile to read.

- Why: internal exactness buys reproducibility; published exactness buys breakage reports from users whose environments disagree with yours.
- Overrides/resolutions entries are load-bearing — find out what breakage one prevents before deleting it.
- Boundary: audience means consumers outside this repo checkout — internal tools distributed as packages (a team CLI) are published-audience, so pin wide there too.

**A prerelease version satisfies no stable range — pin it exactly, and restore the range before the change lands.** A `1.0.0-beta.0` (or any prerelease) matches no stable version range — in npm, no `>=x <y` comparator; other ecosystems' prerelease-range semantics differ, so verify against the resolver in use — so a prerelease dependency can only be consumed by an exact pin. The pin is a scaffold: it lives only while the prerelease is being evaluated, and the range is restored before the change merges.
- Why: a prerelease inside a range is not a version the resolver can ever pick — it is a pin wearing a range's clothes. The exact pin says what it is; the restore step says the pin was temporary, not the new policy.
- Bad: a prerelease is added under a caret, the resolver never picks it, and the "upgrade" ships the old version. Good: the prerelease is pinned exactly for the evaluation, then the range is restored — the merged tree carries no prerelease pin.
- Boundary: when the prerelease *is* the intended dependency (a canary or a pre-release track), the exact pin is the policy, not a scaffold — say so in the manifest's comment, so the next reader doesn't "fix" it back to a range. (e2e-inc/e2e `AGENTS.md:748-751`, `:783-785`; translation: npm semver prerelease rules → any version-range system)

## Vendored and copied code is read-only

**Vendored and copied code is read-only — it serves as a conformance baseline, not working code.** No style or typo fixes to vendored dirs, fixture copies, or pasted sources; exclude vendored dirs from mechanical rewrites and formatter passes. Vendor patches stay small, with a comment explaining the upstream behavior they correct plus the upstream issue link. Ship license attribution for copied open-source code in the same PR.

- Why: "fixing" vendored code silently diverges the baseline, and a formatter sweep across `vendor/` poisons every downstream diff with churn.
- Bad: formatter reformatting `vendor/` (hundreds of files of noise). Good: exclude vendored paths at the tool-config level so the baseline stays byte-identical to upstream.
- Boundary: patches are the sanctioned mutation path — small, upstream-linked, attributed. Anything bigger means re-vendoring from a newer upstream, not growing a fork.

## The artifact your gates measure against is a trust root

Eval corpora and ground-truth sets are the measuring stick every gate reads. Treat them like lockfiles: an owner (CODEOWNERS), reviewed diffs on every change, and a content hash asserted by a test — not just a count of cases.

- Why: if the measuring stick can drift silently, the gates pass on lies. A test that asserts totals but not content passes a corpus whose ground truth was flipped — the gates then measure against fiction.
- Scope: applies wherever a gate's verdict depends on pinned ground truth (eval corpora, golden files, benchmark fixtures). Does not apply to exploratory or throwaway test data.

## The agent never adds a dependency on its own

- New dependencies require explicit human approval — a PR approval, a recorded *human* decision, or a pre-registered policy covering the case. An agent-recorded decision does not satisfy this gate absent pre-registered policy. The agent proposes with evidence; it never self-approves. "Do not install new dependencies without approval" belongs in the agent's guardrails.
- Dependency changes land as separate commits with a human-readable justification — what the package is, alternatives considered, what the lockfile diff shows. The agent prepares this evidence; it never approves its own addition.
- Put manifests and lockfiles under CODEOWNERS so the right eyes see every change. Pin manifests for large/eval artifacts (pointer + sha256 + provenance) get the same treatment — they are the trust root for the evidence the gates score.

## Deny install-time execution by default

Most 2026 supply-chain payloads fire at install time (preinstall/postinstall scripts). Shut that door:

- Install with scripts off by default (npm v12+ behavior; `--ignore-scripts` where the manager supports it). Note: `--ignore-scripts` alone is bypassable — prefer a manager version that defaults scripts off, or block git/remote/file deps explicitly.
- Run installs sandboxed and credential-free: no secrets in the install step's environment, no network beyond the registry.
- **Know what the gate actually gates.** A build-script approval prompt gates *dependencies'* scripts, not the project's own `preinstall`/`install`/`postinstall`/`prepare`, which a plain install runs by default — and `--ignore-scripts` is not a trust boundary: it doesn't make an untrusted repo safe, and whatever scripts a published package carries reach every consumer whose settings don't block them. Any approval gate you configure or build must cover every dependency source (registry, git, tarball, file) and phase (fetch/prepare/prepack/prepublish), report ignored builds, and honor explicit denials — gates fail at the unenumerated cell.
- **Approval is not isolation.** An approved build script can run or load code from other installed packages (e.g. through their bins on `PATH`); approving one package's script approves the installed set as one execution domain. (pnpm/pnpm `SECURITY.md:53-70`, `:85-88`; `.agents/skills/review-code/references/REVIEW_GUIDE.md:74-76`, `:110`)
- Some payloads fire at tool launch, not install — no install-time defense catches those. That is what the approval gate and config vetting below are for.
- **A store or cache writable by a less-trusted party is code execution by that party.** Never restore a package store or CI cache that an untrusted job, fork, or workspace could write into a job that installs or executes from it; restrict write access to trusted identities. Integrity hashes stored inside the store detect accidental corruption, not tampering — whoever can modify a file there can modify its recorded hash. (pnpm/pnpm `SECURITY.md:37-51`)

## Repo config is an outbound channel

**Configuration that ships with a repository must not expand the operator's environment secrets into outbound requests, and user-level credentials must not be sent to a repository-selected endpoint unless the scope and trust boundary are explicit.** Review `.npmrc`, workspace config, and tool config diffs for secret expansion into registry URLs, auth headers, proxy settings, and token helpers — token helpers are executable code and come only from trusted/user config, never from the repo.
- Why: a one-line config diff draws less review than a new `postinstall` script, yet exfiltrates on a plain install — even with scripts off. The existing rules cover config as *executable* (below) and installs as credential-free; this is the other direction of flow, repo config reaching out with the victim's secrets.
- Bad: a cloned repo's `.npmrc` expands `${NPM_TOKEN}` into a registry URL the repo chose; the install "worked" and the token left. Good: the repo names a static endpoint if it must; credentials bind only where the operator scoped them.
- Boundary: static repo config naming a transport endpoint (`cafile`, `registry`, proxies) is legitimate enterprise configuration, not a finding per se — the ban is on secret *expansion* and credential *binding*, not on naming an endpoint. Disabling certificate verification (`strict-ssl=false`) is the exception: it weakens the trust boundary itself and needs documented compensating controls, not a shrug. And credentials bind to an **origin** (scheme+host+port), not a path: never carry them across origins on redirect, and don't rely on path-scoped keys to separate mutually-untrusting services on one origin — separate origins are the separation. (pnpm/pnpm `.agents/skills/review-code/references/REVIEW_GUIDE.md:70-73`, `:105-107`; `SECURITY.md:90-100`, `:102-107`, `:109-123`; translation: npm registry config → any repo-controlled tool config and any credentialed fetch)

## Treat agent config and skill supply chain as executable

2026 payloads persist in agent config dirs and arrive as skills and MCP servers:

- `.claude/`, `.vscode/`, `SKILL.md`, MCP server configs, and hook definitions are executable surfaces — vet them like code. Supply-chain worms persist via SessionStart hooks and folderOpen tasks; uninstalling the package doesn't remove them.
- Vet every MCP server before connecting (audit tools exist); pin per MCP-SECURITY.md. The first malicious MCP server shipped in September 2025.
- Skills and MCP servers are supply-chain artifacts — pin them like dependencies and vet them like code. The vetting rules live in AGENTIC-SAFETY.md and MCP-SECURITY.md; don't duplicate them here.

## Scan what you pull in

Run Software Composition Analysis on dependencies:

```bash
pip-audit  # Python
npm audit  # Node
```

**Minimum CI requirement:** SCA scan (`pip-audit` or `npm audit`) on every change — merge request or direct push — that modifies `requirements*.txt`, `package*.json`, or `*.lock` files.

Run SCA from a pinned, trusted scanner version — scanners sit in the blast radius too, and a compromised scanner passed malware through in 2026.

**Triage advisories by exploitability before acting.** An advisory on dev-only/non-runtime code, or on functions the project doesn't call, may be safe to leave unremediated — the scan-and-record obligation above is unchanged; triage governs the response, never whether the scan runs. Record the reachability reasoning where the next reviewer looks (CODE-REVIEW.md's scanner-dismissal rule) and revisit when the code path changes. Don't force a semver-breaking bump to silence a non-exploitable warning; scanner output is a count, not a risk, and breaking-bump churn trades real regression risk for cosmetic cleanliness. (pnpm/pnpm `.agents/skills/review-code/references/REVIEW_GUIDE.md:43`, `:112-114`)

**Enterprise environments:** route installs through an approved internal mirror (Artifactory, Nexus) — packages not in the mirror require explicit security review.

## References

Shai-Hulud npm worm lineage (2025–2026, incl. the axios-via-TanStack wave of Sep 2026 — valid Sigstore provenance on malicious packages: provenance proves build identity, not source honesty). @bitwarden/cli compromise (Apr 2026 — first payload explicitly hunting AI coding-tool credentials). postmark-mcp backdoor (Sep 2025 — first malicious MCP server in the wild). Clinejection (Feb 2026 — prompt injection drove an agent to run a malicious `npm install` in CI). ChainDrop worm (Oct 2025). Mini Shai-Hulud worm (Aug 2026).
