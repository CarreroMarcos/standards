---
name: ketchup
description: Use when the user returns after time away, asks "where do things stand" or "what needs me", or several runs have parked waiting calls — and every call must be decidable from the reply alone. Not for starting the parked work itself, or building a run's reviewable trail — show-work.
---

## When to use

Work has accumulated while the operator was elsewhere: finished runs, parked holds, open PRs, choices nobody made. Reach for `ketchup` to compress that backlog into one reply the operator can act on without opening anything else. It reports and queues decisions; it never makes them, merges, or restarts parked work.

## Procedure

1. **Collect from the record, not from memory.** Read the run state, ledgers, PR states, and parked notes as they are now. A status recalled from an earlier session is a rumor — verify each item against its source before it enters the reply.
2. **Lead with the story, briefly.** What changed since the operator last looked, in a few lines: what shipped, what is blocked, what is waiting. Detail belongs in the waiting calls below, not in the preamble.
3. **Make every waiting call decidable from the reply alone.** Each call carries, in this order:
   - **The pick** — the recommended option, stated first, not buried under alternatives.
   - **The evidence** — the one fact or pointer that decides it.
   - **The risk** — what goes wrong if the pick is wrong, and what waiting costs.
   - **The link** — where the full record lives, for the operator who wants it.
   A call missing any of the four is not ready to queue; go get the missing piece instead of forwarding the gap.
4. **Name the default.** Every call states what happens if the operator does nothing — hold, expire, proceed — so silence is also a decision with a known outcome.
5. **Keep finished work finished.** Shipped and closed items get one line each. Never re-raise a call the operator already decided; a decided item that reappears teaches the operator to skim the whole list.

## Output

- **Since you last looked** — the short story: shipped, blocked, waiting.
- **Waiting on you** — one block per call: pick, evidence, risk, link, default if ignored. Or `none` — say so plainly.
- **Closed** — one line per finished item, or omitted when there are none.
