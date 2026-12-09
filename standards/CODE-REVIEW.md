---
title: Code Review Standard
version: "2.24"
scope: How to run code reviews, including AI-assisted review
consult_when: "When reviewing a diff — yours, a bot's, or another agent's — especially when tempted to skim because 'the tests pass' or 'it's just a small diff'."
last_reviewed: 2026-12-09
---

# Code Review Standard

What a complete code review is and how findings are evidenced. Advisory — owning gates define pass/fail.

**Core principle:** a review is complete when every required domain is covered, every finding carries evidence, the opposition review answered its four questions, and a verdict is stated.

This standard does not mandate agent topology, model, or phase count.

Scale the ceremony to the diff (§10) — a rename doesn't earn an opposition review.

## Sections

- **1. Coverage** — the five required domains plus conditional ones
- **2. Finding schema** — Domain, Severity, Location, Evidence, Basis, Impact, Recommendation, Blocking
- **3. Basis classification** — VERIFIED / INFERRED / SPECULATIVE and what each requires
- **3.5. The evidence ladder** — Basis as procedure: climb as far as is cheap, state where you stopped
- **4. Blocking semantics** — what may block and what never does
- **5. Report sections** — assembly order for the finished report
- **6. Opposition review** — the four questions, answered explicitly
- **6.5. Reviewer judgment** — filter findings before the report: Act On / Consider / Dismissed
- **7. Evidence integrity** — a check that cannot fail does not count; mutation discipline
- **8. Failure criteria** — what fails the review itself
- **9. Remediation** — independent reviewers identify and recommend; self-review fixes its own findings
- **10. Scale the ceremony to the diff** — trivial / small / large tiers; blast radius, not line count

## 1. Coverage

**Cover every change for five domains:** Security, Correctness, Maintainability, Testing, and Architecture Drift — changes that contradict established patterns in the project or introduce abstractions not established elsewhere in the project. Security means the corpus's rules — lethal trifecta, Rule of Two (AGENTIC-SAFETY.md), delegation-is-intersection (TRUST-CLASSIFICATION.md, Rule 7), secret-handling rules (SECRETS.md) — not just generic checks.

**Ask the reversibility question on every architecture-shaping review: "If this turns out wrong in a month, how hard is the rollback?"** Call out one-way doors explicitly — a change whose reversal is a rewrite gets named as one, with the recovery or forward-fix path stated. (PatrickJS/awesome-cursorrules `rules/pr-review-cursorrules-prompt-file.mdc:74`)

- Why: design-time reversibility (ENGINEERING_PRINCIPLES.md "Prefer Reversible Change") decays at review time — the review is the last checkpoint before the one-way door closes.
- Bad: a data migration merged with no stated recovery path. Good: "one-way door — forward-only migration; forward-fix plan attached, no automatic rollback."
- Boundary: this is the review-time interrogation, not a demand that every change be reversible — the design rule stands: the recovery path must be understood, rollback is not mandatory.

**Treat interface retirement as a product decision, not cleanup.** When a diff deletes a reachable capability, supported interface, stored representation, or compatibility path, require the branch to say so plainly: what capability is surrendered, who consumes it, and whose direction authorized it. Before judging the cut, enumerate the contract map — every in-scope entrypoint and authority boundary traced to its owner and observable contract; uninspected surfaces are recorded as blind spots, not assumed dead (tt-a1i/archify `.agents/skills/simplify-codebase/SKILL.md:24`).
- Why: reachable interfaces have invisible consumers — dynamic callers, persisted data, external integrations. Deleting them is a decision with a blast radius, not tidying; and a cut can't be judged without the contract map that says who is reachable.
- Bad: "remove unused `v1/export` endpoint" buried in a refactor PR, no consumer analysis. Good: the PR names the surrender ("drops CSV export; 3 integrations named"), the direction ("approved in #issue"), and the contract map that proved nothing else reaches it.
- Boundary: truly dead code with no reachable consumers (CODE-QUALITY.md §7) is still cleanup — this rule fires on reachable surfaces.

**Findings scope to the diff.** Report issues only in code the diff adds or modifies. A vulnerability sitting in untouched code is a separate task — file it and link it — not a review finding. Pre-existing issues stacked into a review bury the diff's own signal and teach authors to skim.

