# values.md — magic-number SSOT

Every magic number mstack uses lives here as a named entry. Runbooks,
skills, and the hub reference values **by name** (`per
values.md#mars-law.interval`) and never inline a literal. The only
literals allowed are structural ones listed under `## Allowlist`.

Enforcement: `scripts/check-values.sh` fails any file that uses an
undeclared digit+unit literal (seconds/minutes/rounds/retries/times/x)
not declared or allowlisted here. Other numerals are governed by the
prose rule above, not the lint — declare or allowlist them here anyway. Values not yet pinned are marked
`TBD (set when the runbook that owns it is written)` — the lint tolerates
explicit TBD markers.

### mars-law.interval
Value: 120
Unit: seconds
Why: Sleep between bot-review re-fetches. Long enough for the reviewer to post, short enough to keep the loop tight.
Used-in: bot-review-loop.md

### mars-law.flatten-rounds
Value: 2
Unit: rounds
Why: Stop the recheck loop when the review count is unchanged for 2 consecutive rounds — the "Mars law" stop condition that ends the loop instead of polling forever.
Used-in: bot-review-loop.md

### mars-law.low-only-rounds
Value: 2
Unit: rounds
Why: Stop the recheck loop when 2 consecutive reviews carry findings and every finding is LOW severity — the bot's remaining signal is cosmetic; disposition the LOWs and close instead of polling for a silence that may never come.
Used-in: bot-review-loop.md

### mars-law.max-rounds
Value: 10
Unit: rounds
Why: Hard cap on rechecks in one bot-review run. At the cap the loop stops polling, dispositions what has arrived, and ends as a confident-stop with the recheck log as evidence — the loop never runs unbounded.
Used-in: bot-review-loop.md

### bot-loop.class-floor-cap
Value: 8
Unit: fix rounds
Why: Class floor for bot-review fix loops (ruled 2026-12-19): after round 1, fix only real-defect/HIGH/MEDIUM findings and batch LOWs instead of chasing them round by round; 8 fix rounds is the hard backstop, then stop and report. The floor stops LOW-chasing; the cap only bounds the loop.
Used-in: bot-review-loop.md

### heartbeat.interval
Value: 300
Unit: seconds
Why: Outer-loop condition poll for the overnight orchestrator's wake design. The inner bot-review loop already polls tighter at mars-law.interval (120s), so the heartbeat stays the slower portable baseline.
Used-in: overnight-orchestrator.md

### flake-retry.count
Value: 1
Unit: fresh builds
Why: One fresh build on a suspected CI flake, never a blind job retry. An identical second failure reclassifies the failure as real instead of burning more retries.
Used-in: bot-review-loop.md

### eval.run-floor
Value: 5
Unit: interleaved runs
Why: Minimum runs for a trustworthy measurement (median + range). Fewer runs cannot separate signal from run-to-run noise.
Used-in: measurement-eval.md, skills/validate/SKILL.md, skills/measure/SKILL.md

### router.simulation-count
Value: 5
Unit: fresh router simulations
Why: Router prose fails ambiguously — identical hub text has produced divergent routes across blind routers, so one clean pass proves little. Five fresh routers make a divergent reading likely to surface while keeping the gate cheap enough to run on every hub or Layer-2 edit; the same signal-from-noise floor as eval.run-floor, applied to routing instead of measurement.
Used-in: runbooks/skill-authoring-run.md (simulations run against references/routing-fixtures.md)

### correct-mining.class-threshold
Value: 2
Unit: occurrences
Why: A mistake class counts when seen twice. One occurrence is an anecdote, not a rule — and not a basis for a new check.
Used-in: skills/correct/SKILL.md

### audit-tick.interval
Value: 3600
Unit: seconds
Why: The spec mandates an hourly audit tick with runbook re-read as the anti-drift mechanism for the overnight orchestrator. Judges progress by side effects only.
Used-in: overnight-orchestrator.md

### intake-gate.max-question-rounds
Value: 1
Unit: rounds
Why: The hub asks at most one batched round of questions before proceeding. More rounds turn the gate into an interrogation.
Used-in: hub.md

### intake-gate.desire-question-cap
Value: 4
Unit: questions
Why: The desire arm asks one question per turn; the cap bounds elicitation so aiming never becomes an interrogation. At the cap the hub parks with what it learned instead of dispatching research on an unnamed deliverable.
Used-in: hub.md

