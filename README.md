# zrldy-skills

Agent skills by zrldy.

## Install

Requires Node.js 22.20 or later.

```sh
npx skills add zrlldy/zrldy-skills --skill agents-tree
```

## Skills

### agents-tree

Analyzes a repository, researches architecture guidance for its stack, and builds a hierarchy of `AGENTS.md` files, with a `CLAUDE.md` bridge beside each. Run it again later to refresh only what changed.

- Writes documentation only. Improvements go to `docs/architecture-recommendations.md`.
- Shows a plan and waits for your approval before writing.
- Invoke it yourself (`/agents-tree` in Claude Code). Claude Code never triggers it automatically; other agents may ignore that setting.

## License

[MIT](LICENSE)
