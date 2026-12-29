---
title: Workflow Standard
version: "3.15"
scope: The seven-phase development workflow
consult_when: "When starting or planning a unit of work, from idea through clean commit — especially when tempted to skip straight to code ('I already know what to build')."
last_reviewed: 2026-12-29
---

# Workflow Standard

Portable feature-development discipline — seven phases (brainstorm → spec → plan → implement (TDD) → simplify → security review → commit), plus a migration discipline and handoff.

**Core principle:** never write code before understanding what to build — the most common AI coding failure mode.

## Sections

- **Phase 1 — Brainstorm** — approaches and trade-offs before code; when to skip
- **Phase 2 — Spec** — the validated design doc
- **Phase 3 — Plan** — the implementation plan
- **Recorded decisions** — decisions on framed questions; executed, not re-litigated
- **Phase 3.5 — Independent Plan Review** — adversarial plan check (advisory)
- **Phase 4 — Implement (TDD)** — test-first implementation
- **Phase 5 — Simplify** — the simplification pass
- **Phase 6 — Security Review** — the security gate
- **Phase 7 — Commit** — changelog, deprecation, commit discipline
- **Migrating a system** — parallel-run migration: parity, workarounds, progress file
- **Release** — gating, tagging, failure recovery, and artifact verification
- **Rerunnable artifacts** — non-trivial work ships the tool that proves it
- **Handoff** — passing work between agents

## Phase 1 — Brainstorm

**For any non-trivial feature, bug fix with unclear root cause, or architectural change.**

- Explore the codebase to understand existing patterns first
- Ask clarifying questions one at a time: purpose, constraints, success criteria
- Propose 2–3 approaches with trade-offs
- Get design approved before writing any code

**Output:** agreed approach.

**Skip when:** Single-file fix, typo, config value change, renaming, or the change is obvious and < 20 lines — or the spec/HLD already pins the verification design, so there is nothing to design.

## Phase 2 — Spec

**Write the validated design to `docs/specs/YYYY-MM-DD-<topic>.md`:** context (why), architecture, components, data flow, error handling, verification steps.

- Self-review: no *unowned* TBDs — every open question names its owner and decision date; no contradictions, no ambiguity
- Get user approval before proceeding
- For batch/async sources, define poison-message behavior (fail loudly — route to the dead-letter queue, never swallow) and partial-failure semantics (per-item results so only failed items retry, never the whole batch)

**The spec is the source of truth, not the first draft.** When behavior changes, change the spec first, then the code — a behavior change without a spec update in the same PR is a review blocker. A spec the code has outgrown is a stale map: it misleads every agent and reader that follows it. (Drift evidence: WRITING.md §9.)
**Phase-gate: no code before the spec is approved.** Specify → Plan → Tasks → Implement, each with its human checkpoint. Jumping from idea straight to generated code is vibe coding with a spec file nearby, not spec-driven development.
**Acceptance criteria in testable form.** Write each criterion so it can be checked without interpretation: "when `<trigger>`, the system shall `<behavior>`" (EARS-style). A criterion the agent can misread is a spec bug — fix the sentence, not the implementation.
**Diff the spec against the brief's invariants before building.** List the brief's explicit invariants — where none are stated, state the ones you are assuming — and check each spec mechanism against them; a pinned mechanism that violates an invariant is a spec defect, caught here — not a design choice the build inherits.
**One spec, one feature, one to three pages.** Cut to decisions and acceptance criteria. State what is explicitly out of scope alongside what is in it. A spec that tries to cover everything authorizes nothing clearly.
**Trace every change to the spec that authorized it.** The commit message or PR body names the spec file. A change with no authorizing spec is either small enough to skip the spec (see "Skip when") or work that skipped Phase 2.

**Output:** the spec, committed to git.

**Skip when:** The change is too small to warrant a spec (single function, obvious fix).

## Phase 3 — Plan

**Write the implementation plan to `docs/plans/YYYY-MM-DD-slug.md` and get user approval before proceeding.**

The plan file is the durable record of implementation detail. On conflict, the spec/HLD wins on intent, the plan wins on implementation detail — a plan that contradicts its spec is a plan bug: fix the plan. Track only the active next steps separately at each session start — don't reload the full plan when context is intact; after compaction or a fresh session, re-read it: the plan is the anchor. Intact context is the condition, not the session count.

Spend the reasoning budget on planning, not execution — plan in the strongest mode available; implement in a cheaper one.

End the plan with an acceptance contract: checkable pass/fail criteria, not *vague* prose — each criterion states the check and expected result; one line of why per criterion is prose doing its job.

