---
name: biweekly-standards-research
description: >
  Use when the biweekly standards research run is due: a rotating topic to research, ranked deltas to fold in, the portable core to re-distill, or a research PR to drive through the bot loop to a clean stop.
---

## Exit predicate

The run ends when one of these holds:

- a dated branch + PR is opened carrying a REPORT line, or
- a no-change run is reported with its evidence — what was researched, what was checked, why nothing shipped.

A run that researched and reported nothing is not a run. Silence is not an outcome.

## Requires

- A standards library with a topic backlog and a source checklist.
- The push binding (`HARNESS.md` §5).
- A human merge gate: standards-repo PRs merge only on the operator's explicit word; the orchestrator executes the merge on that word.

## Inputs

- `topic`: the rotating research topic for this run.
- `source-checklist`: sources already mined — checked first, never repeated.
- `theme-backlog`: candidate themes for future runs.
- `mode`: `attended` or `unattended`; absent → `attended`. Attended = veto-then-fold (step 3, line-by-line, before folding). Unattended = PR-as-veto: fold only via the dated PR, never direct to main; the operator vetoes async on the PR and the orchestrator merges on the operator's explicit word (WORKFLOW unattended mode).

## Steps

1. **Pick the topic.** Take the next theme from the backlog. Check it against the source checklist — never mine a source twice. If the source is a plugin collection, mine ONE plugin this run.
2. **Research the topic.** Read the primary sources. Capture verbatim quotes with their provenance — a delta without a quote is a rumor.
3. **Rank the deltas.** Rank each candidate change by impact, each with its why. Attended: the human vetoes line-by-line before folding — present every delta with its reason, never a pre-filtered list. Unattended: rank and record the same list in the PR body for async veto; nothing folds outside the PR.
4. **Re-distill the portable core.** Fold accepted deltas into the distilled principles — attended: the deltas accepted at step 3; unattended: all ranked deltas, proposed in the PR branch for async veto, none folded outside the PR. **Never touch the sacred repo-specific section of the repo's AGENTS.md** — the sync owns everything above that line; nothing below it. No-change is a valid outcome — report it as such. Behavior-change edits are playground-validated before they ship.
5. **Capture lessons with the `reflect` skill.** Mine the run's Accepted / Rejected / Backlog. Backlog entries feed the next run's theme list.
6. **Open the dated branch + PR** via the harness push binding — **never direct to main**. **Standards PRs merge only on the operator's explicit word, executed by the orchestrator on that word.** Async-veto revisions ride the same PR: the orchestrator revises it and re-runs the bot-review loop (step 7) before merge.
7. **Drive the bot-review loop to a clean stop.** Address or disposition every finding; **the freeze rule holds — never re-litigate a dispositioned finding.**
8. **Update the checklist.** The mined-source and delta records ride the dated PR as proposed; after merge the orchestrator finalizes shipped/rejected status, recorded in the REPORT (a follow-up PR if the checklist file itself must change — never direct to main, and that follow-up PR itself merges only on the operator's explicit word). Update `references/distillation-record.json` the same way on shipped changes — the runbook maintains it, creating it on first use.

**A no-change run still reports.** Research performed, sources checked, nothing worth shipping — that is a REPORT line, not an empty run.

## Reply:

```
## Reply: biweekly-standards-research REPORT

- Topic: <topic> — <source(s) mined>
- Outcome: shipped | no-change
- PR: <dated branch> → <PR URL> (shipped only)
- Deltas: <ranked list with whys, or "none — <reason>">
- Distillation: <changed | no-change> (+ playground evidence for behavior changes)
- Checklist: <sources recorded; deltas recorded as shipped/rejected>
- Reflect: <Accepted n | Rejected n | Backlog n → next-run themes>
- Assumptions: <none | listed>
- Open questions: <none | listed>
```

Every REPORT line carries the outcome. A shipped run without a PR URL is not shipped.