### interrogate.min-reviewers
Value: 2
Unit: independent reviewers
Why: Adversarial review needs at least two independent perspectives (different model families when available). One reviewer is an opinion, not a red team. Scopes to the interrogate skill only — deep-work's adversarial gate is a distinct single-adversary mechanism with its own caveat vocabulary.
Used-in: skills/interrogate/SKILL.md

### growth-governor.occurrences
Value: 2
Unit: occurrences
Why: A new skill is admitted only when the same failure shows up twice. Guards the skill list against accretion by enthusiasm.
Used-in: skills/reflect/SKILL.md

### deep-work.state-lines
Value: 90
Unit: lines
Why: `state.md` merges the old pinned head and progress file — status, task, slug, phase, next, blockers, files, token one line each, then open items and per-lane verdicts. Rewritten in place, never appended — the line budget forces summarization instead of log growth.
Used-in: runbooks/deep-work.md

### deep-work.tombstone-lines
Value: 15
Unit: lines
Why: A finished run compresses to status, conclusion, deliverable pointers, surviving constraints, date. Nothing more needs reading.
Used-in: runbooks/deep-work.md

### deep-work.lane-max-attempts
Value: 3
Unit: attempts
Why: A lane that fails three attempts is not unlucky — the brief or the approach is wrong. Escalate instead of burning more attempts.
Used-in: runbooks/deep-work.md

### deep-work.gate-rereview-budget
Value: 2
Unit: re-reviews
Why: A phase gate gets one initial review plus two re-reviews. Past that, the disagreement is about risk tolerance, not evidence — record the residual risk and ask the operator.
Used-in: runbooks/deep-work.md

### final-gate.test-ratio-tripwire
Value: 1.5
Unit: x
Why: Test code (excl. fixtures/support) past ~1.5x the runtime it covers trips a bloat alarm at the final gate — tripwire, not gate. Evidence n=1 (2.49x bloated vs 1.13x lean, same project); starting heuristic, recalibrate per suite.
Used-in: runbooks/final-gate.md, principles-distilled.md

### ceremony-cap.design-minutes
Value: 15
Unit: minutes
Why: A prototype from a pinned spec earns at most a one-page design pass. Past this cap, design is ceremony displacing the build it was meant to de-risk.
Used-in: hub.md, runbooks/deep-work.md

### ceremony-cap.first-code-minutes
Value: 20
Unit: minutes
Why: First code plus a first red test must exist soon after dispatch on a pinned, fixture-testable, reversible prototype. No code by the deadline means process has replaced progress; interrupt and build directly.
Used-in: hub.md, runbooks/deep-work.md

### how.explorers
Value: 2-4
Unit: parallel explorers
Why: A subsystem question splits into distinct angles; fewer than 2 is a single read, more than 4 overlaps angles and teaches nothing twice.
Used-in: skills/how/SKILL.md

### handoff.note-words
Value: 600
Unit: words
Why: A delete-once handoff note is a screenful bridge, not a plan — practitioner caps run ~300 tokens to under a page, with 1,000-2,000 tokens as the dense-history ceiling. 600 words sits between: enough for decisions/dead ends/verification, small enough that bloat cannot degrade the fresh session. Over budget means living plan document.
Used-in: skills/write-handoff/SKILL.md

## Allowlist

Structural literals that are not magic numbers. The lint ignores these;
each carries its reason so the list stays honest.

- "ten runbooks" — the runbook file count; structural, not a tuned threshold.
- "step 1" (and other step numbers) — document numbering, not a quantity.
- the version string (e.g. "v0.0.1") — the version string, not a measurement.
- "3 times" — small fixed procedural counts in prose, not tuned thresholds.
- "30 min" — Claude Code Monitor's per-arm cap, an external product limit cited in HARNESS.md; not an mstack tunable.
- "2+ reviewers" / "More than 5 Act Ons" — interrogate's consensus and filter thresholds, stated in the skill; prose-governed, outside the digit+unit lint.
- "3–5" trigger-shaped prompts — skill-authoring-run's probe count; prose-governed.
- "128 bits" — deep-work resume-token entropy floor; prose-governed.
- "top 3–5" — verify-app's starting feature count; prose-governed.
- "10 minutes" — hunt-bugs default per-class time-box, stated in the skill (both copies); prose-governed.
