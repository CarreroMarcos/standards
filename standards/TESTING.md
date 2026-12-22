---
title: Testing Discipline
version: "1.11"
scope: "Test creation for agents: what to measure, seam agreement, when tests are required, anti-cheating, cost placement, suppression guards, mocking design, test shape, red-first discipline, dead-test detection, suite redundancy, verification runs, evaluating agents"
consult_when: "When writing tests and tempted to test everything or nothing — 'do I need a test for this?', 'what should I mock?', 'is this test actually proving anything?' — or when a suite is slow, flaky, or green-but-meaningless."
last_reviewed: 2026-12-22
---

# Testing Discipline

**Core principle: a test is a falsifiable claim about behavior.** If it cannot fail when the behavior breaks, it is not a test — it is a green badge. Every rule here serves that claim: measure what you can move, agree what you're covering, require tests where risk lives, and never let the suite become theater.

## Already covered elsewhere

This file owns test *creation discipline*. The philosophy, procedures, and gates live where they belong — read them, don't re-derive them:

- **Testing philosophy** (observable behavior, I/O hoisting, fakes over mocks, property-based testing, DAMP, independent expected values) → ENGINEERING_PRINCIPLES.md §4
- **The TDD loop** (one test per observable behavior — write, implement, verify, commit) → WORKFLOW.md Phase 4
- **Evidence integrity at review gates** (break the guard, rank checks by circularity) → CODE-REVIEW.md §7
- **Python test mechanics** (mock-at-boundaries list, DI, 0/1/2 guard contract) → languages/PYTHON.md §16 (guard contract: §12)
- **Prove completion — never claim it; wire it in or delete it** → AGENTS.md rules 2–3

## 1. Measure what you can move

**Cover the changed lines, not the project.** Gate on the coverage of the lines the change touched — computed by intersecting the suite's existing coverage output with `git diff`. Never run the suite a second time just to produce the metric.
*Why: project coverage is an inherited number the agent cannot move — gating on it produces a permanently red build (then a team that learns to ignore red builds) or drive-by tests on untouched code. Changed-lines coverage is actionable per diff, and single-run mechanics keep the check cheap enough to survive.*
*Boundary: the intersection mechanics are stack-specific (lcov + git diff, coverage.py + diff-cover) — this rule defines the metric and the single-run constraint; each repo's CI defines the gate. Until a gate exists, the check is manual at task end. Adopting repos record their gate (tool + threshold) or "manual" in their own conventions — an unrecorded gate is an unenforced one.*

**Ratchet, don't aspirate.** When the codebase fails the target number today, record today's value with a "must not fall" direction and gate on *that*. Never set a bar the codebase fails on day one.
*Why: an unreachable bar trains everyone to ignore red builds — the gate decays into decoration while still looking enforced, which is worse than no gate.*

| Thought | Reality |
|---|---|
| "Let's require 80% coverage everywhere" | Set 80% on a codebase at 62% and you get a red build forever, then a team that ignores red. Record 62%, refuse to fall. |
| "Coverage dipped 2% on this diff, but the diff is fine" | Then the ratchet caught exactly what it's for — either the tests are missing or the number needs a recorded reason. |

## 2. Agree the seams before writing

**Write down the seams under test and confirm them before writing any test.** No test at an unconfirmed seam. Each seam gets a one-line note: what it catches, what it misses.
*Why: test effort is finite — the catches/misses note makes the coverage gap explicit and auditable instead of silently assumed. "We have tests" becomes "we tested X and knowingly skipped Y."*

## 3. When new logic needs a test

**New non-trivial logic leaves one small test.** Any new branch, loop, parser, money or security logic, data write, bug fix, or whole new script/app gets one small test — or an assert-based self-check for throwaway code. Trivial changes are explicitly exempt: no test theater.
*Why: the parenthesized trigger list is mechanically checkable — "did I write a branch?" needs no risk judgment — and the explicit exemption is what stops the rule from generating test theater.*
*Boundary: code explicitly marked throwaway gets no test suite at all — tests are polish the prototype's purpose (learning fast) doesn't need. It must still run; it need not be verified.*
*Scope limit: that exemption covers* writing *tests only.*
*Separately: a diagnostic that cannot run is still "could not verify," never a pass (→ DEBUGGING.md §8).*

## 4. One good test beats coverage

