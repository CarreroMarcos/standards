---
name: verify-app
description: Use when an app has no scripted way to prove its real behavior — or when the scripted way it has may have rotted. This skill generates project-local verification skills and keeps them honest.
---

## When to use

The project needs a repeatable way to operate the actual app and confirm behavior — start it, walk a user path, keep the evidence — and either has nothing or hasn't re-checked what it has since the app changed. Phase A generates the skill; Phase B maintains it.

## Procedure

### Phase A — Generate the `verify-<app>` skill

1. **Interview the repo, not the operator.** Answer from the codebase; ask only what you cannot observe:
   - **Surface:** which part of the app does a human actually use? Web UI, CLI, API, desktop, mobile, library — name the primary surface and note the rest.
   - **Run:** how is the app launched for local work? Use the repo's documented entry point; record the ports, environment, seed data, and auth it needs.
   - **Drive:** through what channel can an agent operate it? Prefer whatever the repo already has (specs, PTY helpers, HTTP endpoints) — reach for a generic recipe only when nothing exists.
   - **Observe:** what proof can the run leave behind? Screenshots, terminal output, response payloads, logs, exit codes, database state.
   - **Isolate:** can two copies run concurrently without sharing ports, data, or profiles? If not, the generated skill says so — never let a run corrupt the operator's live session by double-driving it.
2. **Fix a broken base first.** When the checkout won't build or boot as-is, repair it (or report exactly what's wrong) before generating — instructions written against a broken starting point teach the wrong moves. If the repair touches product code beyond what the verification base needs to build and boot, state the exact scope and wait — or take the report alternative. The alternative is a gated choice, not a style preference: in attended runs the wait is the default; in unattended runs take the report alternative and let the Phase A Output's product-code-touch line carry the review. When an irrelevant missing asset blocks startup (a static dir the API never serves, a sample config), the generated skill may create it — clearly marked as verification scaffolding — and remove it in cleanup.
3. **Write the skill to the six-section template**, grounding every section in interview findings — no placeholders:
   - **Launch:** the precise command that starts the app, plus the signal that it's ready (a log line, an answering port, a shell prompt) — and how to tear it down. Ready means usable from an empty data directory, migrations and seed included — a health endpoint answering while the app cannot yet serve a user is not ready, and the skill must not call it ready.
   - **Doctor:** one read-only check answering "is this instance worth driving?" — run it first whenever anything looks off.
   - **Drive:** the interaction recipe using this repo's actual selectors and commands — prefer durable handles (labels, data attributes, route paths) over screen coordinates and tab order.
   - **Evidence:** what to capture and where it lands. Drive the genuine user journey — never internal setters or test-only backdoors; record both the action taken and the state it produced; check the side effects too (files, rows, messages sent), not just what's on screen; use mocks only where a real production boundary already walls off the external system. When a dry-run or test mode is the safe path, don't trust the label — watch what it really skips: files, network, git refs. Some dry-runs still hit the network or launch a browser. When a journey needs seed data or another precondition the environment cannot supply, record the missing precondition as a named gap — never weaken the journey, shrink its assertions, or swap in an easier path to make the run pass.
   - **Cleanup:** tear down what the run created. Kill what you started — never by process name. Proof artifacts survive teardown at the location the skill names.
   - **Helpers:** every helper script ships executable, with its invocation demonstrated in the skill body. If the reader must reverse-engineer a helper to use it, it isn't one.
4. **Map the features.** Create a `features/` directory with a README index and one file per user-facing feature (top 3–5 to start, from routes, commands, menus, or docs). Each file: what the feature is, how to reach it from the user's point of view, how to drive it, and what observable end state proves it works. Driving one convenient entry point proves little when the map lists others — the map is how later runs judge whether coverage is complete. A stateful feature also carries a state diagram from the user's point of view — states, transitions, and what the user sees in each — kept beside its evidence, so a reviewer can check intended behavior against the run without reconstructing it from code.
5. **Prove it end to end before handoff.** Execute its own instructions a single time — launch, doctor, drive one genuine user path, gather evidence, tear down — then verify the evidence is still present where the skill says it lives. Run the generated cleanup after failed iterations as well, so broken attempts don't leave processes and ports stranded. When a stand-in had to substitute for a real setup step during the proof — a seeded fixture for a signup flow, a stub for an external service — the proof lists every setup step that stayed unverified; a stand-in silently standing in for the real path overstates what was proven. A generated skill earns the name only after it has executed end to end — until then it is a draft, not a handoff (`prove-completion`).
6. **Ship it to the target repo, never to mstack/.** The generated skill is project-local by design — it lives where the app lives.

### Phase B — Maintain the generated skills

7. **Audit on a schedule, feature by feature.** For each project-local verification skill, first check the map's index against the feature files on disk — missing, extra, or dead entries are drift before anything runs. Then run a source wave: one read-only reader per feature file, concurrently where the harness allows, each explaining how the feature works from source, flagging likely doc drift with citations, and returning one live recipe for it. Readers never drive the app and never edit. Sweep recent churn for user-facing surfaces the map lacks — a surface counts as missing only with a concrete source path behind it.
8. **Drive every feature live.** Source agreement is not coverage: exercise each mapped feature at least once against the running app, merging recipes into as few app states as practical. Hold three invariants through the whole pass: never drive an instance that has not passed Doctor since it last did something surprising (Doctor before the first drive, on each fresh session, and again after any failed drive; where Doctor cannot see the failure, reset to a known state or relaunch); evidence captured so far survives every cleanup, checked at its named location rather than assumed; nothing a drive started outlives that drive, failed-iteration residue included. A Doctor failure caused by skill drift is drift — fix it inside the skill's own directory and retry once before calling the pass blocked. A feature that cannot be reached earns **verified-unreachable** only with the concrete prerequisite named (auth, entitlement, OS, external state) and the route attempted; if the map omits that prerequisite, the omission itself is drift. Any harness fix gets re-driven live before it ships.
9. **Pick one outcome per skill and say which:**
   - **clean** — every feature got source and live coverage (or a verified-unreachable verdict with its prerequisite); nothing to ship. No branch, no PR.
   - **changed** — the app moved; ship proven corrections to the skill, in at most one PR, re-reading every changed file first.
   - **blocked** — coverage could not finish. Say exactly what blocked it — never fake it.
10. **Never touch product code during an audit.** Edit scope is the verification skill's own directory — its SKILL.md, feature map, and harness scripts. When the app no longer does what the docs describe, that's either drift in the docs (fix them), a harness gap (fix the harness, helpers rule included), or a regression in the product (report it — never hide it by editing docs).

## Output

- **Phase A:** the generated skill's path in the target repo, plus the end-to-end proof — which user path was driven, what evidence was captured, where it lives. Phase A also names every product-code touch the base repair made, and which repair-gate alternative was taken (wait or report) and why.
- **Phase B:** per skill, one verdict — clean / changed / blocked — each with the evidence behind it, the features covered live, and any verified-unreachable feature with its named prerequisite.
