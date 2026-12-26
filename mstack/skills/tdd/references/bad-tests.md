# Bad tests — kill criteria

Load when judging whether a test earns its place: writing one,
reviewing one, or deciding to kill/rewrite one.

**A bad test is worse than no test.** It burns CI time, trains
everyone to ignore red, and ossifies the wrong behavior. Kill or
rewrite on sight:

- **Cannot fail.** The assertion passes whatever the code does —
  tautologies, self-referential expectations, restated constants
  (`falsifiable-tests`).
- **Tests the mock.** Every interesting behavior is stubbed out, so
  the test verifies the test setup, not the code.
- **Encodes implementation.** Asserts on internal call order, private
  state, or incidental structure — breaks on every refactor that
  preserves behavior.
- **Flaky by construction.** Depends on timing, sleep durations, or
  unrelated global state. If the bug is timing-sensitive, make the
  test deterministic and write down which signal the test pins.
- **Expensive for a small fix.** Needs heavy infrastructure to check
  a one-line change — use the closest cheap check instead and say so.
- **Redundant with a kept test's assertion.** Names no behavior the suite
  doesn't already discriminate — no unique mutation, no distinct branch.
  Merge it into its neighbor or delete it.

Bad: a test asserting the function was called (it was — by the test).
Good: a test asserting the observable outcome changed.