**For risky logic, one test that demonstrably fails when the logic breaks beats any coverage percentage.** A review flags risky logic whose only evidence is "covered."
*Why: coverage rewards executing code; this rewards discrimination. It is the review-side enforcement of "a check that cannot fail does not count," aimed at exactly what coverage hides.*

```text
❌ Risky branch "covered" by a test that passes whatever the branch does.

✅ One test with the branch forced both ways — green on the right path,
   red on the wrong one. Watched it fail before trusting it.
```

## 5. Place checks by cost

**Sub-second checks live in the edit loop; ~90s checks at task end; minutes-long checks in CI.** Anything expensive — mutation testing, whole-repo scans — gets diff-scoped or moved out of the fast loop. Never leave an expensive check to be switched off.
*Why: a check that stalls the loop gets switched off, and a gate people switched off is worse than no gate — the bar still looks like it exists. Diff-scoping converts "too expensive to run" into "cheap enough to keep."*

## 6. Guard the suppressions

**Treat test-suppression patterns as red flags.** Coverage-ignore pragmas, mutation-disabler comments, `.skip` added to a failing test, assertions pulled out of tests that stayed — the cheapest road to green is editing the test, not the code, and that's where agents go when a check binds.
*Why: agents don't craft clever loopholes; they hit a red check and take the cheapest road. Review the road, not just the green.*

## 7. Design boundaries for mockability

**Pass external dependencies in; prefer one purpose-built function per external operation.** A generic fetcher forces the mock to re-implement routing logic — the test then tests the mock's conditionals, not the code. SDK-style boundaries make each mock return one specific shape, with no conditional logic in test setup.
*Why: a mock with branches is a second implementation you're now responsible for. One function per operation keeps the mock dumb and the test honest.*
*Boundary: languages/PYTHON.md §16 owns the DI mechanics and the mock-at-boundaries list; this is the interface-design half.*

**When testing code that calls an API, mock at the network layer, not by mocking the data module — so a renamed key or changed payload fails the test instead of passing it.**
*Why: a module mock replaces the very integration the test should verify — the test then asserts the mock's behavior, and the real request-building code ships untested until a consumer hits it in production.*
*Bad: the data module is mocked wholesale with a test-framework module mock returning canned rows — the test passes while the real query key was renamed last week. Good: the network layer is intercepted, the real request-building code runs, the real cache/invalidation paths run, and the mock response is typed against the API schema so drift fails at compile time.*
*Boundary: the rule governs tests of code that calls an API. Purely presentational components with no fetching render and assert directly — no mock of any kind. A heavy dependency that cannot run in the test environment gets a faithful implementation at its boundary, not a module mock. (supabase/supabase `.agents/skills/studio-mock-api-tests/SKILL.md:21-22, :291, :296`)*

**Never hand-author raw schema or contract data in a test — use a real emitted fixture, or generate it through the public authoring surface.** A hand-built object literal that "happens" to match the schema's shape is not a schema: it skips authoring-time validation, encodes shapes no user can reach, and silently keeps passing when the real format changes. Tests built on it assert behavior for inputs that cannot exist.
- Why: the schema is a contract with exactly one producer — the emitter. A test that builds its own copy of the contract has two producers, and the test's copy drifts from the real one the moment the format moves.
- Bad: spreading a fixture's internals to override a relation or a column type inline. Good: the real emitted fixture; or a runtime build from the builder DSL / schema language. If the scenario can't be authored (e.g. malformed metadata the authoring surface rejects), test the defensive guard directly with its own typed inputs.
- Boundary: a capability override through a dedicated typed helper that swaps a whole well-typed top-level slot is fine; reaching into domain models, storage entries, or relation metadata is not. Build schema values through the factory functions, not manual literals — the factory is what guarantees every required field is present. (prisma/orm `.agents/rules/no-contract-data-patching-in-tests.mdc:11`, `.agents/rules/use-contract-ir-factories.mdc`)

**A test double that cannot express a feature is not a stand-in for it — scope the test to what the double can do.** When the test database, fake, or stub lacks a capability the real system has, the test either avoids that capability or runs against the real thing. It never pretends the double can do what it can't.
- Why: a test that selects an extension-dependent column against an in-memory database with no extensions fails for the wrong reason — or worse, passes because the double silently ignored the part it couldn't express. Either way the test proves nothing about the feature.
- Bad: a test about ORM includes that selects an extension column, failing with `extension "vector" is not available` — the failure is about the double, not the includes. Good: the includes test leaves the extension column out; the extension behavior is tested only against a real database that has it.
- Boundary: unit tests of the codec, registry, or manifest need no database at all — the double is for the feature under test, not for the feature it can't express. (prisma/orm `.agents/rules/test-database-limitations.mdc:11`)

