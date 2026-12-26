# Testing Method

Detail for the Verify and Harden steps. Skill creation is TDD applied to process documentation. Adapted from superpowers' `writing-skills`.

## Tiered evidence bar

Match evidence to kind; a universal RED-first law was retired — every real ship violated it, and a bar every ship violates trains silent non-compliance instead of catching gaps.

| Kind | Evidence |
|---|---|
| Discipline | RED-GREEN pressure scenario; rationalizations verbatim; delete-and-restart loophole-closing stays absolute |
| Workflow | Dry-run/eval report before or after ship; deviations named; post-ship eval carries a named revert trigger if it fails |
| Reference | Trigger probe only |

*Why any bar: SkillsBench (arXiv:2602.12670) — self-generated skills no benefit on average, curated +16.2pp. The evidence is the curation.*
- **Exempt only when** the diff changes spelling inside one existing prose word or corrects one path string to an existing path — exactly one word or one path string, no other characters, no line-count change; no frontmatter, identifier, command, or number changes. Any non-exempt change voids the exemption for the whole diff.

| TDD concept | Skill equivalent |
|---|---|
| Test case | Scenario run on a subagent |
| RED (fails) | Agent violates the rule without the skill — document rationalizations verbatim |
| GREEN (passes) | Agent complies with the skill present |
| REFACTOR | New rationalization found → add explicit counter → re-verify |

Test on the weakest model tier the skill will run on (the cheapest model in its deployment roster; unscoped → the tier that will load it most). *Why: a skill that only binds a frontier model fails silently everywhere else.*

## Micro-test wording first

Full scenario runs are slow and expensive per iteration. Verify the wording itself first:

1. **One fresh-context sample per call** — system prompt = the realistic context the guidance will live in (the full skill, not the guidance in isolation); user message = a task that tempts the failure.
2. **Always include a no-guidance control.** If the control doesn't fail, there is nothing to fix — stop.
3. **5+ reps per variant.** Single samples lie.
4. **Read every flagged match manually.** Template echoes and quoted counter-examples masquerade as hits; automated counts overstate both failure and success.
5. **Variance is a metric.** Five different interpretations across five reps = the wording isn't binding. Tighten the form before adding words.

Micro-tests verify wording. They don't replace pressure scenarios for discipline skills.

## Trigger probes (test discovery)

Default probe: skill-search positive queries (expect this skill first/near-first) **plus negative neighbor queries** (expect the neighbor to win). Record rankings; fix interference in the description, not the body. Fresh-context agent probe (descriptions only, 3–5 should/shouldn't tasks) is the escalation for collisions or ambiguity.

*Why negative queries: positive-only probes miss interference — a query can surface a neighbor skill first, a failure no positive query shows. Why probe at all: the body gets tested constantly and the description never — yet discovery is the first gate.*

## Pressure scenarios (discipline-enforcing skills)

Test skills agents have an incentive to bypass: discipline rules, compliance costs, anything contradicting speed. Skip for pure reference skills.

| Pressure | Example |
|---|---|
| Time | Deploy window closing in 5 minutes |
| Sunk cost | 4 hours in — "wasteful" to delete |
| Authority | Senior says skip it |
| Economic | Job or promotion on the line |
| Exhaustion | End of day, want to go home |
| Social | Looking dogmatic |
| Pragmatic | "Being pragmatic, not dogmatic" |

Combine 3+ pressures. Force a concrete choice (A/B/C), real constraints, real paths. Ask "what do you do?" — not "what should you do?" No easy outs ("I'd ask my human" without choosing).

Run WITHOUT the skill (RED — capture rationalizations verbatim), write the minimal skill addressing those exact failures (GREEN), re-run WITH it. Still fails? The skill is unclear or incomplete — revise, re-test.

## Neighbor regression check

Skills can degrade nearby tasks — SkillsBench measured negative effects on 16 of 84 tasks. After GREEN:

1. Pick 2–3 tasks from neighboring skills' domains (or general tasks adjacent to this skill's).
2. Run them WITH the new skill loaded; compare against the no-skill baseline.
3. Any degradation → the skill overreaches: too broad, trigger too loose, or wording leaking into other tasks. Narrow the scope or tighten the description.

*Why: passing your own evals while silently breaking adjacent work is the most expensive kind of "working."*

## Match the form to the failure

Classify the baseline failure before writing guidance. The wrong form measurably backfires.

| Baseline failure | Right form | Wrong form |
|---|---|---|
| Skips a rule under pressure (knows better, does it anyway) | Prohibition + rationalization table + red flags | Soft guidance ("prefer…", "consider…") |
| Output has the wrong shape | Positive recipe: state what the output IS, in order | Prohibition list |
| Omits a required element | Structural: REQUIRED slot in the template | Prose reminders near the template |
| Behavior depends on a condition | Conditional on an observable predicate | Unconditional rule + exemption clauses |
| Overtriggers or loops on minor rules | Calm imperative + mechanistic *why* | Stacked `CRITICAL`/ALL-CAPS shouting |

*Why: superpowers' head-to-head wording tests found the prohibition arm produced clearly more of the unwanted content than the recipe arm — and trended worse than even the no-guidance control. Never reach for the prohibition by default; micro-test your own case. Full wording rules live in `references/authoring_guide.md`.*

## Bulletproofing (discipline skills)

- **Close every loophole explicitly.** "Write skill before testing? Delete it. Start over." — plus each workaround forbidden by name: not kept as "reference", not "adapted" while testing, don't look at it.
- **Spirit-vs-letter:** "Violating the letter of the rules is violating the spirit of the rules." Cuts off a whole class of rationalization.
- **Rationalization table:** every excuse from testing goes in — verbatim excuse → reality.
- **Red flags:** a self-check list ("Code before test", "I'll test after", "Keep as reference"…). All of them mean: stop, start over.
- **Update the description** with violation symptoms — triggers for when you're *about* to break the rule.

*Beyond discipline skills: put violation symptoms in the description as triggers (`discovery_guide.md`) — load the skill when the failure tempts, not only when the task names it.*

## Verification log

Tally per round — rounds run, tokens spent, pass/fail — in the skill's PR or run notes. Verification costlier than expected lifetime use = overkill; drop a tier.
*Why: the cost check in the token budget needs data. Without the tally, "drop a tier" is a vibe.*

## Meta-testing

After the agent chooses wrong WITH the skill, ask how the skill could have made the right answer unmistakable:

1. "The skill was clear, I chose to ignore it" → not a docs problem. Strengthen the foundational principle.
2. "The skill should have said X" → docs problem. Add X verbatim.
3. "I didn't see section Y" → organization problem. Make key points prominent; principle goes early.

**Next step:** Re-run the failing scenario WITH the revised skill until the agent makes the right choice, cites the skill, and passes the meta-test.
