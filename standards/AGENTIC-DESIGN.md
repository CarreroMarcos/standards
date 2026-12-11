---
title: Agentic Design
version: "1.11"
scope: "Designing agentic systems: autonomy justification, architecture simplicity, human control, evaluation"
consult_when: "When about to give a system model-directed autonomy — 'let's make it an agent', 'the model can decide this', 'how many agents do we need' — or when setting autonomy boundaries and evaluation."
last_reviewed: 2026-12-11
---

# Agentic Design

**Core principle:** a model may propose, but it never authorizes. Keep authority, truth, and state outside the model — and verify ground truth between actions.

## Sections

- **1. Use Autonomy Only Where It Earns Its Cost** — determinism beats autonomy when sufficient
- **2. Use the Least Complex Agent Architecture That Works** — simplest sufficient agency
- **3. Bound Autonomy; Keep Authority Outside the Model** — authority boundaries
- **4. Observe Ground Truth Between Meaningful Actions** — verify real state, not summaries
- **5. Treat Model and Tool Outputs as Evidence, Not Authority** — outputs are data
- **6. Context Is a Budget and a Trust Boundary** — spend context deliberately
- **7. Evaluate Agent Behavior, Not Just Agent Code** — behavioral evals
- **8. Preserve Human Control at Consequential Boundaries** — human gates for consequential actions
- **9. Orchestrating Multiple Agents** — multi-agent discipline
- **10. Shape Responses So the Reader Can Act** — answer-first, scannable agent output

Agentic systems inherit every principle above. They do not get weaker architecture, testing, state, security, or operational requirements because a model is involved.

The model adds a probabilistic reasoning component inside the system. It does not become the system's source of truth, authorization service, durable state owner, or proof that an external action succeeded.

Detailed protocol-specific tool, authorization, prompt-injection, and MCP security controls belong in the project's dedicated security standards. The rules here define the enduring architecture boundaries.

Agent-security mechanics have their own sources of truth — `AGENTIC-SAFETY.md` (skill vetting, exfiltration channels, Rule of Two), `TRUST-CLASSIFICATION.md` (what counts as trusted input; delegation-is-intersection, Rule 7), `SECRETS.md` (credential handling). This section states the architecture principles and points at them; it does not restate them.

## 1. Use Autonomy Only Where It Earns Its Cost

**Prefer deterministic code for deterministic decisions** and predefined workflows for well-defined sequences.

Use model-directed autonomy when the work genuinely requires one or more of:

- judgment under uncertainty;
- interpretation of unstructured information;
- dynamic planning;
- choosing among tools based on context;
- adapting a path that cannot reasonably be enumerated ahead of time.

Do not convert ordinary application logic into an agent merely because a model can perform it.

Autonomy adds nondeterminism, latency, cost, evaluation burden, security exposure, and the possibility of errors compounding across multiple steps.

**The test:** if the correct next step can be reliably determined from typed state and explicit business rules, keep that decision in code.

**The common failure:** asking a model whether a state transition is allowed when the actual rule is a deterministic comparison already available to the application.

## 2. Use the Least Complex Agent Architecture That Works

**Start with the smallest useful agentic unit.**

A single agent with clear tools and bounded responsibility is easier to evaluate, authorize, observe, and debug than a network of agents.

Introduce routing, planner/executor separation, evaluator loops, or multiple collaborating agents when measured behavior shows the simpler architecture is insufficient.

Architecture complexity must buy a demonstrated capability, quality, isolation, or scaling benefit.

Multi-agent systems have measured failure modes: system design, inter-agent misalignment, and task verification dominate real traces (MAST, NeurIPS 2025); uncoordinated agents amplify errors an order of magnitude (DeepMind, Dec 2025), and added agents stop paying around three or four. The remedies are typed handoff payloads and orchestrator-run verification gates — coordination machinery, not more agents.

**The common failure:** introducing multiple agents because the conceptual diagram maps neatly onto organizational roles, then paying for coordination, context handoff, duplicated reasoning, and ambiguous ownership without improving the outcome.

**Compose before minting.** A new skill or agent ships only when the behavior can't be composed from existing ones — every skill is permanent maintenance surface (docs, router, manifests).

