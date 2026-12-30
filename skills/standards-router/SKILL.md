---
name: "standards-router"
description: "Use when a non-trivial task needs the governing engineering standard before acting — writing or changing code, tests, debugging, reviewing, designing architecture, handling secrets, or giving agents tools — routes to the standards index only. Not for trivial tasks, or for implementing the change itself."
---

# Standards Router

**Route by what you are doing, not by what a title sounds like.** The index owns the mapping. This skill only loads it.

## Workflow

1. **Name the activity in one line** — the verb phrase for the current task (reviewing a diff, writing tests, handling a credential), not the topic noun.
2. **Read the index.** Open `references/standards/README.md` (`references/standards` is a symlink to this repo's `standards/` folder). Match the row whose "when" column fits the activity; its precedence column decides overlaps.
3. **Read only the matched file.** Skip the rest of the library. A specific standard wins over a general principle; when two rules conflict, the matched file's precedence note (or ENGINEERING_PRINCIPLES.md §0) settles it.
4. **No row matches:** say so plainly and proceed on repo-local conventions. Never force a row to have an answer.
5. **Close the loop.** At the end of a non-trivial task, state which standards were consulted and why (index convention). A rule set aside gets named with its reason, recorded where the decision lives.

## Operating Rules

- **Never restate standard content here.** Rows, precedence, and rules live in `standards/` alone — a copy edited in one place rots in the other.
- **Skills are additive:** a firing skill runs alongside the routed standard; the standard still owns the procedure.
- **Project conventions win** over the library when they conflict, noted as a deviation.

**Start now:** write the one-line activity, then read `references/standards/README.md`.
