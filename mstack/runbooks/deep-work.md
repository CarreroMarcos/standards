---
name: deep-work
description: >
  Use when substantial work needs doing through delegated subagents: brief fixers,
  verify their output against real state, adversarially review it — pinned to a
  different model family when the harness supports per-subagent pinning — and
  reconcile the results. Harness-neutral — any codebase, any harness with subagents.
---

## Exit predicate

The run ends when every lane's artifact is verified against real state, the
adversarial gate has passed, its residual risk is operator-dispositioned, or the
tier's explicit gate skip is recorded (see Phase gates), and
the state directory is tombstoned. A lane no one verified is not done — it is
open, no matter what its worker reported.

Reply Gate vocabulary: `pass`, `findings-routed`, `pass-with-caveat`, `residual-risk dispositioned`, or `tier-skip recorded` — every value names a gate outcome above.

Worked example: `runbooks/examples/deep-work-fix-import-cycle.md`.

## Requires

- A harness that can spawn subagents (`HARNESS.md` §1 translates the verbs below). When the harness cannot, the no-subagent degradation rule applies — the run still works, with roles played as separate passes.
- `values.md` for every tunable below — no inline numbers.
- `principles-distilled.md` for the steering vocabulary.
- For test-writing lanes only: the external `standards/TESTING.md` §4, §9, §12 — declared dependency, loaded by those lanes; other lanes never reference outside `mstack/`.

## Inputs

- **Goal** — the objective plus its checkable done-condition. A duration is not a finish condition.
- **Lanes** — the units of work, or nothing: the orchestrator decomposes the goal into lanes when none are given.
- **Model constraints** — which model families the harness offers. Stated as constraints ("adversary differs from fixer"), never as slugs.
- **Holds** — what stops the run: merge authority, destructive scope, anything the operator must decide.

## The contract