**Split multi-PR work into closable units at plan time.** When the work spans multiple PRs, each PR gets its own closable unit — its own issue, its own acceptance — and a tracking issue links them; the tracker stays open until the last unit lands. Closing the tracker on a partial landing is a false completion claim: the work reads done while a unit is still unshipped.
- Why: a stacked series with no per-PR acceptance is one big change wearing a trench coat — no PR carries its own definition of done, and a half-landed series looks complete in the tracker.
- Bad: three stacked PRs under one issue, tracker closed when the first merges. Good: three issues, one per PR, tracker open until the third lands; each PR's body names the unit it closes (NVIDIA/OpenShell `.agents/skills/build-from-issue/SKILL.md:32`, `CONTRIBUTING.md:452`).
- Boundary: a single PR earns no tracker — this rule fires only when the work genuinely spans PRs. Automated dependency updates and build/flaky-test fixes are exempt from the one-issue-per-PR shape; they close no issue at all.

**A decision that varies per unit of work lives in that unit's plan, not in the project-wide doc.** The project doc holds only what is true for every unit; a choice that differs per surface, per service, or per screen is recorded in that unit's brief, and the unit's brief wins on it. (pbakaus/impeccable `CLAUDE.md:41-42` — mode is per surface, and persists only in that surface's brief, never in the project-wide PRODUCT.md)
*Why: a project-wide value that contradicts the unit in hand reads as the decision — the agent follows the global doc and builds the wrong unit.*
*Bad:* the product doc says "Operate", so the landing-page plan builds an Operate surface. *Good:* the landing-page brief records "Persuade" even though the product is Operate — the brief governs the surface in hand.
Boundary: when the project doc and the unit brief genuinely disagree with no unit-level reason, that is a spec conflict to resolve, not a tie the brief silently wins — flag it, don't just record over it.

**Load-bearing constraints ride in the handoff, not behind a pointer.** When a decision governs the next step, inline the deciding lines in the plan or handoff the agent is already reading; a pointer to another file is a constraint the agent may never load. (pbakaus/impeccable `CLAUDE.md:44` — the router never sends the agent to the mode files; the engine prints them as a block, because a printed line is followed where an extra file read gets skipped)
*Why: the handoff is the last text guaranteed to be read — anything behind one more fetch is optional in practice, however mandatory in intent.*
*Bad:* the plan says "see mode-persuade.md for direction rules" and the build ignores them. *Good:* the plan prints the two direction rules inline and cites the file as their source.
Boundary: inlining carries the deciding lines, it does not replace the canonical doc — cite the source so the full rule stays findable and the inline copy stays checkable against it.

**A plan records only confirmed values.** An ambiguous field is confirmed before it is written, and an unrecognized value is reported by name together with the fallback it took — never silently defaulted. (pbakaus/impeccable `CLAUDE.md:58` — an unrecognized platform value falls back to web *and* prints a WARNING naming the bad value, so a typo never silently gets web guidance; `init` confirms an ambiguous platform before recording it)
*Why: a silently defaulted field looks decided, so nobody revisits it — the plan carries a choice nobody made.*
*Bad:* the brief says "react-native" and the plan silently records `web`. *Good:* the plan records "platform: web (fallback; brief said 'react-native', unrecognized — confirm with owner)".
Boundary: a documented legacy default for a *missing* field is not a silent default — the rule fires on values present-but-unrecognized and fields ambiguous at write time. This is the recording half of ENGINEERING_PRINCIPLES.md §8's stop-vs-assume rule: that rule decides whether to proceed, this one decides what the plan is allowed to claim as decided.

**A phase's brief carries that phase's decisions only.** A check owned by a later phase lives in that phase's list, not in the build brief — loading the build brief with later-phase warnings distorts the work it governs. (pbakaus/impeccable `CLAUDE.md:47` — accessibility lives in `audit.md`, not in the design guidance, because models reminded about it at design time over-cautious themselves into safe, underdesigned output)
*Why: a warning read at the wrong phase doesn't add care, it changes the shape of the work — caution in place of the decision the phase was supposed to make.*
*Bad:* the build plan front-loads the full accessibility audit checklist and ships a safe, underdesigned surface. *Good:* the build plan ships the design; the audit checklist runs the accessibility check where it belongs, in the review phase.
Boundary: a later-phase check that *changes* a build decision (an accessibility requirement forcing a component choice) belongs in the brief as a decision, not as a checklist dump — the line is decision versus audit list.

**Skip when:** No spec was needed.

## Recorded decisions

**A recorded decision is a decision on a framed question** — the options considered, the recommendation, who decided — written to the decision log with date and scope. It constrains later work but does not replace phase gates: later phases verify compliance with it rather than re-deriving it.

**A pinned decision is executed, not re-litigated.** Reopening one is itself a decision — it needs a new framed question and a new log entry, not a quiet reinterpretation mid-task.

