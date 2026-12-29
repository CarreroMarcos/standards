# Handoff note template

Omit empty sections. Absolute dates, never relative. Pointers as
`path:line`, SHA, or URL — never pasted file contents.

```markdown
# Handoff — <task> (<YYYY-MM-DD>)
Branch: <branch> @ <head SHA> · tree: clean|dirty (<files>) · scope: <one task>; out of scope: <named>

## Next action
<The single next step, imperative, with its done-check.>

## Goal and state
<What done looks like. Where work stands now — state, not transcript.>

## Decisions (settled — do not re-evaluate)
- <Decision> — because <reason>. <Pointer if recorded elsewhere.>

## Dead ends (do not retry)
- <Approach> — failed because <evidence>.

## Verification
- [fresh] `<exact command>` → <exact outcome> (<date>)
- [historical] <claim> — checked <date>, not re-run since
- [unverified] <claim the reader must check before relying on it>

## Open questions / blocked on
- <Question, who owns the answer, what proceeds without it.>

## Pointers
- Plan: <path> · PR: <url> · Key files: <path:line>, <path:line>
- Resume command: `<exact command>`
- Env vars needed (names only): <NAME>, <NAME>
```

## Scoping rubric — what earns a line

In: the next action; decisions and rulings with reasons; dead ends;
verification state with provenance; session-scoped constraints not in
standing rules; open questions with owners.

Out: transcript or play-by-play; anything the repo re-derives (code,
diffs, plan contents — point instead); durable rules (they belong in
standing files; a rule buried in a delete-once note is lost on read);
lessons (capture separately; this note is state); secrets, tokens, credentials — name the
variable only; other threads' state.

Superseded decisions: mark superseded with what replaced them, or omit.
An unmarked stale decision is a distractor the reader must spend
context disbelieving.
