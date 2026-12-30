# Numbers — single owner

Every reflect number lives here. Prose in `SKILL.md` and the other
references cites these keys by name and never restates a value; a
restated number is drift. Values change only on the operator's
explicit ruling (no self-amendment).

```yaml
proposal_cap_per_window: 4       # lettered items per rolling window, route-outs/open questions/escalated included
cap_window_days: 7               # rolling window counted from proposal-log delivery dates
proposal_expiry_days: 7          # unanswered lettered items expire after this many days
auto_repair_cap_per_run: 2
ordinary_distinct_dates: 3       # ordinary pattern eligibility
ordinary_window_days: 90         # window anchored at the run date
identity_distinct_weeks: 3       # identity/persona or always-loaded prompt target eligibility (ledger.md)
demotion_downvotes: 3
demotion_zero_observation_days: 90
escalate_at_unresolved_proposals: 3
stale_last_run_days: 14          # older stamp = first-line finding
prediction_review_weeks: 4
judge_after_runs: 8              # kill criteria judged at this run count
proposals_trend_window_runs: 4
acceptance_min_denominator: 16   # small-n guard
hit_rate_min_reviewed: 8         # small-n guard
reflect_net_words_ceiling: 0     # cumulative reflect-attributable net; overage needs approval inside the lettered item
kill_criteria:
  prediction_hit_rate_below: 0.5
  acceptance_rate_above: 0.95    # rubber-stamp signal
  acceptance_rate_below: 0.25    # proposals not worth attention
  reflect_net_growth_words_above: 250
  deletions_zero_while_additions_above: 8
  proposals_per_run_not_declining: true
```

Notes:

- The ordinary threshold constant is a prior, not an empirical
  finding; no study validates the specific value. It exists to keep
  single anecdotes out of the rule stock.
- Kill criteria produce a lettered shrink/kill proposal at judge
  time. Reflect never terminates or shrinks itself.