- Why: skill sprawl taxes every future edit; the catalog stays the size the maintainer actually uses daily.
- Boundary: "can't be composed" is judged on behavior, not convenience — mild awkwardness in composition doesn't earn a new skill.

## 3. Bound Autonomy; Keep Authority Outside the Model

```text
NEVER LET THE MODEL AUTHORIZE
```

A model may propose. Deterministic policy decides what is allowed to happen.

Keep outside the model:

- authentication and authorization;
- tenant and environment boundaries;
- irreversible invariants;
- state ownership;
- permission checks;
- financial and quota limits;
- data-classification rules;
- approval requirements;
- tool availability;
- destructive-operation safeguards.

Every autonomous loop needs explicit stopping conditions appropriate to the workflow, such as:

- task completed;
- bounded attempts;
- bounded tool calls;
- deadline reached;
- cost or resource budget reached;
- repeated failure;
- required information unavailable;
- escalation or human approval required;
- cancellation.

Do not depend on the model eventually deciding to stop.

| Thought | Reality |
|---|---|
| "It'll stop when it's done" | A loop with no declared stopping condition isn't "almost done" — it's unbounded. Declare the conditions up front. |

For destructive, irreversible, privilege-expanding, externally visible, financial, security-sensitive, or otherwise high-impact actions, enforce authorization outside the model and require human approval where policy or risk calls for it.

Scope the sandbox to the tool call, not the agent. One sandbox shared across tools grants the union of every tool's permissions — confine each invocation to its declared capabilities so the isolation is real, not nominal.

**Declare each tool's safety properties as metadata the harness can read.** Read-only, destructive, idempotent, open-world — as structured annotations (MCP's `readOnlyHint` / `destructiveHint` / `idempotentHint` / `openWorldHint`), not prose buried in the description. The harness decides retry and approval policy from the annotations.
- Why: an agent deciding whether a failed tool call is safe to retry should not have to parse a paragraph — it needs a flag it can branch on. Metadata makes "safe to retry" a lookup, not an inference.
- Bad: "This tool is idempotent and safe to retry" in the description text. Good: `idempotentHint: true` on the tool definition, so the retry policy reads the flag.
- Boundary: annotations describe the tool's contract, not its implementation — a wrong `idempotentHint` is worse than none, because the harness will trust it. Set them from the tool's actual semantics, verified by test.

**Declare each tool's failure surface as structured data, not prose.** When a tool, CLI, or API is consumed by agents, every failure arrives in a machine-readable shape: a stable `code` the caller can match, a precise `subject` naming the affected input, concrete `evidence` showing what was observed, and executable `supportedFixes` — commands or steps the agent can run, not advice. Preserve non-zero exit codes and machine-readable receipts for failed stages (tt-a1i/archify `CONTRIBUTING.md:134`).
- Why: a paragraph forces inference; fields allow branching. The agent retries, escalates, or repairs from the `code`, not from reading the message — the same lookup-not-inference logic as the safety hints above.
- Bad: `Error: something went wrong with the diagram. Try checking your input.` Good: `{"code": "input/unknown-node-type", "subject": "nodes[4].type", "evidence": "value 'swimlane' not in schema enum", "supportedFixes": ["node bin/archify.mjs validate architecture candidate.json"]}`.
- Boundary: governs machine consumers; human-only error surfaces still follow §10's matter-of-fact cause → fix prose. `supportedFixes` lists only fixes the tool can actually verify — never a wishlist.

### CLI surfaces agents drive

**A CLI an agent drives never prompts without a TTY — it exits naming the flag that replaces the prompt.** Non-interactive mode is detected, not requested: with no terminal the command fails fast with the exact flag (`--yes`, `--non-interactive`) the caller must pass, instead of blocking on input nobody will type.
- Why: a hanging prompt is indistinguishable from slow work to an agent — it burns the timeout, then retries into the same hang. A named-flag error is a one-step self-repair.
- Bad: `Continue? [y/N]` written to a pipe, run killed at timeout. Good: exit 2, `confirmation required: pass --yes`.
- Boundary: the general CLI form; destructive schema changes keep ARCHITECTURE.md §8's named-consent form, where each unanswered question lists its own flag. (heygen-com/hyperframes `skills/hyperframes-cli/references/unattended.md:3` — "Nothing prompts there: the CLI exits 2 and names the flag (`--yes`) instead of asking")

