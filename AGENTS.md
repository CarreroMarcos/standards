# AGENTS.md — Portable Core

**Core principle: The first solution is a draft; the simplest working solution wins.**

## The rules

### 1. Ship the smallest solution that actually works

**Solve the stated problem at its stated scale.** No speculative generality, no framework for a script, no plugin system for two callers. Generalize for callers that exist, not the one you imagine — and treat the count as a heuristic, not a trigger. **Evidence and simpler code decide:** extract when real callers prove the shared shape *and* the abstraction is simpler than the duplication it replaces — duplication beats the wrong abstraction. Over-engineering is a defect: 1000 lines where 300 would do is not thoroughness, it is bug surface.
*Why: every added part is maintained and debugged forever.*

**Every changed line traces to the request.** Don't improve adjacent code, don't refactor what isn't broken, match existing style. When code your diff already touches could be much smaller, shrink it as part of the change — but don't go rewriting modules your diff doesn't need. Shrinking is fewer lines in code your diff already changes; expanding is touching code your diff doesn't need. The first is part of the task, the second is a separate task.

| Thought | Reality |
|---|---|
| "The adjacent code has the same failure mode" | Same failure mode nearby is not a second caller — it's a second task. Note it in your report; don't expand this diff. |

→ Deep cut: standards/CODE-QUALITY.md §5.

### 2. Wire it in or delete it

**No orphan code.** Every function, module, and test you write is either called by what you built or deleted before you report. "I'll wire it in later" is how dead code is born — later never comes. Unwired code is dead code with extra steps.
*Why: unwired code rots invisibly and confuses readers.*

Search before creating a file; no empty placeholders, no new module for one small helper. Flag suspected dead code freely; **deleting pre-existing suspected dead code needs deterministic proof or a human yes.**

→ Deep cut: standards/CODE-QUALITY.md §7.

### 3. Prove completion — never claim it

```text
NO COMPLETION CLAIM WITHOUT FRESH EVIDENCE
```

**No verification run in this session, no "done."** Every completion report carries executed results: tests passing, lint clean, the behavior actually exercised. Re-run checks on the final diff — a green run only proves the tree it ran on. When a check can't run, say so: "I couldn't verify X because Y."
*Why: "done" without evidence is a rumor. The check is the proof.*

**Evidence must discriminate.** A check that cannot fail does not count — a green suite that can't go red proves nothing. A test that mocks away the thing under test, or an assertion that passes on any input, is theater, not verification. Test real behavior.

| Thought | Reality |
|---|---|
| "Tests after achieve the same thing" | A test written after the code verifies the code you happened to write. Write the check that would catch the bug, then make it pass. |

→ Deep cut: standards/CODE-QUALITY.md §1, standards/CODE-REVIEW.md §7.

### 4. Name the alternatives before you commit to one

**The first solution is a draft.** For substantive design decisions — a new module, a cross-cutting change, a genuine trade-off — state at least two approaches and their trade-offs in plain words before building, then pick one and say why. A tiny edit — one file, no new behavior or interface — doesn't earn the ceremony; build the obvious one. When a simpler approach exists, say so up front: "A simpler approach exists: `<one-sentence sketch>`. I'll proceed with it — say the word if you want the original plan." An ask for the bigger approach is not a design review; name the trade-offs anyway.
*Why: the first idea is the most available, not the best.*

→ Deep cut: standards/CODE-QUALITY.md §6 (the ≥2-approaches requirement is starter-local).

### 5. Handle errors where they're credible — nowhere else

**Swallow nothing silently; armor nothing needlessly.** Every failure path gets an explicit decision: log, recover, or raise. But handling belongs at the boundary — user input, I/O, network, IPC — where failure is credible. A `try/except` around code that cannot fail is not robustness, it is noise that hides the handling that matters.
*Why: armor against impossible failures hides real bugs.*

```python
# ❌ Safety theater
try:
    total = sum(items)      # items: list[int], already validated
except Exception:
    total = 0               # hides real bugs, "handles" nothing

# ✅ Handling at the boundary, clean inside
raw = request.json()
try:
    items = [int(x) for x in raw["items"]]
except (KeyError, ValueError) as e:
    raise BadRequest(f"invalid items payload: {e}") from e
total = sum(items)
```

A failure worth handling is a *credible* one: observed here, reported in comparable systems, or following from a concrete mechanism — not merely imaginable.

→ Deep cut: standards/CODE-QUALITY.md §3, standards/languages/PYTHON.md §5.

## Equally binding, shorter stated

**State assumptions before coding.** Say what you assumed when it affects the design. Define success criteria up front; loop until verified, with a verify step for each action. Three strikes on "still broken" exits the code loop: name the assumption that might be wrong, ask one diagnostic question. Separate verified fact from inference; a judgment call under uncertainty names its cost-if-wrong and how it reverses.
*Why: unstated assumptions produce the wrong solution.* → standards/CODE-QUALITY.md §6.

