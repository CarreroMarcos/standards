# show-work — end-of-run audit walk

`HARNESS.md` defines no transcript verb (§1's verbs are spawn, background,
todo, invoke, watch, isolate): read this run's evidence targets instead —
resolve every row's pointers (commits, PRs, files, artifact paths) and
re-derive the run's actions from its git history, run directory, and files
on disk — this run only, never another run's rows or another project's.

Walk the rows against what actually happened:

- Every row maps to a real decision or action; every row's evidence
  resolves and shows what the row claims.
- A fork, pivot, or abandoned approach that shaped the work but isn't
  logged is a gap — add it as a row.
- **Fix the record, not the narrative.** The audit never edits or removes
  a row, even an invented one. A row that records nothing real gets a
  superseding row with what actually happened and a pointer that resolves.