**The orchestrator is a scheduler, not a worker.** It plans, dispatches, and reconciles — it never implements. When the orchestrator catches itself writing the fix, it stops and briefs a fixer instead (`least-agency`: deterministic dispatch decides deterministic things; the orchestrator's judgment is spent on routing, not doing).

Bad: the orchestrator notices a typo in the fixer's diff and corrects it inline.
Good: the orchestrator re-briefs the fixer with the typo location and the acceptance check, and the verifier confirms the correction.

## Phase checklist and ceremony tiers

This runbook has no numbered steps; this checklist is what the hub copies verbatim. Name the tier in `state.md` (`tier:`) before dispatch and in the Reply at Close.

- [ ] Ground: goal, done-check, run-level seam criteria, tier, state directory
- [ ] Design gate: adversary pass when the tier requires it, explicit skip otherwise
- [ ] Dispatch: verification plan (Tier 2/3), Grill per lane, briefs, pilot before fan-out
- [ ] Verify: verifier per lane against real state, synopsis-as-test, judgment-call diff
- [ ] Adversarial gate: findings routed or pass recorded with coverage
- [ ] Close: residual disposition, tombstone, Reply

**Tiers bind gates to blast radius.** Tier 1 (worst case a reverted edit): Ground, Dispatch, Verify, Close — that path, with the design and adversarial skips recorded in `gate.md`, is Tier 1's completion; no disposition is owed for a recorded skip. Tier 2 (multi-file or stateful, nothing irreversible): every phase, design gate per its trigger in Phase gates. Tier 3 (irreversible or external side effects): every phase, design gate mandatory, residual disposition before any irreversible step. A skipped gate with no `gate.md` entry is a gate that silently did not happen.

**Ceremony cap — pinned-spec prototypes skip the design gate.** When all three predicates hold — spec pinned, behavior fixture-testable, work reversible — route straight to build lanes: no design gate, any design note capped at one page and `values.md#ceremony-cap.design-minutes`, adversary reviews the built diff rather than a design document. Record the three predicates and the skip in `gate.md`. A heavier-model escalation on this route requires a named unsettled decision in the brief; unnamed judgment is not a predicate. Bad: an audit-fixed prototype gets a design artifact, adversary gate, rewrite, and re-review before code. Good: build lane starts, adversary attacks the resulting diff.

## Roles

Every delegated role is a triple: what it does, what it may do, and when to use it. Permissions are explicit — who may spawn and who may not is a rule, not a convention. A role that never spawns keeps delegation trees bounded.

### fixer

**Job:** takes a brief, produces a diff plus a rerunnable check. Headless mechanical implementation.

**Hard constraints:** never verifies its own work. Never spawns subagents. Runs only the validation the orchestrator assigns — never broadens it. Reports validation results and skips accurately, with reasons for every skip. **Synopsis-as-test:** executes every command exactly as written in the design/README synopses it ships — a synopsis that fails as written is a defect, even when the test suite is green. A synopsis carrying placeholders, destructive or irreversible effects, credentials, network calls, or state the lane does not hold is never executed to prove the point: report it as an unexecutable-as-written finding with the blocking element named, and substitute only values the brief supplies. Names every judgment call that changes observable behavior in the report; an unnamed behavior change is a finding, not a footnote. Does not act as a reviewer.

**Permissions:** write to the lane's working files. May-not-spawn.

**Delegate when:** the work is mechanical implementation against a clear brief.

**Don't delegate when:** explaining the task to the fixer costs more than doing it directly, or the work is tightly integrated with the orchestrator's current context.

**Rule of thumb:** can the brief stand alone, read cold? → fixer.

### verifier

**Job:** runs the fixer's check against real state and reports what the state showed.

**Hard constraints:** never trusts the fixer's summary. States the check's falsification condition — "what observable outcome would make this check fail?" — *before* running it. A verifier that cannot state the condition does not run the check (`falsifiable-tests`: a check that cannot fail does not count). Diffs the fixer report's judgment calls against the design: a call that changes observable behavior beyond the design is a finding routed back, never absorbed as a footnote. Every must-not-flag probe carries a paired must-flag twin, and the verification names the sibling path each twin does not cover — a twin on one path masks a missing twin on its sibling — one must-flag case per must-not-flag case; silence proves cleanliness only when the twin proves the instrument still fires. A verification whose negative probes lack twins is an unstated falsification condition: the verifier does not run it — it goes back for a fix to the brief. When the check is a test suite, completion means every *credible* mutation caught — credible meaning the mutated input or failure has a real producer (CODE-QUALITY's credible-failure rule) — with every accepted miss named in the report. Exhaustive mutation coverage is not completion; it is how suites bloat.

**Permissions:** read and execute checks. Never modifies the artifact under review. May-not-spawn.

**Delegate when:** a fixer's output needs independent confirmation against real state.

**Don't delegate when:** the check is trivially observable by the orchestrator in one read.

**Rule of thumb:** the fixer says "done" — the verifier asks "prove it," against the files, never the report (`orchestrator-verifies`, `prove-completion`).

Bad: verifier runs the fixer's test script, sees green, reports "verified."
Good: verifier states "this check fails if the migration leaves orphans — I will count orphans before and after," then runs it and reports the counts.

### adversary

**Job:** attacks the fix's reasoning, not its output. Finds what friendly review would miss.

**Hard constraints:** read-only — advises, never implements (`model-proposes-never-authorizes`). Acknowledges uncertainty when present. Prefers simpler designs unless complexity clearly earns its keep. Model family: when the harness supports pinning a model per subagent, pin the adversary to a model family different from the fixer's. When it does not, spawn the adversary as one of the harness's general subagents and log `caveat: single-family-adversary` on the gate verdict — never silent. A "no findings" report is valid only with stated coverage.

**Permissions:** read-only. May-not-spawn.

**Delegate when:** the change carries judgment calls, a fix survived two failed attempts, or the blast radius is wide.

**Don't delegate when:** the change is mechanical with no judgment calls — the verifier suffices.