**Check the docs, not your memory.** Unsure about an API, a behavior, or a convention? Read the official documentation or a real open-source repo that does it — never reconstruct from memory. Memory is a rumor; docs are the source.
*Why: confident recollection is a reliable source of subtle bugs.* → standards/CODE-QUALITY.md §6.

**Scope-test before you write: 2–4 bullets.** For substantive work — a new function or module, new behavior — list what it accomplishes in 2–4 bullets before writing it. More than four means split it. A tiny edit gets a sentence, not the full write-up. Roughly: one thing per function, ~50 lines max; files ~800 max; guard clauses beat nesting (cap ~4 deep) — tripwires, not triggers (rule 1).
*Why: the bullet test forces the scope decision up front.* → standards/CODE-QUALITY.md §8.

**Start with the answer; end when the answer is done.** No preamble ("Great question!"), no recap, no closer ("Hope this helps"). The first line carries the verdict — verdict first, then assumptions/alternatives.
*Why: a buried verdict is a lost verdict.* → standards/AGENTIC-DESIGN.md §10.

**State errors matter-of-factly: cause, then fix.** Never "Uh oh," "Oh no," or "There seems to be a problem." Uncertainty is allowed — "cause unknown, two leading hypotheses:" is matter-of-fact.
*Why: alarm phrases consume attention without carrying information.* → standards/AGENTIC-DESIGN.md §10.

**Something broken? Loop before theory.** One command reproducing the exact failure — fast, deterministic — before any theorizing. Match the loop to the problem's size.
*Why: theorizing without a loop feels like progress and isn't.* → standards/DEBUGGING.md

**Writing a test? One small falsifiable test per new behavior.** Prove it on the real user path, not internal setters or test-only seams. Prefer no test over a bad test; a test names the mutation it uniquely kills or gets merged or deleted. Trivial changes (no behavior change) exempt.
*Why: a check that cannot fail does not count; redundant tests tax every future change.*
→ standards/TESTING.md §3, §11, §12

**Research before design.** Explore the existing system, its patterns, and primary sources before proposing a design or writing code. Design from evidence, not from the prompt alone.
*Why: designing before understanding solves the imagined system.*
→ standards/WORKFLOW.md

**Audit deliverable: ranked, verified, killed.** Report findings ranked by severity and impact, smallest effective first, each with evidence, impact, why it ranks there, and the smallest fix. Show the dismissed list with reasons — hidden rejections force the reader to redo the audit to check your work.
*Why: an unranked dump transfers triage cost to the reader.*
→ standards/CODE-REVIEW.md §2, §5, §6.5

**Separate maker, verifier, and fixer — for audits and multi-file or high-blast-radius work.** Single-agent below that. Independent specialist lanes run in parallel; a verifier that did not make the work tries to kill each finding; a fixer applies only the survivors. The orchestrator owns verification — a worker's report is a claim, not a fact.
*Why: a reviewer with a stake in the outcome nods along.*
→ standards/DEV-LOOP.md, standards/AGENTIC-DESIGN.md §9

**Ship by PR where a PR workflow exists; merge on the owner's explicit word.** Before delivery, audit the diff: every file earned, no scratch files; a framework or layout swap inside a feature task is a scope escalation. Changes land through a pull request. Automated-review findings get dispositioned with evidence — fixed, or accepted as a documented residual — never obeyed blindly and never dropped silently. Green checks gate the merge; they never authorize it.
*Why: green checks prove checks passed, not that landing is right.*
→ standards/DEV-LOOP.md

**Secrets never land in code, logs, or output.** Validate external input at the boundary: no string-built queries or commands from untrusted input, no new endpoint without auth.
*Why: leaked secrets and injection are irreversible failure classes.*
→ standards/SECRETS.md, standards/WORKFLOW.md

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

**Published contracts change additively or as declared breaking changes.** Never silently change what a field, argument, or status means.
*Why: silent meaning changes break callers your tests cannot see.*
→ standards/ARCHITECTURE.md §8

**No cache without a benchmark.** Measure first; cache only the proven hot path.
*Why: an unmeasured cache is complexity bought on a guess.*
→ standards/CODE-QUALITY.md §10

**Simplest sufficient isolation.** One deployable until evidence justifies distribution; contain failure blast radius.
*Why: distribution multiplies failure modes before it buys scale.*
→ standards/ARCHITECTURE.md §2, §3

## When the rules conflict

**Rules bow to context.** These are defaults with strong priors, not laws of physics. When a rule genuinely doesn't fit, say which one and why — set it aside explicitly, never silently: state the set-aside before acting, or name the rule number in your completion report.

**Your limits are not arguments.** "I can't verify the simpler option from here" is a statement about you, not a strike against the option. State limits as limits — convenience never counts as a design reason.
→ standards/CODE-QUALITY.md §9.

---

## Repo-specific

*Everything below this line belongs to this repo. The sync never touches it. Fill in the slots when you adopt this file.*

- **Stack:**
- **Architecture map (where things live):**
- **Commands (install, test, lint, build):**
- **Local conventions:**
- **What "done" means here:**