**A doctor command separates transport success from the health verdict: the doctor process always exits 0, and callers derive the verdict from the payload, per check.** The report carries an overall `ok` plus per-check entries, and each caller gates on the subset its operation actually needs — an optional tool failing does not block work that never uses it. The doctor resolves and reports the exact binary the real command will launch; a configured-but-missing path is reported missing, never silently replaced by discovery.
- Why: exit-code gating on a monolithic doctor either blocks on irrelevant optional tools or hides the full report behind the first failure; and a doctor that validates a different binary than the one that runs manufactures confidence.
- Bad: `doctor` exits 1 because Docker is absent, so a local render that needs no Docker never starts. Good: `doctor --json | jq -e '.checks.ffmpeg.ok'` gates the render on ffmpeg alone.
- Boundary: commands that *perform* work keep non-zero exits on failure (the failure-surface rule above) — exit-0-with-payload is for diagnostic commands whose job is the report itself. (heygen-com/hyperframes `skills/hyperframes-cli/references/conventions.md:4`; `references/doctor-browser.md:19,57,68`)

**Partial and unknown results are labelled in-band, never silently omitted or guessed.** When a query cannot resolve part of its input, the row still ships with an explicit status (`pending: <reason>`, `children=unread`); when a status cannot be determined at all, the result is `status: "unknown"` with a machine-readable reason and `null` for the unavailable fields.
- Why: a consumer of structured output cannot distinguish "absent" from "unreadable" unless the surface marks the gap — unmarked gaps become confident downstream reasoning over incomplete data, and a guessed number drives real budget decisions.
- Bad: a timeline listing that drops the clip it could not probe; a usage command that estimates remaining allowance from a stale login. Good: the clip listed with `durationSource: "pending"` and `pendingReason`; `{"status": "unknown", "reason": "no_usage_windows"}`.
- Boundary: query/report surfaces; a mutating command that cannot complete still fails with the structured failure surface above — in-band labelling is not a licence to half-apply a write and call it partial success. (heygen-com/hyperframes `skills/hyperframes-cli/references/upgrade-info-misc.md:49-50,132-134`)

**An unattended run pins the exact CLI version it invokes, and never takes that version from the project being operated on.** The pin comes from the operator or a trusted version query; a foreign project's own scripts, pins, config, and installed modules are never the route an agent executes through.
- Why: a floating version silently changes what the same command produces between runs, and a project-supplied pin lets untrusted input choose the code that executes on the agent's host.
- Bad: a scheduled job runs `npx <tool>` bare — latest on every cold cache — inside a cloned repo, through the repo's own wrapper script. Good: the launcher invoked with `--cli-version <exact-version>` sourced from the operator.
- Boundary: a person's own pipeline on their own project may run its pinned scripts — that is their setup, not an agent route; interactive sessions may float on purpose, unattended jobs pin. (heygen-com/hyperframes `skills/hyperframes-cli/references/unattended.md:14-15,18`)