**Rule of thumb:** would a smart skeptic change this decision? → adversary.

### researcher

**Job:** answers one bounded question with evidence, grounding the lane before implementation.

**Hard constraints:** reports findings with sources — never recommendations disguised as findings. Ranking by testability or novelty alone, against the brief's desire criteria, is a brief defect — return it for a rewrite (brief fields: Dispatch). Timeboxed by the lane's brief; a researcher that keeps digging past the question is re-briefed or recalled.

**Permissions:** read-only. May-not-spawn.

**Delegate when:** the lane needs grounding — unknown APIs, unfamiliar code, unclear constraints.

**Don't delegate when:** the orchestrator already holds the facts.

**Rule of thumb:** "I need to know X before deciding" → researcher.

### synthesizer

**Job:** merges competing outputs for one brief — chooses the best approach, grafts what ports, and improves on it. Reports consensus level, agreed points, disagreements with their resolution, and remaining uncertainty. Applies the convergence rule in Dispatch. Notes failed or timed-out lanes instead of omitting them.

**Hard constraints:** never pastes mechanically. "Don't just average responses — choose the best approach and improve upon it."

**Permissions:** write to the synthesis output. May-not-spawn.

**Delegate when:** two or more fixers produced competing outputs for the same brief.

**Don't delegate when:** a single lane produced the output — the orchestrator reconciles directly.

**Rule of thumb:** multiple candidates, one brief → synthesizer picks, grafts, and improves.

## State

All run state lives in a run-scoped directory under `.mstack/` that the operator names — never outside `.mstack/`. When the operator names no directory, use `.mstack/runs/<slug>/` (state file `.mstack/runs/<slug>/state.md`) derived from the goal, log it as an assumption, and surface it in the Reply. A run directory is never shared: when the slug directory already exists, suffix `-2`, `-3`, … until unique.

**File budget: five files.** A run directory holds at most:

- **`state.md`** (≤ `values.md#deep-work.state-lines` lines, rewritten in place, never appended): `status:`, `runbook:`, `task:`, `slug:`, `tier:`, `phase:`, `next:`, `blockers:` — one line each. `files:` — one-line index of the run directory's artifacts. `token:` — a fresh `resume-token`, unique per park, at least 128 bits, and unguessable to anyone who cannot read the run directory (never a counter, timestamp, or slug-derived value), written here and into the `parked:` note whenever the run parks; a resume note without the matching token is unverified. Then: open items, one-line verdicts per lane. Mid-run, on any conflict between state shapes, `state.md` wins. The orchestrator keeps this current; it is the first thing read on resume. The final rewrite is the tombstone (see ## Tombstone).
- **`ledger.tsv`** — one row per dispatch, lane completion, gate, recovery, finding, action, and verdict — written by the orchestrator, never by workers. A debugging session owns its own run directory's ledger outright — there is no separate orchestrator, so its rows are not foreign writes and never trigger the contention rule. Evidence is a command or a SHA, never prose. Attempt rows carry a verdict from the fixed vocabulary `RED` / `GREEN` / `VOID` — a voided row is appended, never rewritten. Dispatch rows carry t_start; the row that closes an interval carries t_end (lane completion, gate close, kill or respawn, contention events with an opening row, tombstone/report); tokens and cost land on completion rows when the harness exposes usage, else literally n/a — named as unobserved, never blank. Timebox evidence is t_end − t_start against the brief's timebox; a lane that cannot show its wall-clock cannot claim it stayed in budget.
- **`gate.md`** — one entry appended at each gate close: verdict, evidence, caveats. At resume, the gate entry wins for dispositions — a disposition is what the gate that made it recorded. A re-review appends a new entry to this same file, never a new file.
- **`evidence/`** — only for outputs too large for a ledger row, referenced by path, never pasted. Often empty.
- **`decisions.tsv`** — the `show-work` decision log, present when the run invokes show-work: one row per decision in show-work's format, written by the orchestrator. A sanctioned member of the run directory, not a budget violation.

