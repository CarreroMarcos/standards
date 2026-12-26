# Bug-class catalog

Read the scope once per class. A class you don't read is a class you
report as "not examined" — only classes you actually read can be
declared clean. Say which in the report.

Examples are Python-flavored; the classes are language-agnostic —
translate the idiom, hunt the same shape in whatever language the scope
is written in.

## Boundaries
Off-by-one in loops, slices, and ranges. Empty input, single element,
maximum size. Integer division and rounding at the edges. Fencepost in
retry/backoff counts.

## Error paths
Swallowed exceptions (`except: pass`, caught-and-logged-and-continued).
Error returns the caller never checks. Cleanup that doesn't run on the
failure path (no `finally` / context manager). Error messages that leak
internals or swallow the cause.

## State
Mutable default arguments. Shared mutable state across calls. Stale
caches — invalidation missing on the write path. Order-dependent
behavior: works if called in one order, breaks in another.

## Concurrency
Unprotected shared mutable state across threads/tasks. Check-then-act
races. Deadlock from lock ordering. Assumptions about scheduling order.

## Cancellation & timeouts
Cancellation converted into a timeout — or swallowed — by code that
didn't cause it: a caller who cancels must see cancellation, not
`TimeoutError`. Timeout scope wider or narrower than the operation it
guards. Retry backoff that never saturates (unbounded delay growth) or
has no jitter (synchronized retry storms). Cleanup skipped when
cancellation lands mid-operation.

## Resources
Unclosed files, connections, or handles on any path. Unbounded growth:
lists, caches, or queues with no cap or eviction.

## Security (AI-generated code repeats these)
Secrets or credentials in code. Unauthenticated access to a new
endpoint. Overly broad CORS or permissions. Debug logging that fires on
a live path with secrets or PII. Unparameterized queries / injection
points. Dependency with a known CVE in the used version range.

## Logic
Inverted conditions. Wrong operator (`and`/`or`, `<`/`<=`). Early
return that skips required work. Branch that can never execute — or a
branch missing for a case the code claims to handle.
