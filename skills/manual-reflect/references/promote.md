# Promote phase and apply procedure

Owner of: promote workflow, verification gate, budget accounting,
apply procedure, output format, prediction review, metrics.
Signal/thresholds live in `ledger.md`; states/last-run stamp in
`log.md`; all numbers live in `numbers.md` — cite them, never
restate them.

## Workflow (run step 3)

1. **State first.** Resolve the project root (`ledger.md`), take
   `.reflect/.lock` for the whole run per `log.md` (held lock
   stops the run; release at run finish, success or failure), report
   root and last-run stamp; stale (older than
   `stale_last_run_days`), `never`, stuck `running`, corrupt state,
   or git-tracked `.reflect/` with `state_committed:false` is the
   first line. Stamp run start per `log.md`; expire only `proposed`
   entries delivered at least `proposal_expiry_days` ago
   (`escalated` entries stay outstanding, listed). A dated-letter
   reply is not a run and never reaches this step. Finish stamp
   and run-history append happen at the end, success or failure.
2. **Capture** per `ledger.md`, then cluster. Capture and promote
   share the session; nothing is proposed from signal captured in
   this run that the typed thresholds do not make eligible.
3. **Read the log.** Drop patterns rejected/expired without new
   evidence since; drop `applied` patterns without recurrence. A
   pattern reaching `escalate_at_unresolved_proposals` unresolved
   proposals (unresolved = entries still `proposed` with no dated
   reply; `accepted` awaiting apply does not count) becomes
   `escalated`: lettered direct-decision item,
   cap-counted, approvable through the apply procedure below.
4. **Cluster eligible patterns** by typed thresholds. Dedupe
   against the live system as found in this project: agent files
   (`AGENTS.md` and equivalents), skills where this project keeps
   them (triage by description before bodies), scripts and checks.
   Read what exists; never invent a path, command, or harness
   feature to dedupe against.
5. **Classify each candidate:** mechanism (lint/script/threshold/
   test), agent-file rule, skill edit, new skill, demotion/
   deletion, route-out, or none. Modify beats create; none beats
   create. A new-skill candidate names the existing skill it
   extends and why extension fails, or it dies here. `none`
   candidates log as `killed`, reason `classification none`,
   `kill_lane_mode: null` (never reached the kill-lane).
6. **Kill-lane every candidate surviving classification.** Where the harness supports a
   fresh subagent or fresh session, spawn one (different model
   family when available). It receives only: the proposal text,
   evidence quotes with dates, and the target file excerpt. It
   never sees proposer reasoning, ranking, or other candidates. It
   attacks evidence validity, generalization width, duplicate
   coverage, budget math, and mechanism alternative, and returns
   kill/survive with one reason. Where no fresh context exists,
   run the same attacks as a self-check and label the report
   `kill-lane: self-check (weaker)` — never claim independence
   that was not present. Killed candidates go to the killed list
   in report and log. *Why: proposer-as-judge is the
   worst-verified setup in the literature; a labeled weak gate
   beats a fictional strong one.*
7. **Replay high-blast survivors** — always-loaded agent files,
   identity/prompt-level text, new skill. Fixture per evidence
   entry: `{"scenario":"<situation from the entry>",
   "expected":"<behavior the quote demands>","source":"<entry id>"}`.
   Run each scenario twice, with and without the proposed text, in
   fresh context where available, blind to which is which; pass =
   with-change matches `expected` and without-change does not.
   If without-change also matches `expected`, the change is
   unnecessary: kill or shrink.
   Record per-scenario results and the context used in the log
   `reason`.
8. **Rank survivors, apply the cap from `numbers.md`.** Ranking,
   in order: severe/high first, then explicit rulings, then
   recurrence (distinct observation dates, descending), then
   oldest first evidence. The cap is `proposal_cap_per_window`
   lettered deliveries per rolling `cap_window_days`, counted
   from proposal-log delivery dates: lettered items delivered
   inside the window (including still-outstanding earlier batches)
   consume slots; only the remaining allowance is delivered now.
   Open questions, route-outs, and escalated items count.
   Everything past the allowance waits in the vote ledger, still
   accruing, and logs as `queued` (X-id, `kill_lane_mode`
   recorded, `kill_stage:null`) so the kill-rate denominator
   includes it; a queued pattern delivered later takes a lettered
   id then, and its `queued` line is superseded, never recounted. List every entry captured this run (slug, type,
   flags) in the report, so capture omission and inflation are
   visible beside the proposals.
