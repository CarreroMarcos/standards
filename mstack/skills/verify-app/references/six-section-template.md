# The six-section template

Step 3 of Phase A in `SKILL.md`. Write the generated `verify-<app>` skill
to this template, grounding every section in interview findings — no
placeholders. Generated skills may cite this file as their template source.

- **Launch:** the precise command that starts the app, plus the signal that it's ready (a log line, an answering port, a shell prompt) — and how to tear it down. Ready means usable from an empty data directory, migrations and seed included — a health endpoint answering while the app cannot yet serve a user is not ready, and the skill must not call it ready.
- **Doctor:** one read-only check answering "is this instance worth driving?" — run it first whenever anything looks off.
- **Drive:** the interaction recipe using this repo's actual selectors and commands — prefer durable handles (labels, data attributes, route paths) over screen coordinates and tab order.
- **Evidence:** what to capture and where it lands. Drive the genuine user journey — never internal setters or test-only backdoors; record both the action taken and the state it produced; check the side effects too (files, rows, messages sent), not just what's on screen; use mocks only where a real production boundary already walls off the external system. When a dry-run or test mode is the safe path, don't trust the label — watch what it really skips: files, network, git refs. Some dry-runs still hit the network or launch a browser. When a journey needs seed data or another precondition the environment cannot supply, record the missing precondition as a named gap — never weaken the journey, shrink its assertions, or swap in an easier path to make the run pass.
- **Cleanup:** tear down what the run created. Kill what you started — never by process name. Proof artifacts survive teardown at the location the skill names.
- **Helpers:** every helper script ships executable, with its invocation demonstrated in the skill body. If the reader must reverse-engineer a helper to use it, it isn't one.