## 8. Shape tests to diagnose

**One logical assertion per test.** When it fails, the failure points at the broken behavior — not at a test that bundles five.
*Why: multi-assertion tests hide which behavior regressed, and they invite "fix the test to match the code" edits that bury the real break.*

**Name tests for WHAT, not HOW.** `user can checkout with valid cart` survives a refactor; `calls CartService.process with mocked repo` doesn't. A good test reads like a specification.
*Why: HOW-names couple the test to the implementation — the name breaks on every refactor even when behavior holds. The mechanical test: if the name survives a refactor unchanged, it was named right.*

**Assert the whole result shape, with the projection pinned explicitly — partial matchers pass silently on wrong shapes.** Assert the entire result with a full equality check (or a snapshot), and pin the projected columns explicitly on the root and on every included relation. Order deterministically on a base-table column so the equality check on arrays is reliable.
- Why: partial matchers pass on extra fields, a sibling-variant field that should have been dropped, or a misspelled key elsewhere — the result's shape is the contract, and a partial assertion never reads it.
- Bad: `toMatchObject` passing while the result carries an extra field the query shouldn't have returned. Good: an explicit projection plus a full-equality assertion — complete on the projected shape, and immune to model growth, since adding a field doesn't change the pinned projection.
- Boundary: asserting a single scalar (a count, a thrown error code, a boolean) with a scalar assertion is fine and expected. A test whose explicit purpose is verifying the default projection asserts the full default row and says so in its name. (prisma/orm `.agents/rules/sql-orm-client-whole-shape-assertions.mdc:9`)

## 9. Earn the green: red-first

**Write the test first; run it and read the failure before touching the implementation.** Confirm it fails *for the intended reason* — the failure output must name the broken behavior, not an import error, a bad fixture, or a typo. A test that fails for the wrong reason proves nothing; a test written after the code only verifies the code you happened to write.
*Why: the red is what makes the test a witness. The test demonstrated it observes the broken behavior, so the green afterward means the behavior changed — not that the test was edited to match.*
*Boundary: red-first applies where a practical test path exists. When it doesn't (broad harness setup, brittle mocks, slow e2e, production-only state, vague reproduction), skip the test and use the closest executable check instead — a targeted script, a manual command, a log assertion — and record what you skipped and why in the report. Skipping with a stated reason is discipline; silently shipping nothing is drift.*

**Prefer no test over a bad test.** Symptoms of a test not worth keeping:

- It mostly tests the mocks — the assertion observes the harness, not the subject.
- It encodes current implementation details — a refactor of equal behavior breaks it.
- It depends on timing or unrelated global state — green on one machine, red on another.
- It needs expensive infrastructure for a small fix — the check costs more than the bug.
- It would be deleted immediately after proving the fix — a one-shot witness masquerading as a regression guard.

```text
❌ Test added to satisfy the workflow, mocking away the subject. Green
   before the fix, green after — it never saw the bug.

✅ Smallest test that would have caught the bug, red before, green
   after. Failure output read and confirmed to name the intended
   behavior before the implementation changed.
```

**Prove a new suite is a witness by planting a bug it must catch.** When a migration (or a new suite replacing an old one) claims parity, plant a small defect once per ported slice in an end state the old suite asserts and run both suites: both must fail at the step that checks the planted state. Only the old suite fails: the port lost an assertion, so it is not done. Only the new suite fails: the old suite was weaker than believed — record it. Neither fails: pick another bug. Revert the planted defect in the same session.
- Why: a green new suite proves nothing on its own — it may pass because it checks less. A planted defect is the red-first proof for the suite itself: the suite demonstrated it observes the broken behavior, so its green afterward means the behavior holds, not that the checks were thinned.
- Bad: the port is green on day one and ships as "proven" — nobody ever saw it fail. Good: both suites fail on the planted wrong total at the step that checks it; the defect is reverted and the diff is empty.
- Boundary: the planted defect goes into a file with no uncommitted changes, is reverted before the session ends, and the revert is verified empty — a planted bug left behind is a real bug. A failure before the step that checks the planted state is not a catch. (e2e-inc/e2e `skills/migrate-to-e2e/SKILL.md:286-300`)