- Bad — a finding on code the diff didn't touch: *"`auth.py:412` has an injection flaw"* on a diff that never touched line 412.
- Good — the flaw as follow-up, not blocker: the diff *adds* the same pattern at `handler.py:38` (a finding); `auth.py:412`'s older instance goes to a separate task with a link, not against this diff.

- Why: the review's job is the change in front of it; unrelated history is a different change with a different owner and a different blast radius.
- Boundary: unchanged code stays in scope as *evidence* — §3.5's call-chain traces and flag lookups run through untouched code freely. It leaves scope only as *reported findings*.

Activate conditional domains when the change triggers them:

- Performance — runtime-sensitive changes (tight loops, DB queries, I/O paths)
- Accessibility — UI file changes
- Developer-experience breakage — changes that alter how the team runs or builds the code locally: secret-reading paths (what the process reads and where from), new or renamed environment variables, remapped ports or networking, scripts that must now run for old functionality to keep working. Adding a dependency through the normal package manager is not devex breakage — unless it forces an out-of-workflow step (manual website install, App Store download, new hardware) that a developer must discover on their own.
- Feature-gate integrity — when the codebase gates features behind flags or internal-only checks: trace the gate across the diff for leaks. Features the gate was meant to hold back surface through new call paths, flipped defaults, or silently dropped gate checks. Gate leaks are subtle by nature — any changed file that touches the flag's enforcement earns the trace.

Severity scale: `Critical → High → Medium → Low → Info`

## 2. Finding schema

**Give every finding eight fields:** Domain, Severity, Location, Evidence, Basis, Impact, Recommendation, Blocking. Impact is the concrete consequence if the finding is real; Severity is the risk rating. Cite the trust level in security findings (TRUST-CLASSIFICATION.md): `Issue: SQL injection via UNTRUSTED user input` — the level gates how the finding is handled.

Value scales: Severity is `Critical | High | Medium | Low | Info`. Blocking is `true | false`. Basis is `VERIFIED | INFERRED | SPECULATIVE`. Legacy grades map onto the severity scale: Important = High, Minor = Low.

Compatibility note: `Basis` replaced the earlier `Confidence` field — any parser keyed on `Confidence` must update.

## 3. Basis classification

**The `Basis` field classifies how the reviewer arrived at the finding.**

| Basis | Meaning |
|---|---|
| `VERIFIED` | Agent directly observed the defect at the cited location |
| `INFERRED` | Agent reasoned from a code pattern; behavior not directly confirmed |
| `SPECULATIVE` | Suspected risk; consequence is uncertain |

Unmasked verify (DEV-LOOP.md, Verification terms): ground `VERIFIED` in the real file and real output — never in a diff hunk, a summary, or another agent's report.

Ground the evidence to the basis. `VERIFIED` requires `file:line` + code excerpt or precise behavioral description. `INFERRED` requires `file:line` + the reasoning chain. `SPECULATIVE` requires `file:line` + the observed trigger (the specific code pattern that raised the concern) + an explicit statement of why the consequence cannot be confirmed. The uncertainty is about the consequence, not the existence of the code. Prose alone ("this may cause...") is not evidence.

**State absence and attribution claims as scope + mechanism + output.** A claim that something does *not* exist — no reference, no test, unreachable — or that one thing cost or caused another is only `VERIFIED` when the finding states the scope actually searched as the mechanism that established it: shell command, driver invocation, or artifact path.

- Not `VERIFIED` — the conclusion alone: *"no test covers THING"*
- `VERIFIED` — the conclusion **plus** the command that established it and what it returned: *"no test covers THING — `grep -rl 'PATTERN' PATHS` returned OUTPUT"*

For attribution, show the decomposition summing to the measured whole — *"N net = A from the change itself, B from unrelated edits in the same commit, A + B = N against the measured whole"* — not *"this change cost N bytes"*.

**Match the command's reach to the assertion.** A filename filter cannot establish a claim about file *contents*; a single-directory search cannot establish a claim about the repository; a pattern written for the wrong syntax returns zero matches indistinguishable from a true absence. Where reach and assertion differ, the finding is **unsupported** — not necessarily wrong, but not established. Only a stated scope lets a second reader see the gap.