Five rules keep the budget (measured: a 90-file audit corpus carried 69% of its bytes as redundant snapshots; a 4-file test run cut state files 70% with better auditability):

1. **SHAs, not snapshots.** Never copy a file git already versions — record `git rev-parse HEAD` before and after instead.
2. **Rows, not reports.** One ledger row per finding, action, verdict — never a per-item `.md` file.
3. **State lines, not narrative logs.** Rewrite `state.md` in place; append to the ledger. Prose logs are never read back.
4. **Commit the fix.** The fix lives in git; the run directory points at SHAs. Evidence that isn't committed isn't replayable.
5. **Evidence by command, not by copy.** `git diff <sha>..<sha>`, never a pasted diff file.

A restored or superseded state file carries its correction in place — one line at the top: NOTE: superseded, see <incident record> — and the named record must exist in the run's evidence; a NOTE that names nothing is itself a finding. The correction lives in the incident record; the pointer just makes it findable from the scene.

**Resume chain:** on resume or after compaction, read one chain — `state.md`, then `gate.md`, then `decisions.tsv` when the run has one, then the `evidence/` paths the ledger references. Nothing else. On a note-borne resume, the `token:` in `state.md` must match the `parked:` note's token; on mismatch, the note is unverified — clarify, don't resume. Bounded recovery by construction. A torn update heals on the next orchestrator write — no mtime forensics.

**Orphan-lane containment on resume.** A restart kills the orchestrating conversation, not its server-side lanes. After reading `state.md`, before any write or dispatch, run three checks: `git log` for commits past the last SHA the ledger records, `git status` for dirty files no lane row accounts for, and run-directory files newer than `state.md` itself. Any hit = a foreign writer may be live: snapshot the run directory and the dirty diff into `evidence/orphan-snapshot/` before touching anything; a surviving lane's work is evidence, not trash. Kill only processes attributable to the run (spawned by its lanes, working in its paths); an unattributable writer parks the run and goes to the operator — never kill on suspicion. Contract/spec amendments by a foreign lane are proposals, never governing text: only an orchestrator disposition adopts or rejects them, recorded in `gate.md` (created for the disposition when the run has none yet). Containment is fix-forward, append-only — never reset against a live writer, never delete or overwrite what you did not write.

## The Grill — per-lane intake

Before dispatching any lane, answer all seven. A lane dispatched without a Grill is an unbriefed worker — recall it and grill it.

1. **Goal:** what is this lane trying to accomplish?
2. **Success criteria:** how do we know the lane succeeded — stated as observable state, not effort? The run's pre-registration (pinned at the grounding gate) answers the four seam questions once — wrong actor, stale artifact, failure/retry state, deletion/exclusion after the fact; a pin with no failure-state criterion is incomplete. A lane that changes state or behavior names which seam criteria it carries in its brief; read-only lanes are exempt and say so. Pre-registration narrows attention as well as focusing it; the seams are where unpinned defects live.
3. **Success type:** one of `test`, `build`, `lint`, `command`, `file-exists`, `review`, `manual`. Named up front, never inferred after the fact.
4. **Execute role:** usually `fixer`.
5. **Verify role:** named separately from the execute role — usually `verifier`, `adversary` for judgment-heavy lanes.
6. **Max attempts:** `values.md#deep-work.lane-max-attempts`.
7. **Context files:** what the lane must read before starting.

**Escalation:** every lane names its escalation path before iteration one — what reaches the human, and on what trigger. Manual gates never auto-resolve: a gate waiting on a human stays waiting until the human answers (`loop-contract-first`: the contract is fixed before the loop runs).

## Dispatch