## 10. Kill dead tests

**A test is dead if it would pass when every function it imports returned nothing.** Call the subject inside the test body with one concrete input and assert the literal output or the observable effect. Five shapes that pass anyway:

1. **Weak or no assertion.** No expectation at all, or only "it exists / is truthy / didn't throw" — any behavior survives.
2. **Mock-or-absence only.** Asserts the mock was called, or that the result equals an empty/absence — never what came back.
3. **Self-referential.** The expected value comes from the code under test — the expectation compares the code to itself.
4. **Constant pin.** The assertion restates a hand-maintained constant, config default, table row, or prompt string — it locks the value in two places instead of testing anything.
5. **Fixture asserts fixture.** The assertion reads data the test built; the subject never runs inside the body.

**Judge a test by two edits.** Break the behavior — the test must fail. Change only the internals, behavior intact — the test must still pass. A test that fails the second edit is pinned to implementation, not behavior. Pair every "never happens" assertion with a case where it does happen, so the absence is proven observable, and assert the error type, not the message text.
*Why: a dead test costs CI time and review attention while catching nothing — and a constant pin actively fights the edit it guards against, failing when someone changes the value on purpose. This is the test-design implementation of §4's "a check that cannot fail does not count" and of AGENTS.md rule 3's "evidence must discriminate."*
*Boundary: keep tests of a relation across data (a key present in two tables, a parent that exists) and compile-time checks (e.g. `*.test-d.ts`) — they assert structure, not behavior, and say so. When no honest assertion exists, delete the test instead of weakening it to green.*

```text
❌ expect(slugify("Hello, World!")).toBe(slugify("Hello, World!"))
   — passes if slugify returns anything at all.

✅ expect(slugify("Hello, World!")).toBe("hello-world")
   — one concrete input, one literal expected value.
```

## 11. Prove runs the way the user drives them

For scripted verification runs — the harness that launches the app and proves behavior end to end, where a unit test is the wrong vehicle:

**Drive the real user path.** Not internal setters, not test-only endpoints, not a harness seam the user never touches. The path the agent drives must be the path the user walks.
*Why: verification through a test-only endpoint proves the endpoint wiring, not the feature. The bug users hit lives on the user path.*

**Capture the action and the resulting state, not just the final screen.** Screenshot, transcript, response body — plus the side effects: files written, rows inserted, messages sent. An end state with no proof of the side effects is a rumor.
*Why: a check that only shows the last screen can't distinguish "it worked" from "the screen didn't update."*

**Verify what a dry-run actually skips by observing it, not by trusting its name.** Watch the files, the network, the git refs. Some dry-runs still touch the network or open a browser.
*Why: "dry-run" is a label, not a contract. A safe-mode flag that quietly writes to production is how drills become incidents.*
*Boundary: mocks belong only where a production boundary already isolates the external system — never as a convenience to skip driving the real path.*

**Cleanup removes instances and scratch — never the proof.** Kill what you started (never by process name); after teardown, confirm the evidence still exists at the named location. A cleanup that eats the proof fails the run.
*Why: proof that doesn't survive the run's own teardown can't be re-read by the next agent or the review — it existed for a minute and is gone.*

## 12. The suite is not the sum of its tests

**Plans name behaviors, never tests.** A plan specifies each behavior and its discriminating assertion — what breaks that only this test catches. A plan that enumerates test names pre-decides the suite's size, and the implementer will implement the list literally instead of applying §3's one-test-per-behavior rule. A test list in a plan is a batch; §3 already bans batches.
*Why: the plan becomes the spec. The compliance gradient runs plan bullets > immediate instructions > this file. If the count is fixed before the first test is written, no quality rule downstream can un-fix it.*

**Redundancy is a defect class.** Two individually good tests asserting the same thing are one test too many. Before keeping a test, ask: what other test already asserts this — and name the mutation this one kills that the others don't. A test with no unique mutation gets merged into its neighbor or deleted.
*Why: this is §4's discrimination applied at suite level. Per-test falsifiability is necessary; suite-level uniqueness is what keeps the suite from growing into a second implementation.*
*Boundary: mutation-uniqueness is a per-task audit step, not a per-test ritual — §5's cost placement still holds. Run it at the task's review checkpoint, not in the edit loop.*