Run the command before writing its output. An unrun example is the same defect as an unrun test.

**A finding with no machine-checkable reproduction anchor is rejected at intake, not debated.** An AI-generated finding must cite the trigger path — `file:line` plus the path the failure takes — or the verifier can't check it; without an anchor the finding costs triage before it can be proven or dismissed.

- Why: 2026: Google paused new OSS VRP product-vulnerability submissions after "a significant rise in automated submissions, the vast majority of which are not valid" — no anchor, no triage. Google tightened evidence requirements once already in March 2026; the flood outran the tightening.

**Fabricated evidence is its own defect class.** A cited code path that doesn't exist, or a hallucinated PoC, consumes more triage than an honest-but-wrong inference — because it looks checkable. The generator re-verifies every cited path against the real repo before the finding survives into a report; a fabricated citation is itself reported as the defect — the generator's verification discipline failed, not the code it claimed to find.

- Why: this is the generator-side mirror of the freeze rule — don't re-litigate dispositioned findings *and* don't generate findings that can't be disposed.

## 3.5 The evidence ladder

**Turn Basis from a classification into a procedure.** For each fact a finding depends on, climb as far down the ladder as is cheap — and state where you stopped.

| Rung | What it is | What it earns |
|---|---|---|
| 1 | You said so. Worthless on its own. | Prose — not evidence. |
| 2 | You pointed at the line. A real `file:line`, or the library's own source. | The citation every Basis requires. |
| 3 | You showed the bad case can't happen. You walked the failure step by step and it doesn't reach. | The reasoning chain that earns `INFERRED`. |
| 4 | You ran it. A script or test that calls the real code and fails loud if you're wrong. | `VERIFIED`, by observation. |
| 5 | You reproduced it in the running app. | `VERIFIED`, by reproduction. |

A `SPECULATIVE` finding is a ladder stopped at rung 2 — the trigger line is cited and the report states why the climb can't continue.

**Find the one fact it's safe because of.** Most findings rest on a single load-bearing fact — "this call only touches already-dead entries", "the input is validated upstream". Name that fact and climb the ladder on it. One climbed fact clears more maybes than ten listed risks.

**Point at what a symbol search misses.** Rung 2 is not only grep. The line that decides the finding may live in the library's own source, the pinned version, a wire format, a DB column, a feature flag, or code three hops downstream. A symbol search that misses these leaves the rung unreached.

- Bad — the claim without the climb: *"The retry can't loop forever — `MAX_ATTEMPTS` bounds it."* (Rung 1: said so.)
- Good — the fact climbed: *"The retry can't loop forever — the load-bearing fact is `MAX_ATTEMPTS=3` bounding the loop at `worker/poller.py:41`; walked the exit path and the bad case doesn't reach (rung 3). Callers of `poll()` checked — all three pass the bounded config."*

- Why: the Basis classification says what the finding is; the ladder records what you did to earn it — a second reader sees exactly how far the claim was pushed, and where it stopped.
- Boundary: stop where the next rung costs more than the finding's severity justifies, and state the stopping rung. The stopping point is part of the evidence, not a weakness. A cheap rung-4 script usually beats a long argument for rung 3.

## 4. Blocking semantics

**`Blocking: true` requires `Severity >= High` AND `Basis != SPECULATIVE`.**

- Critical/High + VERIFIED or INFERRED → may be `Blocking: true`
- Any severity + SPECULATIVE → `Blocking: false`
- Medium/Low/Info → `Blocking: false` by default. Disposition (§9): Medium enters the one fix pass; Low/Info go to the deferred ledger (§9) and never block. Mediums are fix-pass items that don't set the PR blocking flag; deferring one requires the recorded-reason path in §9.

**Default every High finding to `Blocking: true`.** Downgrade only with specific evidence that the risk is contained — a cited test, a control that mitigates it, or a blast radius bounded in the diff — not a feeling.

## 5. Report sections

**Assemble the report after all findings are collected:** gather every finding first, then sort them into these sections in order: Scope, Files reviewed, Domain coverage, Supported Findings, Predicted Risks (omit if empty), Testing gaps, Opposition review, Verdict.