9. **Deliver lettered proposals in-session** in the format below,
   then stop. Log every proposal, kill, route-out, and open
   question the same run — lettered ids for delivered items,
   X-ids for killed/`none` and auto-repairs (`log.md`).

## Hard budget accounting

Measure the always-loaded stock with `wc -w` over the recorded
file set: `state.json` `budget_files`. At the first run, record
the agent files this project actually loads every session, as
found on disk (`AGENTS.md` and equivalents), into `budget_files`
and name the list in the report. Later runs measure exactly that
recorded set — delta computed over the recorded set only, never
a re-derived list. Adding or removing a file from the set is a
lettered item, applied like any other; a recorded file missing
on disk is a first-line finding, never silently dropped.
Recount every run; report stock, delta since last run,
and reflect-attributable cumulative net (sum of reconciled
`budget_net_words` over `applied` entries) against
`reflect_net_words_ceiling`. The ceiling binds reflect-attributable
growth, so unrelated edits never trip reflect's criteria.

- A proposal adding always-loaded words names its displacement:
  words deleted, merged, or demoted. Demotion counts only into a
  file no session reads end-to-end routinely; text moved into a
  skill description or a mechanism's injected prompt still counts.
- Net-positive additions carry an explicit over-budget
  justification inside the lettered item; approving the letter
  approves the overage. No silent growth.
- `budget_net_words` is reconciled at apply time from the actual
  `wc -w` delta of touched files, never self-reported from the
  proposal draft.
- Mechanism proposals state zero always-loaded cost and name the
  check's planted-fail fixture. *Why: a check that cannot fail
  proves nothing.*

## Lettered output format

```
Manual-reflect run <date> — root <path>, stock <n> words (<delta>), last run <date|never>
kill-lane: fresh-context | self-check (weaker)
A. [<id>] [mechanism] <change + target> — evidence: "<verbatim
   quote>" (<date>), <k> observations; budget net <±n>;
   prediction: <recurrence template>, review <weeks>w;
   cost of doing: <attention/maintenance tax>;
   cost of not doing: <recurring failure>.
B. [<id>] [demotion] <rule to remove/demote> — budget net <±n>.
C. [<id>] [route-out] <pattern> → <destination> on approval.
D. [<id>] [open-question] <question> (counts toward cap)
Killed: <candidate> — <kill reason>.
Reply "approve <date> A and C, skip B" — letters without the run
date are ambiguous and apply nothing.
```

Default-reject: unapproved proposals expire `proposal_expiry_days`
after delivery, at the first run on or after that date. No reply
applies nothing; an apply reply expires nothing. A quiet run still delivers last-run stamp,
stock, and metrics in one short message — silence is never the
output.

## Apply procedure — from the operator's reply, in-session

A dated-letter reply routes straight here: apply step only, never
a run — no capture, no expiry of any proposal, no run stamp, no
`run_count` increment, no cap-window consumption. Take
`.reflect/.lock` for log appends (`log.md`).

1. Parse dated letters; verify each id is currently `proposed`,
   `escalated`, or `route-failed` (retry: the original dated
   approval carries, no new reply needed — a dated reply naming
   it also works; an `accepted` id without `applied` is a crashed
   apply: resume it, verifying per class before re-applying).
   Undated letters: ask, apply nothing. Past-expiry letters
   (reply date on or after delivery date + `proposal_expiry_days`,
   `escalated` exempt): apply nothing and say so, even when no
   run has recorded the `expired` line yet — default-reject
   binds by date, not by run.
2. Append `accepted` per approved id, quoting the reply verbatim;
   `rejected` for explicitly skipped letters.
3. Apply each change, then verify per class before logging
   `applied`: mechanism — planted-fail fixture goes red, then
   green on the real tree; agent-file — `wc -w` delta reconciled,
   grep the new text in place; skill edit — the skill still
   triggers on its positive cases and not on its negative
   neighbors; new skill — the project's skill-authoring verify
   pass; demotion — corpus grep shows no dangling references;
   route-out — write to the named destination now, after
   approval, verify the line present, then log `routed` as the
   terminal line instead of `applied`; open-question — no apply
   step, `accepted` quoting the answer is terminal.