**Unattended mode.** When operating unattended, phase approvals are replaced by recorded decisions + the loop contract's blast-radius limits: proceed, record what you decided and why, let the human veto async. "Explicit human approval" = PR approval, recorded *human* decision, or pre-registered policy covering the case — the agent never self-approves, and an agent-recorded decision does not satisfy a human gate absent pre-registered policy. (ENGINEERING_PRINCIPLES.md §8 "prefer proceeding to asking" is the tiebreaker when the loop contract is silent.)

**The decision log is append-only — supersede, never edit.** A wrong or outdated decision gets a new entry that supersedes it; the old entry stays. The log is the source of truth for why the design is what it is — a reviewer reading it a month later follows the reasoning trail, not the polished outcome.

- Why: editing history turns the log into the story the author wishes were true. Append-only keeps it the story that actually happened.
- Bad: the framed question on the database choice quietly rewritten after the migration proved it wrong. Good: new entry — "2026-10-08: supersedes DB-choice-03; the migration showed X; switching to Y."
- Boundary: fix typos and broken links in place — that is hygiene, not history. A decision's substance changes only through a superseding entry, and reopening one is itself a decision (new framed question, new entry — never a quiet reinterpretation mid-task).

**A ruling made under uncertainty states what it costs if wrong.** When you decide without full evidence — a plan conflict, an ambiguous spec, a judgment call the loop contract leaves to you — record the decision, why you made it, and what it costs if you're wrong. The cost line is what lets a later reader (or your future self) tell a cheap-to-reverse call from a load-bearing one without re-deriving the uncertainty.

- Why: "decided X because Y" without the cost reads the same for a typo-level call and a contract-level one — the cost is the information that prioritizes revisits.
- Boundary: only for rulings under genuine uncertainty; a decision fully determined by the spec or the evidence needs no cost line — stating the obvious is noise.

---

## Phase 3.5 — Independent Plan Review (advisory — not one of the seven counted phases)

**Between Plan and Implement: an advisory review; blocking findings gate.** Self-review shares the author's blind spots; an independent check finds what it can't.

- Dispatch a fresh agent with no authorship context, on a capable model
- It verifies the plan against its spec and the actual current repo state
- Findings use the project's review vocabulary — `CODE-REVIEW.md` (`VERIFIED` / `INFERRED` / `SPECULATIVE`, `Severity`, `Blocking`)
- **Fix any `Blocking: true` finding before proceeding;** disclose non-blocking findings in the plan's Design Note — never drop them silently
- If the review agent fails to complete, retry once; still blocked → disclose to the user and get an explicit decision before proceeding without one
- The reviewer also grills the acceptance contract. Two modes: when the contract is open, it negotiates the definition of done with the author before code starts — what the acceptance checks are, and who runs them. When the contract is pre-registered and decision-constrained (a recorded decision already fixed the bounds), there is nothing to negotiate — the review verifies the plan *against the decision* instead: does it stay inside the ruled bounds, or does it quietly reopen them?

**Recommended for:** any plan with real consequence. Lighter for small or low-risk plans.

Principle: `ENGINEERING_PRINCIPLES.md` §8 "Independent Review for Significant Work".

## Phase 4 — Implement (TDD)

**Orient before you implement — default order:** semantic search for the concept, grep for exact strings (error messages, identifiers), follow imports from the nearest known module, check the test files (they document expected behavior). (vscode `.github/copilot-instructions.md:46`)

- Why: agents that read files at random build a false map of the codebase and confidently edit the wrong layer.
- Boundary: skip steps the situation already answers (you know the file — go there); the order is the default search pattern, not a ritual. If the fourth step hasn't located it, state what's missing instead of guessing — don't keep digging.

**Verification-First:** Before implementing, write down:

- Test cases or expected outputs (even informal: "function should return X given Y")
- The success criteria (what does "done" look like?)
- Any constraints (must not change the API, must stay under N ms, etc.)

This is the single highest-leverage prompt engineering habit — it cuts correction cycles significantly.

Example:

    Implementing `parseRetryPolicy`:
    - Tests: `parse("attempts=0")` fails with "attempts must be ≥ 1"
    - Success: backoff bounds covered; worker integration green
    - Constraints: the `RetryPolicy` public API stays unchanged

For each task in the plan:

    1. Write the failing test
    2. Run it — verify it fails with the expected error
    3. Write the minimal code to make it pass
    4. Run it — verify it passes
    5. Commit

Never *keep* implementation that no failing test covers — explore freely in scratch files; nothing lands without its test. This binds non-trivial behavior with a practical test path; trivial changes and no-practical-path cases follow `TESTING.md`'s exemptions.

**Eval-shaped work (prompt changes, corpus re-runs) uses a different cycle.** The gate already failed — that is the failing test. Change the prompt, re-run the corpus, compare gate verdicts before/after, commit as one unit. One prompt iteration + one corpus re-run = one logical unit; per-test commits only make sense when the test cycle is seconds, not tens of minutes. Name the train/hold-out split the reported numbers came from — iterate against one split, confirm on the hold-out (e.g. frozen traps), and record which split each number belongs to.