**Supported Findings** — VERIFIED and INFERRED findings; each row's Basis column carries the classification.

**Predicted Risks** — SPECULATIVE findings. Omit this section entirely when no SPECULATIVE findings exist.

**Verdict** — carries the Act On / Consider / Dismissed lists (§6.5).

**Audit before you read the discussion; reconcile after.** Draft your own audit before opening the PR/MR discussion — other reviewers' comments (human or bot) prime the review and cost you independence. When your audit has medium-or-higher findings and the branch has a PR, read the discussion after: validate their findings against this rubric, fold the valid ones in with attribution into §6.5's Act On / Consider / Dismissed lists, dedupe the rest.

- Boundary: a clean audit (no medium-or-higher findings) may skip the discussion — on a clean diff the skim's priming cost exceeds its expected yield, and another reviewer's Low/Info items are not this review's responsibility.

- Bad — prime first: skim the discussion, then write findings that echo the loudest thread.
- Good — reconcile after: *"BugBot's thread flagged the retry budget; independently verified at `worker/poller.py:41` — folded in as corroborated."* A finding you missed gets evaluated on its own evidence and attributed to its source — not silently absorbed, not ignored because it wasn't yours.

## 6. Opposition review

**Answer all four explicitly — this is not a summary pass:**

1. Is any Critical/High finding overstated? Give counter-evidence.
2. What was not reviewed that could matter?
3. Which findings might be false positives in this codebase's context?
4. What cross-domain risk did no single domain catch?

A passing opposition review answers all four. A general statement that none apply is a failure.

## 6.5 Reviewer judgment

**Apply judgment to the findings list before writing the report.** Opposition review asks whether any finding is overstated; this section is the filter that decides what survives. The telemetry-change checklist item at the end of this section is mined from grafana/grafana `AGENTS.md:36`.

**Watch for nitpick gravity.** Reviewers, especially adversarial ones, fill their review — find nothing critical and the nits inflate to fill the space. If every finding is a nit or a style preference, the code is probably fine. Say so in the verdict, and shrink the report to match.

**Trace the call site before raising a hypothetical.** "What if someone passes null here?" is a finding only when a caller can actually pass null. Read the callers — a reviewer working from a diff can't always see the call chain; you can. Validated upstream or blocked by the type system means the finding dies there.

- Bad — the hypothetical without the trace: *"What if `user` is null?"* — no caller examined.
- Good — the trace that makes it real: *"What if `user` is null?"* — traced to `api/handlers.py:88`, which passes unvalidated input. Or the trace that kills it: `middleware/validate.py:12` rejects nulls — dismissed, reason stated.

**Flag defensive handling that contradicts an established API guarantee — demand a concrete failing scenario, not a speculative one.**
- Why: a "just in case" null-check on a field the contract guarantees present is not safety — it's a second, contradictory contract, and the next agent reads the check, concludes the field *can* be absent, and writes code that handles an absence the API never produces.
- Bad: `if (!data.items) return []` on an endpoint whose schema guarantees `items` — the guard now asserts the opposite of the contract. Good: the review asks for the concrete scenario where `items` is absent; with none, the guard goes and the contract stands as written.
- Boundary: the rule fires on handling that *contradicts* a guarantee, not on handling the guarantee doesn't cover — an undocumented edge is a gap to close in the contract, not a license to guard silently. (supabase/supabase `.agents/skills/code-review/SKILL.md:18`)

**Dismiss the different-approach finding.** "I prefer a different approach" is not a bug, not a design flaw, and not actionable — unless the reviewer shows a concrete problem with the current approach. No concrete problem means dismissal, with the reason stated.

- Bad — a preference wearing a finding's clothes: *"Extract this into a helper for readability."*
- Good — dismissed with the reason: *"Extract this into a helper — no concrete problem shown with the inline version; 12 lines, one caller. Kept as is."*

**Dismiss the intended-breakage finding.** When the finding *is* the branch's stated intent — the branch removes the legacy endpoint, and the finding reports the legacy endpoint removed — don't spend the author's time reporting it back. Report it anyway when the implications look unappreciated: the scope is unbounded, dependents get dragged along, or the stated intent doesn't match what the diff mechanically does (a branch titled "remove X" that quietly changes auth behavior).