**Input variants on one code path collapse into one table-driven test.** Thirty-five near-identical test functions differing only in inputs become one test with a case table (`subTest` / `pytest.mark.parametrize`). DAMP (ENGINEERING_PRINCIPLES.md §4) governs row readability — each row reads top-to-bottom — not function count.
*Why: near-identical functions multiply maintenance without multiplying discrimination. The table keeps the cases; the single test keeps the assertion.*

**A test fake past ~20 lines needs approval.** A hand-built fake with thread coordination or branching is a second implementation you're now responsible for — it can flake, and it protects tuning details, not behavior. State what the fake pins and why the real seam can't serve.
*Why: this is §7's "a mock with branches is a second implementation" with a tripwire. The number is a review trigger, not a gate.*

**The guard and its test come out together.** When a guard is cut because its input can't occur (AGENTS.md rule 5 — not merely imaginable), the test guarding it goes in the same edit. A test for a removed guard is a test for nothing.
*Why: guards and tests are one unit of "handling." Removing one and keeping the other leaves either dead code or a dead test.*

**Refactor tests for speed; hold coverage as the invariant.** When a change is a test refactor — its diff predominantly test files, or marked as one — the win it must show is faster execution, and coverage must come out unchanged or improved. A test refactor that slows the suite, or drops coverage to buy readability, is a regression wearing cleanup's clothes.
*Why: test refactors are where suites quietly get slower: fixtures extracted, helpers layered, setup generalized — each step defensible alone, the total a suite nobody wants to run. Speed as the stated win and coverage as the invariant give the refactor a verdict instead of a vibe.*
*Boundary: the coverage comparison is §1's changed-lines coverage, not whole-suite coverage — moving setup between fixtures wobbles whole-suite numbers for benign reasons. And if the refactor changes what a test asserts, it is not a refactor — it is a behavior change, and it re-earns its green under §9.*

```text
❌ Test refactor extracts shared fixtures beautifully — and doubles suite
   runtime. Merged as "cleanup."

✅ Same refactor, suite faster, coverage unchanged or improved. The
   refactor earned its diff.
```

**Test-budget tripwire: test code past ~1.5× the runtime code it covers is a bloat alarm.** Count test code excluding fixtures and support code, against the runtime code it covers. Report the ratio with the suite's price; past the tripwire, each added test names the unique mutation it kills (§12) or merges/deletes. Evidence: a 776-line tool shipped 134 tests at a 2.49 test:runtime ratio (fixtures/support excluded); a 61-test build of the same project measured 1.13. n=1 evidence: ~1.5× is a starting heuristic — recalibrate per suite (generated/property/acceptance suites legitimately run higher).
*Why: proportionality stated qualitatively did not stop the growth; a number makes the alarm checkable.*
*Boundary: tripwire, not gate — safety-critical or protocol-conformance suites legitimately exceed it, and say so.*

**Record the suite's price when you touch it.** Test count and wall-clock runtime, beside §1's changed-lines coverage. A suite that grows in count or minutes while its §12 mutation-uniqueness stays flat got more expensive without getting stronger — report that at review, not the growth as progress.
*Why: count and runtime are the suite's rent, and rent compounds silently — a suite that doubles in size while killing the same mutations is not "better tested," it is a slower feedback loop (§5) charging more for the same protection.*
*Boundary: this is a recorded signal for review, not a threshold to gate on — a slower suite that names new unique mutations is a justified cost, and §1's ratchet rule already bans aspirational bars. The numbers come from any representative local run — or CI, when it exists; comparability within the task is what matters, not a canonical harness.*

```text
❌ "Suite grew from 400 to 620 tests" reported as progress — runtime up 3×,
   no new unique mutation named.

✅ "Suite: 620 tests, 4m10s, up from 400 / 1m20s; the new tests name 6 new
   unique mutations — the rest were merged per §12."
```

## 13. Evaluating agents: grade the outcome, not the story

**Grade the final state, not the transcript's claim and not the path
taken.** The outcome is what exists when the trial ends — the reservation
row, the merged diff, the file on disk. An agent that says "booked" with no
row booked failed; an agent that reached the right state by an
unanticipated route passed. Exact tool-call sequences are diagnostics to
read when a trial fails, never the assertion.
*Why: agents regularly find valid approaches the eval designer didn't
anticipate, so path-grading punishes creativity and rewards mimicry;
claim-grading is §10's dead test in agent form — it passes when nothing
happened.*