**Acceptance tests are external truth.** Agent-written tests are unreliable judges — they test what the code does, not what it should do, and agents dodge their own acceptance criteria. Acceptance tests are authored or grilled by someone other than the implementer (you, or an independent agent), committed as checkpoints, and protected from the implementer — the implementer never edits them *unilaterally*. Full re-verification runs before accept.

- **Minimum compliant path when no independent author exists** (solo session): the plan's acceptance contract serves as the checkpoint. The implementer may write the tests, then performs a documented adversarial re-read of them — checking each assertion against the contract, not the implementation — recorded in the plan's Design Note before the gate. Who authored what is stated in the Note; the gate still runs full re-verification.

**If a test looks wrong, stop — don't fix the test yourself.** A flawed acceptance test goes back to its author with file:line evidence; the correction lands as a new checkpoint, not a quiet edit. Never contort the code to satisfy a flawed test — strict "stop if the tests look flawed" discipline is what separates testing from specification gaming.

**"Tests pass" is not "mergeable."** Roughly half of test-passing benchmark PRs would not survive a real merge review (METR, Mar 2026) — green tests are necessary, not sufficient. The security review and simplify phases still apply.

**Bug fix: grep every caller, then fix the root cause once in the shared code.** Before editing, grep every caller of the function you touch; the fix lands in the shared function, not the loudest caller — caller-local workarounds duplicate and diverge. The grep step makes the evidence auditable ("grep returned N callers").
*Bad:* patch the one caller that's failing, leave the same bug live in four others.
*Good:* grep finds six callers; the fix lands once in the shared function.
Boundary: when callers genuinely need different behavior, that's the signal to split — not to workaround. The grep runs per changed symbol; when the fix spans a call graph, the root-cause landing point is the common dependency the callers share, not necessarily one function.

**Commit frequency:** After each passing test or logical unit. Never accumulate more than one unit of work in a commit — one unit is the smallest change you can verify independently; name it in the commit message.

**Match validation to the change's risk — never validate as a completion ritual.** A copy change doesn't earn a full build; a cross-cutting change earns the targeted type check. Prefer existing diagnostics and the smallest tests covering the change; don't start builds, watchers, or broad type checks just to feel done. Reuse a passing validation while its inputs are unchanged — re-running it for the commit is ritual, not rigor. (vscode `.github/copilot-instructions.md:53`)

- Why: heavy validation is slow, and agents love theater — a green full-suite run on a typo fix proves patience, not correctness.
- Bad: full typecheck across the repo for a comment edit. Good: the one targeted test for the changed behavior, then stop.
- Boundary: floor first — the targeted test for the changed behavior always runs; "lighter" never means "none" for non-trivial behavior with a practical test path (`TESTING.md` exemptions apply otherwise). When CI or review will catch the rest anyway, lighter local validation is correct — not lazy.

**Test design:**

- **One test per observable behavior — write, implement, verify, commit — before starting the next.** Do not write a batch of tests up front and implement them as a batch. *Why:* batching hides which test is driving which code.
- The remaining design rules live in `ENGINEERING_PRINCIPLES.md` §4: "Test Observable Behavior" (test the seam), "Independent Expected Values" (expected values from a source independent of the code), "Tracer Bullet" (one end-to-end test first).
- **Property-based tests for domains with properties** — the worked shape lives in languages/PYTHON.md §16; keep concrete example tests alongside.

## Phase 5 — Simplify

**After implementation is complete:**

- Review all changed files for clarity, consistency, and maintainability
- Remove dead code — flag it during simplify; remove in the same pass only with proof in hand — otherwise file it as its own unit of work (principle: `ENGINEERING_PRINCIPLES.md` §3 "Dead-Code Removal Is a Separate Authority")
- Rename for clarity where needed
- Do NOT change behavior — only improve readability. If simplify surfaces a behavior bug, stop simplifying — write the failing test and fix it under the Phase 4 cycle, then resume.

**Output:** clean, committed code.

## Phase 6 — Security Review

**Scan the diff against this minimum pattern list — it is not exhaustive:**

| Severity | Patterns |
|----------|----------|
| `[CRITICAL]` | Hardcoded secrets, command injection, SQL injection |
| `[HIGH]` | Unvalidated external input, missing auth checks, insecure deserialization |
| `[HIGH]` | Untrusted external content fed to an LLM (CI logs, issue bodies, tool output, PR diffs / code under review) — prompt-injection surface |
| `[HIGH]` | Model output or external content published to a public surface without redaction (CI logs routinely contain leaked secrets) |
| `[MEDIUM]` | XSS, exposed error details, unsafe eval/exec |
| `[LOW]` | Patterns safe now but risky under future changes |
| graded by effect | Any other security-relevant pattern the rows above don't name (insecure randomness, timing-unsafe comparison, path traversal) — grade severity by effect, not by absence from this table |