- Bad — the echo: a branch titled *"remove the staging fallback"* earns *"staging fallback removed"* as a High finding.
- Good — the report stays silent on the intended removal, and spends its words on the unbounded part: *"removal drags `jobs/nightly.py`, which the branch description doesn't mention — confirm intentional."*

**State the behavior transition for a refactor.** A refactor review names the baseline — the PR base is the normal previous-behavior baseline — and the transition: what the behavior was, what it becomes. A behavior change the PR description doesn't name is a finding, not a silent passenger; when the change fixes or extends an earlier feature, describe each transition explicitly ("Before `<commit>`, ... After `<commit>`, ... With this PR, ...").
- Why: "no behavior change" is the refactor's core claim, and a claim with no stated baseline is unverifiable — the reviewer can't tell a behavior-preserving restructure from a behavior change the author didn't notice. TESTING.md §12 already defines the test-side verdict (a refactor that changes what a test asserts is a behavior change, and it re-earns its green under §9); this is the review-side statement of it.
- Bad: a 400-line restructure reviewed as "looks like a pure refactor" with no named baseline. Good: "Baseline is the PR base; behavior before: X; after: X — the only delta is the renamed seam, pinned by the unchanged assertions." (NVIDIA/OpenShell `.agents/skills/review-github-pr/SKILL.md:143`)
- Boundary: the transition statement is one or two lines for a true refactor — it grows only when behavior actually changes, and then the change earns its own finding, not a longer transition paragraph.

**Keep findings that name a concrete execution path.** Three signals a finding survives the filter: independent reviewers flag the same issue, the finding walks a real call path instead of a hypothetical, or it exposes a gap in your own mental model of the code. Security and correctness findings get this scrutiny even when they come from a single reviewer — discomfort is not a filter.

**Cap the Act On list at five.** A verdict the reader can act on in one sitting is the goal. More than five "Act On" items means the filter isn't filtering — push the rest to Consider or Dismissed.

**Show the Dismissed section — it's the trust mechanism.** The verdict carries Act On, Consider, and Dismissed. Showing what you rejected and why lets the reader override your judgment where they disagree; hidden rejections force the reader to redo the review to check your work.

- Why: adversarial energy produces noise — judgment is what turns a findings dump into a review you can ship after.
- Boundary: this section filters the independent reviewer's report; self-review fixes its own findings (§9). Judgment never overrides evidence — a finding with a concrete path survives the filter, however uncomfortable.

**A scanner-alert dismissal carries its homework.** Dismissing a CodeQL, secret-scanning, or equivalent scanner alert requires two things first: check the pattern docs for whether a sanctioned helper already covers the flagged code, and record the technical justification in the dismissal comment.
- Why: a bare dismissal teaches the next reviewer the alert was noise; a justified one teaches them the boundary — and the next identical alert gets dismissed (or fixed) correctly without re-litigating.
- Bad: an alert dismissed with no comment — the same pattern reappears next month and nobody knows why it was "fine." Good: "false positive — callsites already route through the error sanitizer; the scanner doesn't recognize custom sanitizers" — the reason lives where the next reviewer looks.
- Boundary: this fires on scanner alerts, not human findings — human findings follow the Dismissed-list discipline above. (cheaper-inference/OmniRoute `AGENTS.md:392`, Hard Rule 14)

**Re-grade findings by effect, not by the spec's silence.** A finding's grade is what a reasonable person using this software gets if it ships — not whether the spec names the input that triggers it. A reviewer who set Minor because the spec was silent graded the spec, not the effect.

- Bad: Minor — "the spec doesn't cover this input." Good: Important — "a user hitting this input gets silent data loss; the spec's silence is the gap, not the grade."

**Score lock-ordering findings by reachability.** A lock-ordering or deadlock defect blocks review only when bounded input can stop shared progress; otherwise file it as a concurrency defect to fix, not an availability finding.
- Why: an unreachable deadlock is a bug, not an outage. Grading it as availability noise teaches authors to discount the next real one.
- Bad: High — "locks acquired in inconsistent order" with no path from input to the ordering. Good: "inconsistent lock order between A and B; no bounded input reaches both — file as a defect, not a blocker." High only when a bounded request sequence can wedge shared progress; externally reachable operations acquiring locks in inconsistent order are always worth the finding — the question is only whether it blocks the review.
- Boundary: holding locks across callbacks or blocking I/O is worth flagging either way — the grade is what differs. (cloudflare/security-audit-skill `MEMORY-SAFETY-AND-BINARY.md:47-48`)

