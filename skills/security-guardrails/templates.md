# Templates

## `docs/security-guardrails.md`

At most about 150 lines. Omit empty sections. Findings stay out of this file.

```markdown
# Security guardrails

## Guardrails
| Blocks | Where | Config | Run locally | Status |
|---|---|---|---|---|
| <violation> | <pre-commit, CI or agent> | `<path>` | `<command>` | <Proven, or Untested: reason> |

## Setup
- <one-time step per clone, tool install with version, branch protection>

## False positives
Confirm the finding is false, then suppress that finding alone, with `suppression-reason: <why>` in a comment on the line above. A real secret is rotated, not suppressed.

## Rules for coding agents
- Rule [security-guardrails]: Leave secret files unread, and keep secret values out of code, logs and chat.
- Rule [security-guardrails]: Ask before a destructive command, a suppression or a change to guardrail config.
- Rule [security-guardrails]: Leave force-pushing and skipping hooks to a person.

## Rules
- Rule [source label]: <security expectation no guardrail can check>

## Limits
- <what gets through>
```

Under Rules, propose only expectations that apply to this repository and that no guardrail checks. Format: `- Rule [source label]: <statement>`, or `Guideline` for advice. Source labels: user preference, repository convention, framework guidance (with URL), general practice (with URL). Where `docs/engineering-standards.md` already states one, link to it instead.

## `AGENTS.md`

Add this block to the root file. Without a root `AGENTS.md`, create one holding only the block.

```markdown
## Security
Mandatory. Read [docs/security-guardrails.md](docs/security-guardrails.md) before handling secrets, adding a dependency, running a destructive command or changing a guardrail.
```

Make sure Claude Code loads it: create `CLAUDE.md` containing only `@AGENTS.md`, or add that line at the top of an existing one. Leave a file that already imports or symlinks to it.