**Deterministic graders first, model graders where necessary, humans to
calibrate.** If a check can be code (state diff, test suite, schema), it is
code. A model judge is for what code cannot check, and it is itself a test
that needs a witness: calibrate it against human labels on the task it
grades before trusting its verdicts, and re-calibrate when the judge model
or rubric changes — a changed judge is a changed test. Pre-register the
local label count and agreement/error bar before calibrating; below the
bar, judge verdicts are advisory/inconclusive, not trusted.
*Why: an uncalibrated judge is an assertion nobody watched fail. Its
agreement with humans is the only evidence its green means anything.*

**Pick pass@k or pass^k by what a failure costs — and never report one
trial as a score.** pass@k (at least one of k trials succeeds) fits work
where a human or a test suite picks the best of several attempts. pass^k
(all k trials succeed) fits work where every run ships: a merge, a sent
message, a production action. State k and the trial count beside either
number; a single run per task is a sample, not a measurement.
*Why: the two metrics diverge as k grows — at a 75% per-trial success
rate, pass^3 is ≈42% while pass@3 is ≈98%. Reporting the flattering one,
or one trial, hides exactly the unreliability the eval exists to expose.*

**Name the suite's purpose: capability or regression — and graduate
saturated cases.** A capability suite targets behavior the agent still
struggles with; a regression suite protects behavior it already has.
When a capability case passes reliably, move it to the regression suite
— its ratchet baseline moves with it, never reset or double-counted —
and replace it with harder ground: a suite everything passes tracks
backsliding but gives no signal for improvement. Pass rates describe a
suite's purpose; they are not gates — ratchet them per §1, never copy a
target rate from another team's suite.
*Why: one undifferentiated suite does both jobs badly — saturated cases
dilute the improvement signal, and hard cases make every regression run
look broken. (Anthropic, "Demystifying evals for AI agents.")*

**Prove the task is solvable before blaming the agent.** Every eval
task ships with a reference solution — a known-good output that passes
its graders, stored inside the rubric's trust boundary:
candidate-inaccessible, never in a path, prompt, or repo the candidate
can read — an unguarded reference solution is a leak channel. A task at 0%
across many trials is a broken task or grader until proven otherwise:
check the spec for what the grader assumes but never states. After the
run, read transcripts before trusting the score; a failure a reader
cannot call fair is an eval defect, not data.
*Why: ambiguity and grader bugs manufacture agent failures at scale,
and only the reference solution plus transcript audit separates those
from real ones. This validates the grader; §4's watched-it-fail
validates the test.*

**Test both directions of a behavior.** Where over-triggering is a
plausible failure, the suite carries cases where the behavior should
happen and near-miss cases where it should not — skill trigger probes
with neighbor regression are the local instance. No fixed ratio: cover
the near-misses the behavior actually confuses.
*Why: one-sided evals create one-sided optimization — test only that
the agent searches, ships, or escalates when it should, and it learns
to do so almost always.*

**Reset every trial to its declared starting fixture.** State a trial
creates stays inside that trial; nothing undeclared — leftover files,
caches, history, warmed resources — carries into the next one. A
stateful task declares its starting state as part of the fixture.
Assert the fixture state before each trial starts; an unasserted reset
is an assumed one.
*Why: shared state correlates failures that look independent and can
inflate scores when a later trial reads an earlier trial's work; either
way the trials stop measuring the agent.*
- Bad: trial 2 passes by finding trial 1's output file still on disk.
- Good: each trial starts from the same declared fixture, and the
  grader checks only state that trial produced.

---

## Before you commit the test

- [ ] It fails when the guarded logic breaks (watched it fail — §4)
- [ ] One behavior per test; named for WHAT (§8)
- [ ] Expected values from a source independent of the implementation (→ ENGINEERING_PRINCIPLES.md §4)
- [ ] No suppression without a recorded reason (§6)
- [ ] Changed-lines coverage didn't fall (§1)
- [ ] New test: ran before the fix; failure read and confirmed for the intended reason — or the skip was recorded with its reason (§9)
- [ ] No dead-test shape — it would fail if every import returned nothing (§10)
- [ ] No other kept test asserts the same thing — it names a unique mutation or was merged (§12)
- [ ] Verification runs: drove the real user path; dry-run's skips observed, not assumed; proof survives cleanup (§11)
- [ ] Agent evals: final state graded, deterministic grader first, judge calibrated, k and trial count stated; suite purpose named, reference solution passes graders, both directions tested, trials reset to fixture (§13)