**Correlated reviewers are not independent evidence.** "Independent reviewers flag the same issue" counts only when the reviewers are actually independent — different models, different prompts, different angles. Two instances of the same reviewer agreeing is one signal wearing a trench coat; discount it accordingly and say so.

- Why: parallel agents share a model, training, and blind spots — their agreement measures the blind spot's consistency, not the finding's truth.
- Boundary: treat N correlated agreements as one signal. Correlated agreement still beats a single opinion for typos and mechanical issues; the discount applies to judgment calls, where shared blind spots live.

Agreement across *different* reviewer angles — security vs quality, different prompts or different tools — earns weight the correlated case doesn't: independent angles sharing a blind spot is the rare case, not the common one. When two angles disagree, resolve it with your own judgment; don't average them.

**Exclude speculative optimization from review; falsify claimed speedups.** Speculative optimization is out of scope — not a finding, not even an optional suggestion or question. When a change claims a performance win, try to falsify it — zero-copy, unchanged behavior, faster execution, no new dependencies — and rate counterexamples by impact. A demonstrated performance regression grades as Medium under §2's severity scale.
*Why: unfalsified "faster" claims ship regressions disguised as wins. The bar is asymmetric on purpose: speculative optimization is noise, a demonstrated regression is real.*
*Bad:* "this could be faster with a cache" as a review suggestion, or "2× faster" accepted on the author's word.
*Good:* the claimed speedup survives an attempt to falsify it, or the review says so and moves on; a measured regression lands as Medium.
*Boundary: a hypothesized future regression from a change that never touches the hot path is the speculative case and stays out — the finding needs a demonstration, not a hunch. The exclusion covers the speedup claim, not the correctness risk: an unjustified cache's staleness risk, or a whole-input fallback with no justification, is still a CODE-QUALITY.md §10 finding — the review questions the justification, not the speed.* (biomejs/biome `.agents/skills/biome-code-review/SKILL.md:79, :105, :156`)

**Review metric changes against the telemetry checklist — registration, duplicate registration, label cardinality, and the impact of renames on dashboards and alerts.**
- Why: a metric change is a contract change with consumers the diff doesn't show — the review is the only place the dashboard and alert queries get checked, because the code change itself compiles fine either way.
- Bad: a renamed metric merged with no dashboard or alert query checked — every alert on the old name goes silent. Good: the rename lists every dashboard and alert query that references the old name, updated in the same change.
- Boundary: the checklist fires on adding, renaming, or re-registering a metric — not on touching code that merely reads one.

---

## 7. Evidence integrity

**A check that cannot fail does not count as a check.** A test whose assertion holds whether the guarded code works, is broken, or is deleted provides no regression protection, however green it runs. Before offering a test as evidence for a guard, break the guard and confirm the test goes red.

Two traps, both hit while proving this rule:

- **A mutation that changes bytes has not necessarily changed behavior.** Replacing a command with a no-op that produces the same output looks applied and proves nothing. Confirm the mutated build behaves differently on a canary input before concluding a test "stayed green".
- **Redundant match paths mask mutations.** Where two independent code paths can produce the same verdict, mutating one leaves the other answering. Mutate all of them, or the result is a false negative.

**A self-attested completion counts as UNMET.** A completion claim supported only by the agent's own assertion is not evidence — it ranks *below* an openly declared gap, which at least is accurate about where the work stopped.

A Testing assessment that reports "suite passes" without having established that the relevant assertions discriminate has reported an execution, not a verification. State what was run, what it returned, and — for anything guarding a security or correctness boundary — what happens to it under mutation. A ticked checkbox whose evidence line still reads `pending` is worse than an empty box: proving a command ran and matched expected text is strictly weaker than proving the check discriminates.

**Rank checks by circularity.** "Can the agent pass this check with code that doesn't work?" Require at least one non-circular (external) check per gate.

