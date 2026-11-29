# Templates

## `docs/agent-bans.md`

At most about 150 lines. Omit empty sections. Findings and counts stay out of this file.

```markdown
# Banned constructs

## Bans
### <construct>
- Rule [<source label>]: <what is banned>. Use <replacement>.
- Source: <URL, or user preference>
- Check: `<rule name>` in `<path>`
- Sanctioned exceptions: <paths and why, or none>
- Status: <Proven, or Untested: reason>

## Guidelines
- Guideline [<source label>]: <advice no check can enforce>, <URL>

## Run
`<ban check command>`

## Setup
- <one-time step per clone, branch protection>

## Skipping a ban once
Put `suppression-reason: <why>` in a comment on the line above the suppression.

## Rules for coding agents
- Rule [agent-bans]: Write the replacement. Fix the cause of a ban error rather than its message.
- Rule [agent-bans]: Ask before adding a suppression or exception, or changing a ban, its check or its baseline.

## Dropped
- <construct>: <reason>, so a rerun does not propose it again

## Limits
- <what gets through>
```

Source labels: user preference, framework guidance, general practice.

## `AGENTS.md`

Add this block to the root file. Without a root `AGENTS.md`, create one holding only the block.

```markdown
## Banned constructs
Mandatory. Read [docs/agent-bans.md](docs/agent-bans.md) before writing or changing code.
```

Make sure Claude Code loads it: create `CLAUDE.md` containing only `@AGENTS.md`, or add that line at the top of an existing one. Leave a file that already imports or symlinks to it.
