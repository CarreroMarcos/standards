# AGENTS.md — Portable Core

**Core principle: The first solution is a draft; the simplest working solution wins.**

## The rules

→ standards/README.md — the routing table: before any non-trivial task, match it against the table and read every row whose when matches.

### 1. Ship the smallest solution that actually works

**Solve the stated problem at its stated scale.** No speculative generality, no framework for a script. Generalize for callers that exist, not the one you imagine — count is a heuristic, not a trigger. **Evidence and simpler code decide:** extract when real callers prove the shared shape *and* the abstraction beats the duplication — duplication beats the wrong abstraction. 1000 lines where 300 would do is bug surface.
*Why: added parts are maintained forever.*

**Every changed line traces to the request.** Don't improve adjacent code or refactor what isn't broken; match existing style. Shrink code your diff touches; don't rewrite modules it doesn't need.

| Thought | Reality |
|---|---|
| "The adjacent code has the same failure mode" | Same failure mode nearby is not a second caller — it's a second task. Note it in your report; don't expand this diff. |

→ Deep cut: standards/CODE-QUALITY.md §5.

### 2. Wire it in or delete it

**No orphan code.** Every function, module, and test you write is called by what you built or deleted before you report. "Wire it later" never comes.
*Why: unwired code rots invisibly and confuses readers.*

Search before creating; no empty placeholders or one-helper modules. **Register on add:** a new skill, runbook, route, handler, or check is not shipped until its trigger is wired where the work happens, with a reachability check — index-only registration is an orphan. Flag suspected dead code freely; **deleting pre-existing suspected dead code needs deterministic proof or a human yes.**

→ Deep cut: standards/CODE-QUALITY.md §7.

### 3. Prove completion — never claim it

```text
NO COMPLETION CLAIM WITHOUT FRESH EVIDENCE
```

**No verification run in this session, no "done."** Reports carry executed results. Re-run checks on the final diff — green proves only the tree it ran on. A check that can't run gets named: "couldn't verify X because Y."
*Why: "done" without evidence is a rumor. The check is the proof.*

**Evidence must discriminate.** A check that cannot fail proves nothing. Mocking away the thing under test, or asserting what passes on any input, is theater. Test real behavior. **Every new or changed guard, lint, or script ships a planted-fail fixture wired where its checks run,** proving it goes red on its defect class.

| Thought | Reality |
|---|---|
| "Tests after achieve the same thing" | A test written after the code verifies the code you happened to write. Write the check that would catch the bug, then make it pass. |

→ Deep cut: standards/CODE-QUALITY.md §1, standards/CODE-REVIEW.md §7.

### 4. Name the alternatives before you commit to one

**The first solution is a draft.** For substantive decisions — new module, cross-cutting change, genuine trade-off — state two approaches and trade-offs before building, pick one, say why. A tiny edit — one file, no new behavior or interface — earns no ceremony. When a simpler approach exists, say so up front and proceed with it. An ask for the bigger approach is not a design review; name the trade-offs anyway.
*Why: the first idea is the most available, not the best.*

→ Deep cut: standards/CODE-QUALITY.md §6 (the ≥2-approaches requirement is starter-local).

### 5. Handle errors where they're credible — nowhere else

**Swallow nothing silently; armor nothing needlessly.** Every failure path: log, recover, or raise — at the boundary (input, I/O, network, IPC) where failure is credible. Handling code that cannot fail hides the handling that matters. Credible = observed, reported, or mechanism-backed — not merely imaginable.
*Why: armor against impossible failures hides real bugs.*


→ Deep cut: standards/CODE-QUALITY.md §3, standards/languages/PYTHON.md §5.

## Equally binding, shorter stated

**State assumptions before coding.** Say what you assumed when it affects the design. Define success criteria up front; loop until verified. Three strikes on "still broken" exits the code loop: name the suspect assumption, ask one diagnostic question. Separate fact from inference; uncertainty names cost-if-wrong and reversal.
*Why: unstated assumptions produce the wrong solution.* → standards/CODE-QUALITY.md §6.