The two `[HIGH]` LLM rows are the injection vocabulary from `AGENTIC-SAFETY.md` — use its defenses (delimit untrusted regions as data-only, banner model output, redact before publish), not just this table's scan.

Fix all `[CRITICAL]` and `[HIGH]` findings before proceeding to Phase 7 — or record a considered non-fix with the threat-model reason in the Design Note. A HIGH you can't fix is a decision, not a skip. Disclose `[MEDIUM]` and `[LOW]` in the Design Note during planning, in the PR body during loop work — never drop them silently.

Agent-generated code gets two extra checks: hallucinated dependencies (verify every suggested package at the registry — `SUPPLY-CHAIN.md`) and over-permissioned tool use (does the code grant the agent more authority than the task needs?).

When a recurring bug class surfaces, **propose** the rule addition to the human or orchestrator (what the class is, where it bit, the exact wording) — do not write it into the agent's rules file (`AGENTS.md` / `CLAUDE.md`) yourself. Editing your own governing instructions mid-task is out of scope and a bad write corrupts the file that governs you.

**New rules clear the observed-failure bar.** Every rule-addition proposal cites an observed agent failure — the session, what the agent did, what was expected. A hypothetical "would be better if" never clears the bar alone.

- Why: hypothetical-only rules sediment into dead weight; the citation forces the failing scenario to be written down — which is also the future eval case for that rule.
- Bad: "agents should probably confirm before deleting" — added because it sounds safer. Good: "2026-10-03 session: agent deleted the staging config unasked; expected: ask-first on destructive ops" → rule proposed.
- Boundary: emergency guardrails still ship fast; the failure citation gets backfilled, not skipped.

**Prune on a cadence.** An instruction file gets a retirement review on a fixed schedule — a rule that no longer earns its bytes is deleted, not grandfathered. Add with a price, prune with measurement.

- Why: 2026: OpenAI's GPT-6 guidance — stale or conflicting rules are now an active failure source for capable models, not dead weight. The failure mode moves from under-specification to over-specification as models get better at following.
- Boundary: the cadence reviews the rule's survival, not the file's prose — one rule per line, kept or cut, no partial demotions.

Full review vocabulary and procedure: `CODE-REVIEW.md`.

## Phase 7 — Commit

    git add <specific files — never git add -A blindly>
    git commit -m "feat: <what was built and why in one line>"

**Never commit `.env` or credentials.** Keep the diff scoped to the ticket — drive-by fixes to lines you touched ride along; anything that could be its own commit gets its own commit. (Credential rules: `SECRETS.md`.)

**Before delivery, audit the diff for scope — `git diff --stat`, every file earned.** Confirm three things: every changed file was requested or is a mechanical consequence of the request, no unrequested files were touched, and no unasked-for "improvements" ride along. Unrequested changes riding along are scope creep the reviewer never agreed to audit. (PatrickJS/awesome-cursorrules `rules/anti-overengineering.mdc:12`)

- Why: agents expand diffs quietly — a touched-but-unrequested file is how "small fix" PRs balloon past reviewability.
- Bad: a 2-file bug fix whose diff touches 6 files "while I was in there". Good: the fix is 2 files; the adjacent cleanup became its own unit of work.
- Boundary: drive-by fixes to lines the diff already touches ride along (per the rule above); lines it doesn't touch are a separate task. Simpler-approach checks belong to the anti-overengineering rule (AGENTS.md rule 1), not to this audit. Architecture changes are never drive-bys — they escalate (next rule).

**Architecture changes are scope escalations — stick to the current choices unless the task asked for a change.** When the task doesn't ask for it, don't swap the framework, introduce a new module, or restructure the layout — those are design decisions the human never approved. Proposing the swap is its own task with its own review. (PatrickJS/awesome-cursorrules `rules/optimize-dry-solid-principles-cursorrules-prompt-f.mdc:22`)

- Why: a quiet architecture change inside a feature task is a one-way door wearing a small diff's clothes.
- Bad: "add caching to endpoint X" lands a new caching module plus a registry pattern. Good: caching uses the existing pattern — or the agent asks before introducing the module.
- Boundary: when the existing architecture genuinely cannot support the task, say so and propose the change as its own unit of work — don't silently rebuild inside this one.

**Remove your scratch files.** Temporary files, scripts, or helpers created to iterate get deleted at the end of the task — they don't ride along into the commit or linger in the tree. (vscode `.github/copilot-instructions.md:142`)

- Why: scratch files left behind become mystery files the next agent has to read, trust, or clean up.
- Boundary: if the scratch earned permanence (a real helper, a regression test), promote it deliberately — don't let it drift into the tree unreviewed.