**Verification wiring at build start — before any brief pins verification.** Tier 2/3 runs load the `verification-planning` skill first: claims, evidence path, and budget are designed before code and before briefs, not reconstructed at Verify. Tier 1 skips it, named in `gate.md`, never silent. Mechanical means no behavior change — rename, format, move, comment — and only mechanical lanes skip on that ground; a fixer lane writing behavior is never mechanical for this rule, whatever its job description calls it. Behavior-writing fixer lanes load the `tdd` skill and follow its skip contract; a skip's one-sentence reason and substitute check are named in `gate.md`, and the verifier confirms the substitute can fail — falsification condition stated, red witnessed or mutation planted — before the gate closes. An ordering-shaped change — races, retries, redelivery, stale writes, a state machine — routes through the `formal-verification` skill at any tier, design gate or not, under the excuse bar in Phase gates. Ceremony scales with blast radius: a typo fix earns none of these skills.

1. Brief one lane per worker with the lane brief template — goal, scope, context, standards to read (the files and sections the lane must load before starting — `standards/TESTING.md` §4, §9, §12 for a test-writing lane), acceptance, seam criteria carried (or read-only exempt), desire criteria and exclusion list when the hub's desire arm fired, the exact verification, timebox, forbidden actions, report shape (with the output path), standing rules. A brief with a blank field — or an internal contradiction, two statements that cannot both hold — goes back for a rewrite. **Briefs name behaviors and a maximum test count, never test names** — a brief that enumerates tests pre-decides the suite's size, and the fixer implements the list literally (`standards/TESTING.md` §12).

2. **Ceremony-cap deadline.** On the pinned-spec route, the dispatch ledger row's t_start starts the clock: first code and a first red test exist by `values.md#ceremony-cap.first-code-minutes`, or the orchestrator interrupts the lane and builds directly as the named exception to scheduler-only orchestration, recording the interrupt and evidence in `gate.md`. Extending design, gate, or re-review past the deadline is a process failure, not diligence.
3. **Pilot before fan-out.** Run one lane through the whole path first when the brief shape is novel. When the pilot stalls on an unclear field, fix the brief — never the worker.
4. Probe worker liveness on a cadence tighter than the lane's timebox. A worker with no output and no state change across a full probe window is dead: kill it and respawn fresh with the same brief — never inherit a dead session's confusion. On continued silence after respawn, narrow the scope before the next attempt. Record every probe verdict as a per-lane status line in `state.md` — one slot per lane, current verdict only, overwritten in place (running / silent / dead), never a log. On resume, a lane with a dispatch record and no completion record is dead — the resumer does not consult anyone's narrative about it. When there is no probe window — dispatch blocks until the worker returns, or the lane runs as a same-context pass under the no-subagent degradation — the probe degrades to an artifact check: on return, read the output path named in the lane's brief; an empty output or a missing artifact is the dead-worker signal, and the respawn rules above apply unchanged.
5. Retry by mode, never by hope: stall → probe, respawn with the same brief, then narrow on continued silence; flake → exactly one fresh attempt, then the failure is real; conflict → pause and report, never force through. A finding already dispositioned is never re-litigated.
6. When a lane surfaces a mid-run discovery, the discovering lane owns it: scope the surprise, report it at the next checkpoint, hold scope steady until the orchestrator re-briefs. Discoveries never silently expand the run.
7. Probe for contention at every dispatch and every liveness probe: a change in the run directory your run did not write — a new file, changed content, a foreign instrumentation row — is evidence of a concurrent writer. In the no-probe-window degradation (step 4), the contention check rides the return-time artifact check. On contention, migrate: move your run's ongoing state to a fresh suffixed directory (per ## State) and continue there, leaving the other writer's files read-only and untouched; the migrated directory is the run's directory of record from the split onward — parks written after it name the migrated state file. Record the split in `state.md` and the Reply. Never delete or overwrite what you did not write.

**Convergence is not evidence until its source is named.** Whoever merges parallel lane outputs — the orchestrator reconciling researcher lanes, or the synthesizer merging competing fixers — states before weighting convergence whether it is independent evidence or a shared-criteria artifact: lanes ranked by the same criteria converge by construction, and that convergence proves the criteria, not the answer.