- Why: a check the agent can satisfy with broken code is a self-attestation in disguise; external checks are the ones that can't be gamed from inside.
- Boundary: generalizes WORKFLOW.md's "acceptance tests are external truth" beyond acceptance tests — it doesn't replace it.
- Verdict: the Testing assessment names the external check — a gate whose evidence lists no external check fails §8.

## 8. Failure criteria

**The review fails on any of:**

- A required domain was skipped
- Any finding lacks a `file:line` reference or an Evidence field
- Evidence does not materially support the finding claim
- A `SPECULATIVE` finding is marked `Blocking: true`
- No Testing assessment, or a Testing assessment offering a non-discriminating test as evidence for a guard
- A gate whose evidence names no external (non-circular) check
- A completion claim presented as verified with no command and no output behind it
- An absence or attribution claim stated without the scope actually searched, as the command
- No Opposition review (where the tier requires one)
- Repo mutation during review without explicit user request, except temporary guard/planted-defect mutation reverted and verified clean (TESTING.md)

## 9. Remediation

**An *independent* reviewer identifies and recommends; it doesn't remediate unasked.** When you're reviewing your own diff, fixing your own findings is the job.

**Critical, High, and Medium findings enter exactly one fix pass; Low and Info never do.** A Medium is fixed before merge unless the operator (human) explicitly defers it with the reason recorded — an agent never self-defers a Medium. Low/Info go to the deferred ledger (the run ledger under `.mstack/`, or the PR disposition report when there is no run dir) as deferred — they never block, never become rulings, and never enter the fix pass. There is no second fix pass: a fix pass that isn't green at the end isn't over, and a finding you decline to fix is a recorded decision with its cost (WORKFLOW.md "Recorded decisions"), not a quiet drop.

- Why: every Low/Info pulled into the fix pass is a test, a fix, and a suite run nobody asked for — the pass sprawls until the review never closes. Mediums are the opposite default: real defects at contained risk, cheapest to fix while the diff is open.
- Boundary: a Low/Info that keeps reappearing across reviews is misgraded, not deferred — re-grade it by effect (§6.5) instead of carrying it forever.

## 10. Scale the ceremony to the diff

**Not every diff earns all ten sections.** Match the review's weight to the change's blast radius — the trigger is what the change can break, not its line count.

**Keep the change reviewable: one concern per PR, ~400 lines as the split heuristic.** Past ~400 human-read lines, split the change — stacked or sequential PRs. Smaller diffs earn faster, closer reviews. (PatrickJS/awesome-cursorrules `rules/ai-agent-specialist.mdc:46-47`)

- Why: reviewer attention is the scarce resource; oversized diffs get skimmed, and skimmed diffs ship bugs.
- Bad: one 900-line PR mixing a feature, a refactor, and a dependency bump. Good: the feature ships at 300 lines; the refactor follows on top.
- Boundary: generated code, mechanical renames, and vendored files don't count — count lines a human must actually read. Blast radius, not line count, still sets the review's ceremony (this section's rule above); the cap is the producer-side heuristic for keeping a diff reviewable, not a review-weight rule.

Evidence-only tasks (re-captures, re-runs) get ceremony scaled to the decision they gate, not to a diff that doesn't exist.

- **Trivial (no behavior change — comments, renames, formatting, config value bumps):** one pass confirming the change is purely mechanical; a verdict and one line saying what you checked. No finding schema, no opposition review.
- **Small (one concern, typically 1–3 files):** cover only the domains the diff can affect — §1's conditional logic applies to the whole review, so skip domains the change can't touch. Findings still use the schema, but the report may be a short list. Opposition review is a paragraph answering the four questions briefly, not four essays.
- **Large or risky (multi-file, behavior change, or anything touching auth, money, data loss, or security boundaries):** the full standard, no shortcuts.

A 5-line auth change gets the full treatment; a 200-line rename gets the light one. When in doubt, go heavier and say why.

| Thought | Reality |
|---|---|
| "It's only N lines" | Blast radius, not line count, sets the ceremony — a 5-line auth change gets the full treatment. |
| "When in doubt, keep it light" | When in doubt, go heavier and say why. |