4. Append `applied` with files changed, verification run,
   reconciled `budget_net_words`, `review_date`, `cost_tokens`
   when known.

## Route-outs

A route-out is a lettered proposal class naming its destination
(file, queue, tracker, or person) inside the item. At promote time
it is only proposed and logged `proposed`; the write happens
solely in the apply step after dated-letter approval, never
auto-appended. Verify the written line is present afterward, then
log `routed` quoting it. Destination missing or moved: the write
fails loud as a deviation: append a `route-failed` line for the
same id recording destination, failure, and date (`log.md`), and
the next run re-lists it for retry from that line, reusing its
original delivery date, consuming no new cap slot — never
announce a route-out that did not land, never write to a guessed
destination. *Why: announced-and-evaporated queues teach the
operator that approval is theater.*

## Auto-repair carve-out — bounded

During a run only, at most `auto_repair_cap_per_run` repairs, in
skill or reference files only — never always-loaded agent files,
and never inside manual-reflect's own skill directory (its files
are self-amendment territory, always lettered):
a stale path where the old path does not exist and the new path
does, verified by existence checks both ways; or a single-word
typo changing no negation, modal, number, or scope word
(`never|not|no|must|only|always` edits are semantic, always
lettered). Each repair logs `auto-applied` with `letter:null`,
the diff, and the revert line, and appears in the report.
Anything else waits for a letter. *Why: mechanical repair is
verification, semantic change is judgment, and only judgment
needs the gate.*

## Predictions and review

Prediction text is fixed at proposal time in the recurrence
template (`log.md`); approval confirms it, never rewrites it.
At each run, review due predictions: the target pattern
(including renamed-slug aliases) recurring on any distinct date
after application and before `review_date` means the prediction
failed. Failed predictions generate demotion/repair candidates at
the same run. Hit-rate counts only reviewed predictions.

## Metrics — definitions, from ledger + log + state only

- **Prediction hit-rate:** hits ÷ reviewed predictions.
- **Acceptance rate:** ever-accepted ids ÷ (ever-accepted +
  rejected + expired) ids, counted by id over the whole log, not
  latest state. Killed and auto-applied excluded; open questions
  excluded (answers are not proposal verdicts).
- **Additions vs deletions:** `applied` entries with reconciled
  `budget_net_words > 0` count as additions, `< 0` as deletions
  (zero-net mechanisms neither), plus reconciled words each way.
- **Proposals per run:** `lettered_count` per run from
  `state.json` run history (quiet runs recorded 0, so the series
  has no gaps). Not-declining trigger, judged at the run where
  run count reaches `judge_after_runs` and re-judged every run
  after: mean `lettered_count` over the last
  `proposals_trend_window_runs` runs ≥ mean over the first
  `proposals_trend_window_runs` runs (runs 1..window).
- **Verifier kill rate, by mode:** for each `kill_lane_mode`
  value, entries with `kill_stage:"kill-lane"` in that mode ÷
  (those + survivors, lettered or `queued`, in that mode,
  each pattern counted once by its latest line), derived from
  `kill_stage` + `kill_lane_mode` on candidate log entries
  (`log.md`); replay and classification deaths never enter the
  numerator, and the two modes' rates are never pooled.
- **Cost per surviving rule:** sum of non-null `cost_tokens` on
  `applied` entries ÷ applied rules still live at review; `n/a`
  until cost data exists, never an invented number.
- **Stock:** total always-loaded words, delta since last run, and
  reflect-attributable cumulative net vs ceiling.

Kill criteria and judge-after count live in `numbers.md`, with
small-n guards by name: `acceptance_min_denominator`,
`hit_rate_min_reviewed`. Every criterion is computable from
ledger, log, and state fields alone. Hitting a criterion produces
a shrink/kill lettered proposal — reflect never kills or shrinks
itself, never edits the criteria. *Why: the beneficiary never
judges its own excuse, and a perfect acceptance rate on a small
sample is not rubber-stamping.*

There is no missed-run metric: a manual loop has no schedule to
miss. Staleness is reported, not scored — the operator's cadence
is the operator's choice, and the first-line stamp keeps a long
gap visible without punishing it.
