# zrldy-skills

Agent skills by zrldy.

## Install

### Claude Code plugin

Installs every skill, invoked as `/zrldy-skills:<name>`. Run inside Claude Code:

```
/plugin marketplace add zrlldy/zrldy-skills
/plugin install zrldy-skills@zrldy-skills
```

### Skills CLI

Installs single skills, invoked as `/<name>` in Claude Code. Requires Node.js 22.20 or later.

```sh
npx skills add zrlldy/zrldy-skills --skill agents-tree
npx skills add zrlldy/zrldy-skills --skill agent-bans
npx skills add zrlldy/zrldy-skills --skill security-guardrails
```

`agents-tree` runs `agent-bans` and `security-guardrails` as part of each run and stops if either is missing, so install all three. The plugin install includes all of them.

## Skills

### agents-tree

Analyzes a repository, researches guidance for its stack, and builds a hierarchy of `AGENTS.md` files, with a `CLAUDE.md` bridge beside each. It also writes `docs/engineering-standards.md`: rules and guidelines drawn from your stated preferences (said during the run or committed to the repository, never from personal instruction files), the repository's conventions, a built-in baseline (simplicity, naming, minimal comments) and official stack guidance, each labelled with its source. Run it again later to refresh only what changed.

- Writes only documentation itself; the companion skills write configuration. Improvements go to `docs/architecture-recommendations.md`. It runs tests, builds or other commands from your repository only if you approve each one.
- In the same run, also applies `agent-bans` and `security-guardrails` under one approval. Those two write configuration, hooks and CI jobs, so a full run is not documentation-only.
- Shows a plan and waits for your approval before writing. You can change or drop any standard.
- Invoke it yourself (`/zrldy-skills:agents-tree` with the Claude Code plugin). Claude Code never triggers it automatically; other agents may ignore that setting.

### security-guardrails

Adds checks that block new security violations: secret scanning in a pre-commit hook and CI, a dependency audit and static analysis in CI, and Claude Code rules that deny reading `.env` files and force-pushing and ask before destructive commands or changes to the checks. It writes `docs/security-guardrails.md` and points `AGENTS.md` at it. Run it again later to find gaps and broken checks.

```sh
npx skills add zrlldy/zrldy-skills --skill security-guardrails
```

- Changes configuration and docs only, never application code or dependency versions. Shows a plan and waits for your approval before writing, installing or scanning.
- Blocks new violations. Existing ones are reported in chat, not committed.
- Uses free tools that need no account and upload no source code. Dependency audits send package names and versions, private ones included.
- Enforced agent rules cover Claude Code only, and are not a sandbox.
- Invoke it yourself (`/zrldy-skills:security-guardrails` with the Claude Code plugin).

### agent-bans

Bans code constructs that coding agents often misuse in your stack. It searches the web for your languages and frameworks, and proposes a ban only with a cited source, a replacement and a check a tool can run. Approved bans become lint rules run in CI, in the pre-commit hook if the repository has one, and in a Claude Code edit hook, recorded in `docs/agent-bans.md` with a pointer in `AGENTS.md`. Run it again later to find new bans, broken checks and stale ones.

```sh
npx skills add zrlldy/zrldy-skills --skill agent-bans
```

- Changes configuration and docs only, never application code. Shows a plan with at most 10 bans and waits for your approval before writing, installing or linting. Linting runs the repository's own lint config, which can execute code, so review the plan's commands first.
- Blocks new use. Existing uses are reported in chat.
- Searches send only public technology names and versions. Without web access it proposes no new bans.
- The edit hook and ask rules cover Claude Code only, and are not a sandbox.
- Invoke it yourself (`/zrldy-skills:agent-bans` with the Claude Code plugin).

## License

[MIT](LICENSE)