### Race shape

Partition is the default fan-out: disjoint lanes, one owner each. A **race** — several workers on the same brief, competing outputs — is declared before spawn, never improvised after results land: name the selection rule up front (`first-pass` stops at the first verified pass, `rank-all` waits and ranks every candidate, `best-of` synthesizes from the field). A selection rule chosen after seeing outputs is cherry-picking with extra steps. Measurement lanes in a race pin the exact SHAs and method in the brief; a result that does not record both is dropped and respawned once, and if the respawn also omits them it is recorded as a gap — a gap is not a pass, and no winner is picked from unrecorded runs.

### Arena bakeoff

For shape-locking decisions only — the choice is expensive to reverse and candidates genuinely differ — run an arena instead of a single `architect` skill pass. The orchestrator writes a short rubric (a handful of criteria) before dispatch and keeps it hidden: candidates see the task, never the scoring. The judge is vendor-separated from the parent that framed the task, stated as a family constraint, never a model slug; when the harness cannot separate vendors, the verdict carries that caveat, same as the adversarial gate. Read the field as signal: convergence across independent candidates is consensus worth shipping; wild divergence means the task is under-specified — reframe and re-run, never average the candidates into a compromise none of them argued for. The synthesizer then picks a base and grafts what ports from the losers. An arena costs N× a single pass; a reversible choice never earns it.

## Lane completion

A lane is complete only when the orchestrator re-reads the lane's named report artifact (the brief's output path) from disk and finds its first line — and that first line IS the lane's one-line conclusion. Fixer diffs and check output carry no first-line requirement; the report artifact does. Reading the worker's report is not completion; reading the artifact is (`prove-completion`: no completion claim without fresh evidence). A dead lane's output is completed by nobody: on resume the resumer records only what the checks showed, on the run's verification and gate artifacts, marked resumed-by <context> — the resumer verifies, never authors the lane's output.

**Fixer output contract** — the report artifact's first line is its one-line conclusion; every fixer report then carries all three, in order:

- `<summary>` — what was done, in two sentences or fewer.
- `<changes>` — file: description, one per changed file.
- `<verification>` — what was run, what resulted, and every skip named with its reason. A skip without a reason is an open item, not a pass.

When a dead lane's checks are scripted and cheap — re-runnable in one command by the resumer — the resumer runs them, falsification condition stated first, instead of re-dispatching a worker to roll the mortality dice again; this is the scheduler verifying, not implementing. When the same context both runs the checks and reviews the gate, the verdict carries caveat: resume-verifier-equals-reviewer — never silent. The twin requirement applies to resumed verification too: a re-run whose negative probes lack twins does not count until the resumer supplies the twin or records its absence as a caveat on the verdict.

## Phase gates

A gate is mandatory after each phase the tier requires; a tier-skipped phase gets its explicit skip entry instead. The gate prompt carries: the phase goal, the changed paths, the validation evidence, the check designs (how each validation was performed, not only what it output), the specific decision or risk under review, and the attempt counter (`Gate 2 — review attempt 2 of 3`). Each gate's decision lands in `gate.md` — one entry appended at gate close: verdict, evidence, caveats.

