# zrldy-skills

Agent skills by zrldy.

## Install

Requires Node.js 22.20 or later.

```sh
npx skills add zrlldy/zrldy-skills --skill agents-tree
```

## Skills

### agents-tree

Analyzes a repository, researches guidance for its stack, and builds a hierarchy of `AGENTS.md` files, with a `CLAUDE.md` bridge beside each. It also writes `docs/engineering-standards.md`: rules and guidelines drawn from your preferences, the repository's conventions, a built-in baseline (simplicity, naming, minimal comments) and official stack guidance, each labelled with its source. Run it again later to refresh only what changed.

- Writes documentation only. Improvements go to `docs/architecture-recommendations.md`. It runs tests, builds or other commands from your repository only if you approve each one.
- Shows a plan and waits for your approval before writing. You can change or drop any standard.
- Invoke it yourself (`/agents-tree` in Claude Code). Claude Code never triggers it automatically; other agents may ignore that setting.

## License

[MIT](LICENSE)
