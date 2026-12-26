# Simplify verification checklist

Run after the pass, before reporting done:

- [ ] All tests pass with assertions **unmodified** (mechanical rename/move updates excepted) — a test edited to pass means behavior changed.
- [ ] Code with no prior test coverage got a characterization test pinning current behavior before its change — or the pass stopped there.
- [ ] The diff touches only the task's files — no drive-by refactors.
- [ ] No error handling, validation, or guards weakened or removed — except a guard proven unreachable because its input cannot occur, which comes out together with its test (SKILL.md rule 3's contract test decides credibility).
- [ ] No `try/except` removed unless the same proven-unreachable predicate holds — restructuring error handling must preserve the contract (see SKILL.md rule 3).
- [ ] No generic name replacing a descriptive one — `data` / `tmp` / `result` are fine where no meaningful name existed.
- [ ] Read the result cold. Still confusing → the simplification didn't land; revert and try smaller.
- [ ] Each change was checked individually — no batched simplifications with one test run at the end.
