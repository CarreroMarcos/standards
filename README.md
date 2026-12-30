# Standards

A personal library of engineering standards for AI coding agents — researched, versioned, and written in the language agents actually follow.

The goal is simple: make AI write senior-level code instead of slop. Every rule earned its place: observed in real systems, stated as a positive recipe with its why, kept only if it changes what the agent produces.

- `AGENTS.md` — the portable starter. Drop it into any repo with `standards/` alongside; standalone, use `AGENTS-PUBLIC.md`. Its Repo-specific slots stay blank here by design (clean drop-in); this repo's own commands live in `mstack/scripts/test-lints.sh` (lint suite) and the standards/mstack docs.
- `AGENTS-PUBLIC.md` — the same starter, zero dependencies on this library. Share freely.
- `standards/` — the full library, one topic per file.
- `skills/` — portable agent skills: followable-docs, hunt-bugs, manual-reflect, mstack-router, repo-docs, simplify, skill-authoring, standards-router, write-handoff.
- `mstack/` — the multi-agent runbook system that drives goal → done-check loops.