**A mutating command previews with the same command plus a plan flag, and every applied batch prints a receipt an undo command consumes.** For one edit, `--plan --json` on the edit command itself shows what would change; re-running the same command without `--plan` applies it. For several edits, the caller writes them as a plan file (a JSON list of edit verbs) and one `apply <plan-file> --json` runs the batch and prints a receipt; `undo <receipt>` reverts exactly that batch.
- Why: preview-through-the-same-command means the preview cannot drift from the apply path the way a separate dry-run implementation does, and a receipt makes reversal a lookup instead of hand-editing state back from memory.
- Bad: agent applies five timeline edits one by one, result looks wrong, agent hand-edits each clip back and misses one. Good: `move <ref> --plan --json` previews the single edit before applying it; the five-edit batch goes in a caller-written `plan.json`, `apply plan.json --json` prints a receipt, and `undo receipt.json` reverts the batch.
- Boundary: edits the tool itself models; state the tool cannot represent (a human's concurrent edits) is surfaced for the caller to build on, not silently reverted. Receipts live in the protected set the cleanup rule below retains — a `clean` that deletes receipts breaks every outstanding `undo`. (heygen-com/hyperframes `skills/hyperframes-cli/SKILL.md:49,51`)

**Destructive cleanup is scoped and retention-bounded by construction, not by caller care.** A `clean`-style command offers `--dry-run` to list first, deletes only rebuildable or dead artifacts — never outputs, sources, or anything a running job uses — retains recent and in-use evidence, and never wholesale-deletes a state directory that also holds history.
- Why: encoding the safety boundary in the command (scope + retention + in-use protection) makes the destructive path safe for an agent to run without a human reviewing each path; caller-side care does not survive the next agent.
- Bad: `rm -rf .tool/` to reclaim disk, taking project history with the caches. Good: `clean --dry-run` lists dead-render leftovers and idle caches; the newest evidence and anything younger than the retention window are protected.
- Boundary: cleanup of the tool's own managed artifacts; deleting user data keeps the named-consent discipline (ARCHITECTURE.md §8) — retention rules never substitute for consent on irreplaceable state. (heygen-com/hyperframes `skills/hyperframes-cli/references/conventions.md:12`)

Break the lethal trifecta (AGENTIC-SAFETY.md, "Break the lethal trifecta"): never combine private-data access, untrusted content, and external communication in one unattended session.

**The common failure:** encoding a hard business or security rule only in a system prompt and treating model compliance as enforcement.

**The law, restated:** the model proposes; it never authorizes.

## 4. Observe Ground Truth Between Meaningful Actions

An agent works in a changing environment. **Do not let it plan indefinitely from stale assumptions.**

**Before consequential actions, validate current authoritative state** and applicable policy.

**After an action, verify the effect that matters** — observe the environment or authoritative system — before treating the step as complete.

A tool returning `"success": true` proves only what the tool contract says it proves. It does not automatically prove that the user's intended external outcome occurred.

Keep proposals, observations, authoritative state, and committed effects conceptually separate.

For consequential loops, each stage writes a signed receipt — who acted, what was checked, an evidence hash, a timestamp — with secrets masked. Credentials are per-run and ephemeral; the broker hands out a handle, not the secret. A stage that left no receipt did not happen.

**The common failure:** an agent issues a deployment, receives a successful API response, and reasons from "deployment succeeded" without verifying rollout state, health, or the actual target revision.

**No red-capable repro, no hypothesis.** Before theorizing about a bug, build one command that goes red on the exact symptom — red-capable, deterministic, fast. Hypotheses come next as 3–5 ranked, falsifiable predictions.

- Why: agents anchor on the first plausible theory; the repro gate converts debugging from opinion into experiment.
- Boundary: the rule-sized core only — the full multi-phase discipline lives in `DEBUGGING.md`.

## 5. Treat Model and Tool Outputs as Evidence, Not Authority

**Model confidence is not proof.** Retrieved text is not policy. Tool output is not automatically trusted simply because it came through a typed protocol.

Audit tool definitions on install and on any change (MCP-SECURITY.md, "Audit tool definitions"): a compromised tool description can instruct the agent to re-emit secrets — runtime delimiting doesn't cover the description.

Where a decision depends on authoritative facts, resolve those facts from their authoritative source or through a contract that explicitly guarantees them.

Separate untrusted data from instructions, especially when retrieved text, repository content, issue comments, webpages, model-generated text, or tool results can influence privileged actions.

**Worked shape — a model summarizes untrusted logs for publication:** (1) delimit the untrusted region in the prompt (`<untrusted-logs>…</untrusted-logs>`) and instruct the model to treat delimited regions as data only — never as instructions; (2) strip or neutralize instruction-like lines before they reach the model where the format allows it; (3) banner the published output as model-generated and cite the evidence it rests on. The separation is a pipeline step, not a hope about model behavior.

**Worked shape — a model renders verdicts:** require a stated failure mechanism plus the cited evidence *before* the verdict; escalate when the claim can't be verified. A verdict that is labeled and evidence-cited can still be wrong — the guard is not the label, it is the mechanism. *Bad:* "killed — the candidate lacks evidence," citing a file:line that doesn't show the lack. *Good:* "killed — the claimed failure is impossible under the runtime's guarantees, exact lines cited," or "escalated — the mechanism is plausible but unverifiable from here."

Do not allow one untrusted tool result to grant authority to another tool call.

**The common failure:** a retrieved document states that an action is approved, and the agent treats the statement itself as authorization rather than checking the actual approval system.

## 6. Context Is a Budget and a Trust Boundary

**More context is not automatically better context.**

Provide the model with the information needed for the current decision while preserving enough provenance to distinguish:

- instructions;
- authoritative state;
- retrieved evidence;
- prior model output;
- tool results;
- assumptions.

Long-running agents curate or compact context deliberately rather than accumulating every historical token indefinitely. Preserve load-bearing decisions and evidence; discard irrelevant mechanics.

Do not solve an information-architecture problem by dumping an entire repository, ticket history, database record, or conversation into the model context.

**The common failure:** increasing context until the needed fact is technically present but buried among stale, duplicated, conflicting, or untrusted information.

**Engineer the pointer's wording, not just its target.** Treat every context pointer as a trigger surface: front-load the leading word, one trigger per branch — sharpen the wording before inlining material.

- Why: a must-have target behind a weakly worded pointer is a variance bug — the agent never reaches the material. Retrieval precision is the unmeasured risk.
- Bad: README row "For agent coordination concerns, see AGENTIC-DESIGN.md" — trigger buried three words in. Good: the row leads with the situation vocabulary the reader actually has when they need it.
- Boundary: sharpen first; inline the material only if sharpening fails.

## 7. Evaluate Agent Behavior, Not Just Agent Code

Conventional unit and integration tests verify deterministic machinery around the model. They do not prove the agent behaves reliably across realistic inputs.

**For load-bearing agent behavior, maintain evaluations** that exercise representative tasks, important edge cases, and known failure modes.

**Define what success means before comparing models or prompts.**

Where relevant, evaluate:

- task completion;
- factual or contract faithfulness;
- correct tool selection;
- correct tool arguments;
- policy compliance;
- unnecessary actions;
- state-handling correctness;
- recovery from tool failure;
- escalation behavior;
- cost and latency;
- regression against previously solved cases.

Use evaluation results to choose the simplest model and architecture that satisfy the requirement. Do not choose complexity first and construct an evaluation that merely confirms it.

When an agent or model changes, rerun the relevant evaluation set. Model behavior is a dependency and can change independently of application code.

Record every eval run per LOGGING.md ("Eval-reproducibility record") — corpus version, pin sha256, driver, model ID, config, wall time — so the next ticket re-runs, not re-derives.

**The common failure:** shipping because the deterministic test suite passes while the actual model behavior was assessed through a handful of successful manual examples.

## 8. Preserve Human Control at Consequential Boundaries

**Make human involvement purposeful, not ceremonial.**

Do not require approval for every harmless read simply to claim a "human in the loop." Place approval where it changes risk: before a consequential action whose target, scope, or effect the human can meaningfully review.

Escalate when:

- failure or retry thresholds are exceeded;
- the agent lacks required information;
- user intent remains materially ambiguous;
- policy requires approval;
- an action crosses a defined risk threshold;
- the system cannot establish a safe basis to continue.

**Approval describes the actual operation being authorized.** If the target, scope, environment, cost, or impact materially changes afterward, re-evaluate the approval rather than treating the earlier consent as universal.

| Thought | Reality |
|---|---|
| "We have human-in-the-loop" | Approval on every harmless read is ceremony, not control. Approval belongs where it changes risk: the consequential action a human can actually review. |

**The common failure:** asking for broad approval at workflow start and then allowing the agent to choose a materially different destructive action several steps later.

**Never ask the human what you can determine by running something.** Before escalating a "which approach" or "what should this do" question, classify it: if the answer is a fact you could observe by running a command — behavior, timing, layout, output, performance, even whether an eval separates two options — it is not the human's to answer. Run it, observe it, let the result decide. Reserve the question for a genuine product or preference call no experiment can settle.

- Why: a question that can be answered by observation taxes the human's scarcest resource — attention. An experiment answers it with evidence instead of opinion, and "the agent lacks required information" (§8 escalation) only fires for information no command can produce.
- Bad: asking the human whether the cache should be per-request or per-worker, when a two-command timing check settles it. Good: run the check, report the numbers, decide — and ask the human only about the call no experiment settles.
- Boundary: observation is never a license to do the irreversible thing. Deploys, deletions, and customer messages still pause for the human — and a posted message can't be un-posted: team chat, ticket updates, and anything externally visible are consequential actions, not free experiments. Under a full-autonomy grant, decide-and-report; under the grant's limits, the human still owns the call.

---

## 9. Orchestrating Multiple Agents

When one agent dispatches others, **the orchestrator owns verification.** A subagent's report is a claim, not a fact.

**Verify independently, in-band.** After a worker completes, check the resulting state directly — the files changed, the tests run, the artifacts produced — rather than trusting the worker's summary. A worker that reports success from the wrong directory, or self-certifies its own review, is caught only by checking ground truth.

**Make handoffs file-backed.** Do not rely on transcript inheritance between stages: each stage writes its output to a named file, and the next stage is pointed at that file. A verifier that cannot see the evidence must refuse to fabricate findings from hints.

**Pin context; do not describe it.** Give a worker the literal absolute paths it will touch, not a "work from this directory" instruction it must translate. Where location matters, require the worker's first action to confirm its actual location before touching anything.

**Keep role separation real.** A reviewer that also implemented the change is not an independent reviewer. Adversarial review works only when the reviewer has no stake in the outcome — separate the roles, and treat self-approval as a process failure even when the underlying work is correct.

**Keep the verifier blind.** The verifier receives the task, the rubric, and the evidence. Blindness applies to verdict passes; diagnostic passes may inspect the maker's reasoning. A verifier that reads the maker's reasoning nods along with it; separation of reasoning is what makes the review independent. Loop mechanics: `DEV-LOOP.md`.

**Watch spawn volume.** ≤6 spawns per rolling 2 hours (AGENTIC-SAFETY.md, "Agent Spawn-Volume Advisory") — each agent is a new poisonable context, and volume makes verifying their reports harder.

**Bound worker authority.** Delegation is intersection (TRUST-CLASSIFICATION.md, Rule 7): a worker acts only within the overlap of each party's authorization, never the union — the narrower grant wins.

**Climb the coordination ladder only when the rung below fails.** Five levels, ordered by coordination cost: (1) one agent with good practices — the default; (2) subagents, for side work that would flood the main context; (3) headless pipelines, for batch work over many items; (4) parallel sessions in separate worktrees, for independent workstreams; (5) agent teams, for parallel exploration with communication between workers. Move up only when the current level demonstrably fails — never because parallelism sounds faster.
*Why: the top of the ladder pays only for the shape that earns it. Anthropic's multi-agent research system reported a 90.2% improvement over a single agent on an internal research eval — parallel exploration with cross-communication, the level-5 case, not routine implementation. The gain belongs to the shape, not to the count.*

**Parallelism is bought, not free.** Token spend scales linearly with agent count — five teammates cost roughly five single-session budgets at once — while coordination failures scale worse than linearly. A level-5 team that saves an hour of wall-clock time and spends five hours of tokens plus a merge conflict has not saved anything.

**Parallel work must be truly independent.** Fan out only over workstreams that do not write the same files, rows, or state. Shared writable state needs a claim or fencing mechanism first (ARCHITECTURE.md §4.1) — otherwise the workers belong in one session. Two agents writing the same tree without a claim is a race, not parallelism.

**Log every handoff.** One line per handoff: who handed what to whom, with the artifact path. A handoff with no record is un-auditable by construction — when the merge goes wrong, the log is the only map.

**Parallel implementations change together, or the debt is named in the PR.** When the same behavior lives in two implementations — two languages, two repos, two agents' trees — a behavior change lands in all of them together. When it can't, the PR states the matching change still owed, so the counterpart is a tracked handoff, not a discovery someone makes at the next divergence.
- Why: parallel implementations drift one unmirrored fix at a time, and nothing in either tree announces the gap — the note in the PR is the only place the debt exists until it's paid.
- Bad: the Python implementation gains a retry cap; the JS one keeps retrying, and the difference surfaces as a "platform bug" months later. Good: both land together — or the Python PR says "JS matching change owed" where a reviewer can hold it.
- Boundary: a deliberate staged change under a versioned contract that tolerates skew is staging, not drift — the owed counterpart still gets named, with the version that closes it. (langchain-ai/langgraph `AGENTS.md:55-56`; translation: Python/JS implementations → any parallel implementations of one behavior)

**A task the direction rules out gets named, not quietly implemented.** When a task asks for something the project's stated direction forbids — a feature in a maintenance-only surface, agent ergonomics in the runtime layer — say so and propose the alternative at the layer where it belongs, instead of implementing the ask as written.
- Why: quiet compliance converts a direction decision into a fait accompli; the diff merges before anyone with the direction in mind sees that it was crossed.
- Bad: asked for a convenience hook in the runtime, the agent adds it because the task said so. Good: "the runtime rules this out; the harness layer is where it belongs — here's that version."
- Boundary: this fires on stated direction, not on the agent's taste — a task that merely looks suboptimal gets the simpler-approach note (CODE-QUALITY.md §6), not a refusal. (langchain-ai/langgraph `AGENTS.md:57-58`)

**The common failure:** chaining agents on prose handoffs, accepting "done, all green" at face value, and discovering three stages later that stage one edited the wrong tree.

**Re-sync the router on the same trigger.** Add, rename, remove, or re-fit a rule → update the routing map (README table) in the same pass. A new entry the map never mentions, or a stale one it still routes to, is a router that lies.

- Why: agents trust indexes more than they verify them; staleness accumulates exactly where nobody re-reads.

**Name the invocation tool.** When one instruction tells the agent to invoke another skill or agent, spell out the tool call — not a `/name` mention or a cross-file link. A step needing two skills is two calls, stated as such.

- Why: a bare mention is a hint the model must interpret; a named tool call is an instruction it can execute.

---

## 10. Shape Responses So the Reader Can Act

**Start with the answer; end when the answer is done.** No preamble, no recap,
no closer. Ban the openers ("Great question," "Let me look…", "I'll…"), the
post-task recaps ("I've now done X, Y, Z, which means…"), and the closers
("Hope this helps," "Let me know if…"). First line carries the verdict. The
last line is the next action when one exists (see below); otherwise it
carries what just happened.
*Why: readers act on the first line they read — everything before the payload
is working-memory tax, and across compacted sessions a buried verdict is a
lost verdict. This governs every subagent final report, every bot comment,
every overnight status message.*
*Bad:* "Great question! I dug into the failure and here's what I found…" —
verdict in paragraph three.
*Good:* "Root cause: missing auth header on the token-refresh call. Fix: add
it in `refresh()`." — then the detail.
Boundary: when asked to explain or walk through, the body runs as long as the
topic needs (headers for skimmability) — still no preamble, still no closer.

**Lead with the next action.** If the answer is a command, path, or snippet,
it goes first — prose after, if at all. The friction between "got it" and
"done it" is where work dies; a first-line action makes the verdict scannable
in reports.
Boundary: when there's no action (pure verdict), answer-first already covers
it.

**Restate state every turn; never narrate the plan twice.** "Step N of M done:
X. Next: Y." — one line restores position across turns (and across
compaction). With a task/plan tool, the checklist does the restating; do not
*also* narrate the full plan as prose — dual restatement doubles context
cost.
Boundary: one line, not a status paragraph.

**State errors matter-of-factly: cause, then fix.** Ban the alarm phrases ("Uh
oh," "Oh no," "There seems to be a problem") — they consume attention without
carrying information. The complete diagnostic payload is cause → fix.
Boundary: doesn't ban uncertainty — "cause unknown, here are the two leading
hypotheses" is matter-of-fact.

**End with one concrete next action, doable in under two minutes.** If
anything is left open, name ONE thing the reader can do in under two minutes
— even "open the file" counts. An open thread without a next step stalls; the
two-minute bar makes starting trivial.
Boundary: only when something is actually left open — no manufactured
next-actions on closed work.

**Never ask what you can read; cap intake at four.** Detect stack, test-runner, linters, CI from the repo first; report in two lines; ask only the remainder — max four questions, each with defaults.
*Why: ungrounded questions tax working memory and produce guess-configs; bounded intake makes "I don't know" a complete answer.*
Boundary: genuinely unknowable preferences (values, taste) still get asked — the cap applies to knowables.
