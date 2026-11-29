# Enforce

## The ban check

One script, `scripts/check-bans.sh` (or where the repository keeps such scripts), is what CI, pre-commit and the edit hook all run:

- `sh check-bans.sh [file...]`, from any directory; with no files, the whole repository
- exit 0 when clean, 1 on new use, another code when the tool cannot run
- reports bans only, and new use only
- skips files its tool does not lint
- with no baseline file, compares local runs against `HEAD`

## Rules

- Prefer the existing linter's restrict rules (such as ESLint `no-restricted-imports` and `no-restricted-syntax`, or Ruff `banned-api`). Next a maintained published rule, then a custom rule. Adding a linter needs approval.
- Each message reads: what is banned, the replacement, `see docs/agent-bans.md`.
- A rule configured twice may be overwritten: in ESLint flat config a later options array replaces the earlier one. Merge into the existing entry and check the effective config for a banned file and an excepted one.
- Sanctioned exceptions are path overrides in the linter config.
- Confirm each flag and option against the docs or `--help` of the installed version.

## Existing findings

Use the linter's baseline or suppression file where it has one, such as [ESLint bulk suppressions](https://eslint.org/docs/latest/use/suppressions) (error-level rules only). Limit it to the ban rules. Otherwise run the check on base and head and fail on findings whose count per file and rule grew.

In CI, read the baseline from the base commit, so a pull request cannot add its own entries; when the base has none, use the head's and say so. Let entries that no longer match pass (ESLint exits non-zero on them without `--pass-on-unpruned-suppressions`). A renamed file may report its existing findings as new; list that under limits.

## Pre-commit and CI

With a pre-commit hook manager or hook, add the ban check on staged files. Without one, leave it to CI and the edit hook.

Add a CI job to the existing CI; with none on a GitHub repository, create a workflow, elsewhere recommend one. It runs on pull requests and default-branch pushes, runs the ban check and `check-suppressions.sh <base>`, fails when either cannot run, uses `pull_request` as the trigger, `permissions: contents: read`, actions pinned to a commit SHA and lockfile installs.

## Suppressions

A one-off skip carries `suppression-reason: <why>` on the line above. [scripts/check-suppressions.sh](scripts/check-suppressions.sh) enforces this for added lines, and [scripts/ask-on-suppression.sh](scripts/ask-on-suppression.sh) asks before an agent writes one.

Set `markers` in both to the chosen tools' suppression syntax, including file-level and inline config comments. If the repository already has these scripts (security-guardrails writes them), extend their `markers`, keep their excludes and exclude `**/*.md` too.

## Coding agent

The edit hook and ask rules cover Claude Code. Other agents get the written rules, pre-commit and CI.

Copy [scripts/lint-on-edit.sh](scripts/lint-on-edit.sh) and `ask-on-suppression.sh` to `.claude/hooks/`, and merge into `.claude/settings.json`, replacing the paths with the repository's own:

```json
{
  "permissions": {
    "ask": [
      "Edit(/.claude/settings.json)",
      "Edit(/.claude/settings.local.json)",
      "Edit(/.claude/hooks/**)",
      "Edit(/.githooks/**)",
      "Edit(/.github/workflows/**)",
      "Edit(/docs/agent-bans.md)",
      "Edit(/scripts/check-bans.sh)",
      "Edit(/scripts/check-suppressions.sh)",
      "Edit(/eslint.config.mjs)",
      "Edit(/eslint-suppressions.json)",
      "Bash(*--suppress-all*)",
      "Bash(*--suppress-rule*)"
    ]
  },
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Edit|Write|NotebookEdit",
        "hooks": [
          {
            "type": "command",
            "command": "sh",
            "args": ["${CLAUDE_PROJECT_DIR}/.claude/hooks/ask-on-suppression.sh"],
            "onFailure": "block"
          }
        ]
      }
    ],
    "PostToolUse": [
      {
        "matcher": "Edit|Write|NotebookEdit",
        "hooks": [
          {
            "type": "command",
            "command": "sh",
            "args": [
              "${CLAUDE_PROJECT_DIR}/.claude/hooks/lint-on-edit.sh",
              "${CLAUDE_PROJECT_DIR}/scripts/check-bans.sh"
            ]
          }
        ]
      }
    ]
  }
}
```

Cover every file that can weaken a ban: each linter config and baseline file, and the command that regenerates a baseline. `onFailure` needs Claude Code 2.1.295 or later. Check the syntax against the current [permissions](https://code.claude.com/docs/en/permissions) and [hooks](https://code.claude.com/docs/en/hooks) docs. Ask rules are untested unless the user saw the prompt.

## Limits

State these in the plan and in the written doc:

- A lint rule matches syntax. Aliases, re-exports or generated code can get past it.
- The edit hook runs after the write and does not see writes made through shell commands. Ask rules match command text. CI is the backstop.
- A pull request can edit the config it is checked by. Recommend requiring the CI check and review of those files (for example with CODEOWNERS).
- The hooks need `sh` on the developer's machine.