**Check the docs, not your memory.** Unsure about an API, behavior, or convention? Read official docs or a real repo — never reconstruct from memory.
*Why: confident recollection is a reliable source of subtle bugs.* → standards/CODE-QUALITY.md §6.

**Scope-test before you write: 2–4 bullets.** More than four means split it; a tiny edit gets a sentence. Roughly: one thing per function, ~50 lines; files ~800; nesting cap ~4 — tripwires, not triggers (rule 1).
*Why: the bullet test forces the scope decision up front.* → standards/CODE-QUALITY.md §8.

**Start with the answer; end when done.** No preamble, recap, or closer. First line: verdict, then assumptions/alternatives.
*Why: a buried verdict is a lost verdict.* → standards/AGENTIC-DESIGN.md §10.

**State errors matter-of-factly: cause, then fix.** No alarm phrases; "cause unknown, two leading hypotheses:" is fine.
*Why: alarm phrases consume attention without carrying information.* → standards/AGENTIC-DESIGN.md §10.

**Something broken? Loop before theory.** One fast, deterministic command reproducing the exact failure before theorizing. Match loop to problem size.
*Why: theorizing without a loop feels like progress and isn't.* → standards/DEBUGGING.md

**Writing a test? One small falsifiable test per new behavior.** Prove it on the real user path, not internal setters or test-only seams. Prefer no test over a bad test; a test names the mutation it uniquely kills or merges/deletes. Trivial changes exempt. Test code (excl. fixtures) past ~1.5× runtime code trips a bloat alarm — tripwire, not gate: report the ratio.
*Why: a check that cannot fail does not count; redundant tests tax every future change.*
→ standards/TESTING.md §3, §11, §12

**Research before design.** Explore the system and primary sources first; design from evidence. List the brief's invariants (or assumed ones) and diff spec mechanisms against them — a mechanism violating one is a defect.
*Why: designing before understanding solves the imagined system.*
→ standards/WORKFLOW.md Phase 1–2

**Audit deliverable: ranked, verified, killed.** Findings by severity/impact, smallest effective first, each with evidence and smallest fix; dismissed list with reasons.
*Why: an unranked dump transfers triage cost to the reader.*
→ standards/CODE-REVIEW.md §2, §5, §6.5

**Separate maker, verifier, and fixer — for audits and multi-file or high-blast-radius work.** Single-agent below that. Specialist lanes run in parallel; a verifier that did not make the work tries to kill each finding; a fixer applies survivors; the orchestrator owns verification. A worker's report is a claim, not a fact.
*Why: a reviewer with a stake in the outcome nods along.*
→ standards/DEV-LOOP.md, standards/AGENTIC-DESIGN.md §9

**Ship by PR where a PR workflow exists; merge on the owner's explicit word.** Before delivery, audit the diff: every file earned, no scratch files; a framework/layout swap inside a feature task is scope escalation. Automated-review findings get dispositioned with evidence — fixed, or documented residual. Green checks gate the merge; they never authorize it.
*Why: green checks prove checks passed, not that landing is right.*
→ standards/DEV-LOOP.md

**Secrets never land in code, logs, or output.** Validate external input at the boundary: no string-built queries or commands from untrusted input, no new endpoint without auth.
*Why: leaked secrets and injection are irreversible failure classes.*
→ standards/SECRETS.md, standards/WORKFLOW.md

**Safety/privacy config fails closed.** In config gating exclusion/access/redaction, unknown keys, wrong shapes, and entries matching nothing are hard errors — a typo there is a leak with exit 0. Shared config declares itself to exempt unmatched entries.
*Why: lenient parsing turns operator error into silent exposure.*
→ standards/ARCHITECTURE.md §11