- The grounding gate's record pins the run's expected end-state and its seam criteria (The Grill #2) as a literal falsifiable expectation — exit 0, or exit 1 with exactly these findings, or the done-check's literal equivalent — and every later gate and the final verdict check against that pin. A pin that narrows or contradicts the operator's done-check goes back to the operator — a gate decision re-scopes the run only within the done-check's frame. Changing the pin is a new gate decision, never a quiet edit.
- At most `values.md#deep-work.gate-rereview-budget` re-reviews per gate. Re-review only when remediation materially changes the reviewed decision — never to reopen accepted, unchanged, or resolved concerns.
- Budget exhausted → record the remaining risk in `state.md` and ask the operator: accept the risk, change the scope, or authorize one exceptional additional review. That call is the residual disposition for that risk (below) — one entry, never two rules for one residual. The gate never auto-passes on an empty budget. The operator's call is pinned in `state.md` and executed, never re-litigated (`recorded-decisions`).
- **Suite uniqueness is checked at the gate** (`standards/TESTING.md` §12): for every test added this phase, name the mutation it kills that no other test kills. A test with no unique mutation is merged into its neighbor or deleted before the gate closes — never deferred to a later cleanup.
- **Shape and damage before code.** When the design itself is the risky part — new modules, changed boundaries, competing shapes — load the `architect` skill before implementation dispatch; a prose "architect pass" that never loads it is not the skill. When the change can damage beyond its diff — irreversible steps, external side effects, shared state — load the `blast-radius` skill and prove the safety fact or name it unproven. Tier 1 mechanical work earns neither; record the skip in `gate.md`. A Tier 2/3 judgment that neither trigger applies is also recorded in `gate.md` with its evidence — a silent non-trigger is an unrecorded skip.
- **Design gate — adversary before code, on observable triggers.** Fires at Tier 2 when the build persists state across runs, stores operator or third-party data, deletes or excludes already-stored content, produces external side effects, or is ordering-shaped (races, retries, redelivery, stale writes, a state machine); mandatory at Tier 3; skipped explicitly in `gate.md` otherwise. Input is the design artifact named in `state.md`'s `files:` index — an operator-supplied design or a fixer lane's design output, produced before implementation dispatch. The adversary attacks it against the fail-closed checklist: deny-by-default classification, config-typo direction (every typo fails closed, never open), stale-artifact serving, exclusion/deletion lifecycle, spec mechanisms diffed against the brief's invariants (`diff-spec-against-invariants`). The gate closes on a `gate.md` verdict — pass, findings routed, or pass-with-caveat — under the adversary role's model-family and coverage rules. The cheapest HIGH is the one caught before code exists. When the trigger is ordering-shaped, the adversary also routes the design through the `formal-verification` skill. The excuse bar: skipping the exhaustive check takes named interleaving coverage in `gate.md` — which test reaches which ordering — plus the orchestrator's sign-off; the adversary never judges its own excuse. Harm sets the threshold: where a missed interleaving loses data, money, or access control, example tests do not excuse — the check runs, or the skip is an operator-signed residual disposition. Route, not mandate, below that threshold; never ceremony above it.
- **Mutation witness at the gate.** For every claim in the grounding pin the phase asserts, one planted defect must turn its check red: the verifier specifies the mutation, the fixer plants and reverts it in the lane workspace, the verifier observes red then green — recorded in `gate.md`. The witness proves the check discriminates; suite uniqueness above proves the test is non-redundant — distinct proofs, neither substitutes. A suite never witnessed failing proves nothing about the claim it guards.
- **Repeated mistake routes to `correct`.** A failure class at its second occurrence — in this run, or counted across runs in the reflect tracker (`.mstack/reflect-backlog-<slug>.tsv` occurrence ledger) — same correction, same gate finding, same lane error — loads the `correct` skill: place the fix at the highest pyramid layer that can hold it, never another prose paragraph. One occurrence is an anecdote; the second is the trigger.
- **Post-build hunt, then simplify.** Once, at Close (not per phase): after fixer lanes verify clean, Tier 2/3 runs over working code load `hunt-bugs`; `simplify` follows only over code the hunt declared clean, never code with open findings. Tier 1 or a diff with no behavior surface skips both, named in `gate.md`.
- **Residual risk takes an operator disposition.** Every residual entry in `gate.md` is dispositioned by the operator before tombstone: **accept** (operator-signed; permits Close), **defer** (operator-signed, with named owner and revisit trigger; permits tombstone and is listed as deferred in the Reply), or **fix** (blocks Close until fixed and re-gated). Silence is not acceptance. Operator unavailable — including stepping away — parks the run; Close never proceeds on an assumed disposition.
- **Loosening a gate takes an orchestrator sign-off.** Anything that widens the bar mid-run — a raised budget, a new allowlist entry, a disabled or soft-failed check — needs verifier proof that the wider bar still discriminates plus the orchestrator's sign-off recorded in `gate.md`. The lane that wants green never widens its own bar. A disabled or soft-failed check is always surfaced in the gate entry and the Reply, never absorbed silently.

## The adversarial gate

This gate is one adversary with independent context; it is not the interrogate protocol. If a lane invokes the interrogate skill, interrogate's `min-reviewers = 2` bar governs that review.

At tiers that require it (Tier 1 records its explicit skip in `gate.md` instead), after the fixer lanes verify clean, the adversary reviews the work — not the workers. The gate verdict carries one of: pass, findings (routed back to a fixer lane with the evidence), or pass-with-caveat (caveat named on the verdict, e.g. `single-family-adversary`).

- **Same-model collapse.** When the harness supports per-subagent model pinning, the adversary is pinned to a model family different from the fixer's. When it does not, the adversary runs as a general subagent — independent context, possibly the same family — and the verdict carries `caveat: single-family-adversary`. A silent single-family gate is a failed gate.
- **Brief drift.** Covered by pilot-before-fanout above: novel brief shapes prove themselves on one lane before the rest.
- **Verifier theater.** Covered by the falsification-condition rule above: no stated condition, no check run.
- **Adversary sycophancy.** An adversary's "no findings" is valid only with stated coverage — "I attacked X, Y, and Z; found nothing." A coverageless "looks good" is treated as a failed gate, not a pass, and the lane goes back with a coverage demand.
- **Producer check on survivors.** Every survivor or proposed test the adversary raises names the real producer of its input and that producer's likelihood. A survivor whose input has no credible producer is reported as no-credible-producer — it is not closed with a test or defensive code by default.
- **No-subagent degradation.** On a harness without subagents, the operator — or a single agent — plays each role as a separate pass: brief, implement, verify, attack, reconcile. Role separation is enforced by the passes, not by agents. State the degradation in `state.md`; never assume subagents exist.

Bad: adversary reports "Reviewed the diff. Looks good." → gate passes.
Good: adversary reports "Attacked the error paths and the migration ordering; the retry logic has no jitter — finding, with file:line. Coverage: error paths, ordering, concurrency; did not cover perf." → finding routed to a fixer lane.

## Tombstone

On completion — every residual dispositioned, no undispositioned `gate.md` entries — rewrite `state.md` into ≤ `values.md#deep-work.tombstone-lines` lines: `status: completed`, the final conclusion, deliverable pointers, surviving constraints, the date. A finished run directory is read by nothing and is kept by default — retention is the lifecycle, not deletion. A finished directory is pruned only with destructive-scope confirmation: state the exact scope — the run directory's actual path (always under `.mstack/`, per ## State) — and its completion date from the tombstone, and wait for the human. No run deletes its own or a prior run's directory during normal execution. The license covers only the stated directory — nothing outside its path. A scope stated after the deletion is a confession, not a confirmation.

## Reply:

An operator-specified reply shape — in the prompt or the brief — overrides the default; the handoff block still goes in the state directory — complete: an override changes where the block appears, never what it contains.

```
## Reply: deep-work handoff

- Goal: <goal> — exit predicate: <met | parked>
- Tier: <1 | 2 | 3, with any gate skips named>
- Lanes: <n> complete / <n> open / <n> dead-ended
- Gate: <pass | findings-routed | pass-with-caveat — caveat named | residual-risk dispositioned | tier-skip recorded>
- Deliverables: <paths, each re-read from disk>
- Holds: <each blocking hold — pass/fail + the evidence that decided it>
- Discoveries: <mid-run surprises + their disposition>
- Residual risks: <accepted + who accepted; deferred + owner and trigger>
- Assumptions: <none | listed>
```

Every claim carries its evidence or is flagged red. A handoff without evidence is a rumor, not a report.