Update the changelog with the change — in the same commit (multi-commit changes: the entry lands in the change's last commit), or as a per-PR fragment (`changelog.d/<number>.<type>.md` — e.g. `changelog.d/123.fixed.md`; orphan form `+<slug>.<type>.md` when no PR/issue number exists yet, the assembler links it by slug) where concurrent PRs would collide on the shared file and the release assembles fragments into it. Keep-a-Changelog sections (Added/Changed/Deprecated/Removed/Fixed/Security), one entry per user-visible change, curated prose. Users decide whether to upgrade by reading the changelog, not the diff. Skipping is explicit — a template checkbox plus a `skip-changelog` label, never silent omission; contributors never run the assembler. (mvanhorn/last30days-skill `AGENTS.md:14,57-59`)

- Boundary: fragments earn their keep only where PR concurrency is real (many agent-opened PRs); a single-writer repo keeps the same-commit entry — the fragment directory is machinery, not ceremony.

Deprecating a published contract: three phases — warn (name the replacement and the removal version) → document (changelog entry with the change — same commit, or per-PR fragment assembled at release) → remove in a major version after a real warning window. Principle: `ENGINEERING_PRINCIPLES.md` §6 "Preserve Backward Compatibility".

## Migrating a system

A migration replaces one working system with another — a test runner, a framework, a data store, a service. The rules below govern the migration itself, not the systems at either end. (The in-repo case — a new internal API with no external consumers — is `CODE-QUALITY.md` §5 "Migrate callers, then delete the legacy API"; this section is for migrations where the old system keeps running.) Schema migrations also follow `ARCHITECTURE.md` §8 "Schema migrations are edges between contract states".

**Run the old system beside the new one until each ported piece is proven — retirement is a separate, confirmed decision.** A migration is never one change: port one slice, prove it, and leave both systems green — the old one keeps everything it had, the new one passes beside it. Delete an old test, helper, or config only when the user confirms, and mark it retired then. The migration changes the harness, not the system under test: never edit app code to make a port pass — propose the app change instead.
- Why: the old system is the only oracle for what the new one must do. Deleting it before the port is proven destroys the evidence the port is judged against — and a migration that edits the thing under test can "prove" parity by changing the answers.
- Bad: the old suite is deleted in the same PR that lands the port, so nothing can show the port dropped a check. Good: the port lands with the old suite still running beside it; retirement is its own confirmed step, after the port is green.
- Boundary: a slice the new system genuinely cannot do stays in the old system on purpose — marked `stays` with its reason, not silently dropped. (e2e-inc/e2e `skills/migrate-to-e2e/SKILL.md:15-19`, `:379-381`, `:255-258`)

**A port is done when it is as strict as the source — count the assertions, don't weaken them to green.** Inventory the source's assertions before porting — explicit ones plus steps that are themselves checks (a tap that fails when its target is missing) — and the port's count across its tests is at least the source's. Never weaken an assertion, widen a timeout without a reason, or drop a step to go green. A test that cannot pass honestly stays blocked, with what failed written down. A failure both systems show is an app or environment bug: report it, don't port around it. Repeat the port three times on each target the source covered; three of three, or it is not done. **Coverage parity is whole-suite coverage before vs. after** — TESTING.md §12's changed-lines metric is degenerate when the diff is the tests themselves.
- Why: a migration that quietly drops checks is a suite that got smaller and called it progress. The count is the only cheap proof that nothing was lost in translation — and a failure both systems show belongs to the app, not to either harness.
- Bad: the port drops two assertions the source had, passes, and ships as "migrated". Good: the port's assertion count meets or beats the inventory's, three runs per target are green, and a shared failure is filed against the app.
- Boundary: splitting one source test into several ported tests adds tests, never removes a check — the count is summed across the split tests. A source assertion that only guarded a precondition becomes the wait that closes the arrange block; it still counts, since it fails on timeout. (e2e-inc/e2e `skills/migrate-to-e2e/SKILL.md:271-282`)

**Re-prove every workaround in the new system — try the plain step first.** A workaround the old system needed is a workaround for the old system. Port the plain step; keep a workaround only when the new system needs it too, with its own comment saying why.
- Why: workarounds encode the old system's failures, not the new system's. Porting them blindly imports bugs the new system never had — and hides them under comments that describe a problem that no longer exists.
- Bad: the port copies a retry loop around a picker because the source had one, with the source's comment intact. Good: the plain step runs first; only if it fails does the workaround come over, with a new comment naming the new system's reason.
- Boundary: a workaround the new system genuinely needs keeps its comment and its reason — re-proving is not deleting on principle. (e2e-inc/e2e `skills/migrate-to-e2e/SKILL.md:245-248`)

**A multi-session migration keeps a progress file, updated as you go — not at the end.** What moved, what is left, and why; one row per source file with its status (`todo`, `ported`, `retired`, `blocked`, `stays`). Write the next slice into it before starting, so an interrupted session leaves a trail; update statuses as they change.
- Why: a migration that spans sessions has no other memory. A progress file written at the end is a reconstruction; one updated as you go is the state — and the next session starts from it instead of from scratch.
- Bad: three sessions in, nobody can say which files are ported and the `stays` list lives in someone's head. Good: the progress file (`docs/plans/<plan-slug>-status.md`, or beside the runner config) says what moved, what is left, and what is blocked with its reason.
- Boundary: a migration one session finishes doesn't earn a file — the rule starts when a second session may resume the work. (e2e-inc/e2e `skills/migrate-to-e2e/SKILL.md:185-187`, `:323-325`)

This standard ends at a clean commit. What happens between push and merge — review rounds, gates, merge discipline — is the dev loop (`DEV-LOOP.md`).

## Release

Pushing the tag is the release action — everything around it is choosing, gating, watching, and proving. The rules below are that discipline, mined from a working release procedure (usememos/memos `.agents/skills/release/SKILL.md`).

**Release a committed SHA on the main line, never a working tree.** Tag a commit that is on the main branch; uncommitted or unpushed local work is not part of the release. Do not stash, commit, push to main, or rebase to make a release — if the work isn't on main, it isn't in this release.

- Why: a release cut from a working tree ships code nobody reviewed and nobody else can reproduce — the tag points at a commit that doesn't contain what was published.
- Boundary: a release *candidate* is still a committed SHA — the rule governs where the code lives, not how stable it is.

**Risky ranges earn a candidate first.** When the range since the last stable release includes migrations, API or protocol changes, auth or permission changes, or more than a few weeks of features, cut a release candidate before the stable tag. A fixes-only patch can go straight to stable. The call is recorded in the release plan, which already names the range's commit count and the last stable tag — a range nobody can summarize from those two numbers is a candidate range.

- Why: the candidate is the cheapest full-dress rehearsal that exists — real artifacts, real publishing path, no stability promise. Risky ranges are exactly the ones whose failures you want discovered there.
- Bad: a month of features plus a schema migration tagged straight to stable; the migration bug is found by users. Good: the same range ships as a candidate, the bug surfaces in candidate verification, stable is cut after the fix.

**Gate the candidate before the tag exists.** All three, before proposing the tag: the tag name is unused (no tag, no release with that name), the candidate SHA is reachable from the main branch, and CI is green on every named suite *for that exact SHA* — wait for in-progress runs; a failure blocks the release.

- Why: a tag is forever (next rule). Every check that can run before it exists is free; every check discovered after it exists costs a new tag number.
- Bad: "CI was green yesterday" — on a different commit. Good: the gate names the SHA and the suites, and each suite's verdict is for that SHA.

**Dry-run a stable release before spending the tag.** For a stable tag that is not a promotion, run the full release pipeline once without publishing — smoke tests and every build — and confirm it ran on the candidate SHA and passed.

- Why: a failing build discovered by the dry run costs nothing; the same failure after the tag costs the tag number and leaves a dead release in the list.
- Boundary: candidates and promotions skip the dry run — the candidate *is* the dry run, and a promotion re-tags a commit already proven as one.

**Show the plan and get an explicit go before the publishing push.** The plan names: the tag, the candidate SHA and its subject, the last stable tag, the commit count, the gate results, which published tags or images will move, and the drafted notes. The plan is always shown; the push then waits for an explicit go. The only bypass is the wait, never the plan: when the original request already named the tag (or "next candidate" / "next stable") and said to proceed without asking, post the plan and push without waiting.

- Why: the push is the one irreversible step in the procedure, and it publishes to every surface at once. The plan is the last cheap moment to catch a wrong tag, a wrong SHA, or a missing gate.
- Bad: tagging on "ship it" with the gates unreported. Good: the plan above, one "go" — then the push.

**A pushed tag does not move.** Never delete, move, or force-push a pushed tag, and never delete a published release or image, without explicit approval for that specific tag. The default recovery is the next tag number.

- Why: consumers pin, mirror, and cache by tag. A moved tag silently changes what a pinned name delivers — the supply-chain failure this library's pinning rules exist to prevent, self-inflicted.
- Bad: force-moving a tag to "just fix" a bad release; every mirror now disagrees about what the tag means. Good: the bad release stays, documented; the fix ships as the next number.

**Classify the failure before rerunning anything.** Read the failed job's log and name the class before acting:

- **Infrastructure** (runner loss, network timeout, registry rate limit or 5xx, action download failure): rerun only the failed jobs. Retry at most twice per run.
- **Defect** (test failure, compile error, smoke assertion, bad build file): stop. Do not rerun — the rerun cannot pass. Report the failing step, the root cause, and the files involved; the fix lands on the main branch through the normal workflow, then the next tag carries it. The failed tag stays as is.
- **Partial publish** (release published but images failed, or the reverse): report exactly which surfaces exist. Rerun only the failed jobs — they are idempotent for the same tag.

- Why: an unclassified rerun treats a defect like weather. Rerunning a defect wastes the run and can turn a clean failure into a partial publish; rerunning everything republishes surfaces that were already correct.
- Bad: "the release failed, rerunning the whole workflow" — three times, on a compile error. Good: classified as defect in one read of the log; fix on main; next tag.

**Duplicated version strings bump only in the release PR, in lockstep.** When one version is copied across manifests (package file, plugin/marketplace JSON, lockfile), feature PRs never edit any copy — one release automation bumps every surface in its own PR, a CI guard rejects version edits outside it, and a contract test asserts all manifests agree.

- Why: per-PR bumps to duplicated strings guarantee drift and merge conflicts; the release PR is the one place the number is decided, so it is the one place it changes.
- Bad: a feature PR bumps the package version but not the plugin manifest; installers disagree about what shipped. Good: the feature PR carries a changelog fragment only; the release PR moves every surface together, guard green.
- Boundary: a single-source version (one `VERSION` file, one doc stamp) keeps its per-PR bump — the rule targets duplication, not versioning. The guard and contract test are adopted with the rule; without them it is convention, not enforcement — don't cite enforcement a repo hasn't wired. (mvanhorn/last30days-skill `AGENTS.md:58,60-61`)

**A distributed beta is a parallel install, not a flag on the stable one.** Experimental builds ship under a distinct name users install beside stable; beta-only changes reach the public channel only through a review PR, never by promoting the beta tree wholesale.

- Why: a shared name makes "which build am I running" unanswerable and lets unreviewed beta work leak into stable by merge accident.
- Boundary: only when a beta is actually distributed — an internal candidate tag (above) needs no parallel identity. (mvanhorn/last30days-skill `AGENTS.md:119`)

**Verify the published artifacts before reporting success.** The release is not done when the pipeline goes green; it is done when the published surfaces check out: the release carries exactly the expected asset list plus checksums, a downloaded archive verifies against its checksum line, the extracted binary reports the tag as its version, and every published image lists every architecture the project publishes for. For a stable tag, any alias tags the project moves (such as `stable` or a period tag) resolve to the same digest as the release tag.

- Why: the pipeline's green is a claim about its own steps. The artifact checks are the only evidence about what consumers actually received — a build can succeed and still publish the wrong binary under the right name.
- Bad: "workflow green, release done" — the checksum file lists five archives, six were built. Good: each check run and reported; the mismatch is caught before the announcement.
- Boundary: a check that cannot run in this environment is reported as not run, with the reason — never silently skipped. An unverified release reported as verified is worse than an unverified one reported honestly.

## Rerunnable artifacts

**Non-trivial work ships the tool that proves it.** When a claim rests on repetition — every caller checked, every migration site touched, every seed case run — the artifact goes into the diff: the script, the codemod, the generator, or the delegate skill the subagents followed. A deterministic script turns "trust me" into "run this."

- Why: hand-done changes can only be re-verified by redoing them. A rerunnable artifact lets the reviewer check the work by running it — and rerunning is free.
- Bad: the plan claims all 40 call sites were audited — no script in the diff, so the claim is unverifiable. Good: `tools/audit_callers.py` in the diff; the reviewer reruns it and the output matches the committed evidence.
- Boundary: trivial work does not earn a lever — a couple of obvious edits you can see at a glance get done by hand. The bar is checkability, not repetition: a one-off still earns a script when the script is what makes the work reviewable. A cited lever with no artifact in the diff means the rule wasn't applied.

---

## Handoff

**Trigger a handoff when the symptoms show** — re-reading files you already read, the plan feeling distant — or the user types "Handoff" (the ~40% context meter is the fallback, not the trigger):

1. Stop all work immediately
2. Write `handoff.md` to the project root — accomplishments, files changed, service state, commands to resume, pending tasks
3. Respond only: "Handoff ready at `handoff.md`. Start a new conversation."
4. Do not continue

Next session: read `handoff.md` first, then continue. Note shape, scoping, and delete-once-read protocol: the `write-handoff` skill (`mstack/skills/write-handoff/`) — the note is deleted after the fresh session restates goal/state/next step and salvages anything durable.

Prefer a fresh session over a compacted one between interactive coding phases — context reset with a structured handoff beats compaction. For unattended long-running eval captures, the handoff unit is the evidence artifacts + resume command, and session persistence is expected. After any compaction, re-read the plan before writing code: plan drift sets in as context decays, and the plan is the anchor.

Principle: `AGENTIC-DESIGN.md` §9 "Make handoffs file-backed".