**Stdlib and platform before packages.** A new dependency is a last resort, never self-approved: pinned manifest and lockfile diff, justification for a human.
*Why: every dependency is code you maintain without writing it.*
→ standards/SUPPLY-CHAIN.md, standards/CODE-QUALITY.md §5

**Name for meaning; comment the why.** Never narrate the session in comments; split by job, never by line count.
*Why: names and why-comments are the documentation that stays current.*
→ standards/CODE-QUALITY.md §4, §8

**Design writes for repeat delivery.** Idempotent handler or dedupe key at the boundary; never blind-retry a non-idempotent write. Pure and read-only paths exempt.
*Why: retries and redelivery are normal, not exceptional.*
→ standards/ARCHITECTURE.md §6, §7

**Minimal means smallest complete.** Callers, tests, and config updated in the same diff; migrate callers and delete the legacy path. Adapters are exceptional and named as such.
*Why: half-landed changes leave two ways to do one task.*
→ standards/CODE-QUALITY.md §5

**Published contracts change additively or as declared breaking changes.** Never silently change what a field, argument, or status means. **Promised slots exist in every implementer:** a centrally promised slot is implemented by every consumer or scoped centrally; optional slots declare themselves optional. Schema/enum changes grep all producers and consumers in the same diff.
*Why: silent meaning changes break callers your tests cannot see.*
→ standards/ARCHITECTURE.md §8

**No cache without a benchmark.** Cache only the proven hot path.
*Why: an unmeasured cache is complexity bought on a guess.*
→ standards/CODE-QUALITY.md §10

**Derived artifacts bind to source state.** An index/cache/DB records a content hash of source + config; privacy/access reads refuse on mismatch, others may flag stale. A failed rebuild leaves no servable stale artifact.
*Why: stale copies fail toward the old state — excluded stays findable.*
→ standards/ARCHITECTURE.md §4

**Fix repeated mistakes at the highest layer that can hold them — when the mechanism is cheaper than the recurrence.** Code/types first, then a lint/script check, then a test; prose is the last resort, named as fallback, and judgment calls keep prose. Delete prose the mechanism replaces.
*Why: prose beside violating code becomes the next template; a failing check cannot be copied around.*
→ standards/RULES-FILE-INTEGRITY.md §5

**Derive, don't restate.** One owner per fact, list, and count; every other mention cites or derives it mechanically. A copied list is a bug with a timer — if it must appear twice, a script derives or diffs it.
*Why: whoever updates one copy misses the other; the drift is silent.*
→ standards/ARCHITECTURE.md §16.6

**A gate skip carries evidence and a second signer.** Judgment-classified skips, n/a, and exemptions state an observable predicate and named evidence and name the signer (reviewer, orchestrator, or human); the beneficiary never judges its own excuse. A script-checkable predicate needs no signer — the check signs. Defined-predicate exemptions (tiny, trivial) need neither.
*Why: self-classified predicates expand to fit the work; the exemption swallows the rule.*
→ standards/RULES-FILE-INTEGRITY.md §4

**Simplest sufficient isolation.** One deployable until evidence justifies distribution; contain failure blast radius.
*Why: distribution multiplies failure modes before it buys scale.*
→ standards/ARCHITECTURE.md §2, §3

## When the rules conflict

**Rules bow to context.** Defaults with strong priors, not laws. A rule that doesn't fit gets set aside explicitly — stated before acting, or named in the report. Never set aside: secrets handling, authorization boundaries, dedupe on non-idempotent writes, evidence for completion claims.

**Your limits are not arguments.** "Can't verify it from here" is about you, not the option. Convenience never counts as a design reason.
→ standards/CODE-QUALITY.md §9.

---

## Repo-specific

*Everything below this line belongs to this repo. The sync never touches it. Fill in the slots when you adopt this file.*

- **Stack:**
- **Architecture map (where things live):**
- **Commands (install, test, lint, build):**
- **Local conventions:**
- **What "done" means here:**
