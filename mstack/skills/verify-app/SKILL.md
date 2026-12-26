---
name: verify-app
description: Use when an app has no scripted way to prove its real behavior — or when the scripted way it has may have rotted. This skill generates project-local verification skills and keeps them honest. Not for one-off manual checking — prove-it.
---

## When to use

The project needs a repeatable way to operate the actual app and confirm behavior — start it, walk a user path, keep the evidence — and either has nothing or hasn't re-checked what it has since the app changed. Phase A generates the skill; Phase B maintains it.

## Load references first

Paths are skill-relative; this skill is self-contained.

- **Generating (Phase A):** read `references/phase-a-generate.md` before interviewing the repo, and `references/six-section-template.md` before writing the generated skill.
- **Maintaining (Phase B):** read `references/phase-b-maintain.md` before auditing — it holds the audit machinery and the three live-drive invariants.

## Procedure

### Phase A — Generate the `verify-<app>` skill

1. **Interview the repo, not the operator** — surface, run, drive, observe, isolate.
2. **Fix a broken base first** — repair it, or report exactly what's wrong, before generating; product-code repairs beyond build/boot scope follow the wait-or-report gate in the reference.
3. **Write the skill to the six-section template** — Launch, Doctor, Drive, Evidence, Cleanup, Helpers — grounded in interview findings, no placeholders.
4. **Map the features** — `features/` index plus one file per user-facing feature (top 3–5 to start).
5. **Prove it end to end before handoff** — execute its own instructions once; until then it is a draft, not a handoff.
6. **Ship it to the target repo, never to mstack/.** It lives where the app lives.

### Phase B — Maintain the generated skills

7. **Audit on a schedule, feature by feature** — map-index drift check, then a read-only source wave per feature file.
8. **Drive every feature live** — source agreement is not coverage; hold the reference's three invariants (Doctor gating, evidence survival, nothing outlives its drive) through the whole pass.
9. **Pick one outcome per skill and say which:** clean / changed / blocked — never fake coverage.
10. **Never touch product code during an audit.** Edit scope is the verification skill's own directory; a product regression is reported, never hidden by editing docs.

## Output

- **Phase A:** the generated skill's path in the target repo, plus the end-to-end proof — which user path was driven, what evidence was captured, where it lives. Phase A also names every product-code touch the base repair made, and which repair-gate alternative was taken (wait or report) and why.
- **Phase B:** per skill, one verdict — clean / changed / blocked — each with the evidence behind it, the features covered live, and any verified-unreachable feature with its named prerequisite.
