## 1. `README.md` (Human Front Door + Agent Router)

**Include & why:** 1-sentence value prop at top (satisfies 30-second rule for humans; anchors domain terms for agents), copy-pasteable quickstart with language-tagged fences (deterministic bootstrap), and a documentation map routing agents to `AGENTS.md` and humans to `docs/`.
**Leave out:** Directory trees (rot fast; agents run `ls`), API flag tables (move to `docs/`), coding style rules (belong in `AGENTS.md`/linters), badge walls, and contributor grids.

````markdown
# <Project Name>

<One sentence: what this does and for whom.>

## Quickstart
```bash
<install command>
<run or verify command>
```

## Key Capabilities
- <Capability 1>
- <Capability 2>
- <Capability 3>

## Documentation
- **AI Agents:** Read [AGENTS.md](./AGENTS.md) before editing code.
- **Architecture:** [ARCHITECTURE.md](./ARCHITECTURE.md)
- **Guides, ADRs & Runbooks:** [docs/README.md](./docs/README.md)
- **Contributing & Security:** [CONTRIBUTING.md](./CONTRIBUTING.md) · [SECURITY.md](./SECURITY.md)

## License
<License name> — see [LICENSE](./LICENSE).
````
