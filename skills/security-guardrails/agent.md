# Coding agent

Enforced guardrails cover Claude Code, through the committed `.claude/settings.json`. Other agents get the written rules only; say so in the plan.

## Settings

Merge into the existing file. Adjust to the survey: secret file names, hook and scanner config paths, and the repository's own destructive commands (database reset or drop, infrastructure destroy). Report any existing `allow` rule the new rules override.

```json
{
  "permissions": {
    "deny": [
      "Read(.env)",
      "Read(.env.*)",
      "Read(!.env.example)",
      "Bash(git push --force*)",
      "Bash(git push * --force*)",
      "Bash(git push -f)",
      "Bash(git push -f *)",
      "Bash(git push * -f)",
      "Bash(git push * -f *)",
      "Bash(git push * +*)"
    ],
    "ask": [
      "Bash(rm -r*)",
      "Bash(rm -fr*)",
      "Bash(git reset --hard*)",
      "Bash(git clean *)",
      "Bash(git commit --no-verify*)",
      "Bash(git commit * --no-verify*)",
      "Bash(git commit -n *)",
      "Bash(git config core.hooksPath *)",
      "Edit(/.claude/settings.json)",
      "Edit(/.claude/settings.local.json)",
      "Edit(/.claude/hooks/**)",
      "Edit(/.githooks/**)",
      "Edit(/.github/workflows/**)",
      "Edit(.gitleaks.toml)",
      "Edit(.gitleaksignore)",
      "Edit(.semgrepignore)",
      "Edit(osv-scanner.toml)",
      "Edit(check-suppressions.sh)"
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
    ]
  }
}
```

Copy [scripts/ask-on-suppression.sh](scripts/ask-on-suppression.sh) to `.claude/hooks/`. `onFailure` needs Claude Code 2.1.295 or later; older versions let the edit through when the hook fails. Check the syntax against the current [permissions](https://code.claude.com/docs/en/permissions) and [hooks](https://code.claude.com/docs/en/hooks) docs.

A `!` rule carves paths only out of rules listed before it. A middle `*` needs text in its place, hence the paired `git push` rules.

## Limits

State these in the plan and in the written doc. This is a guardrail, not a sandbox:

- Bash rules match command text. `git -C . push -f`, `sh -c`, a script, or another spelling of a flag gets through.
- Read rules miss recursive searches such as `grep -r` and programs that open files themselves.
- The suppression hook sees file edits, not writes made through shell commands. CI is the backstop.
- Hook prompts under `bypassPermissions` are undocumented; `dontAsk` denies whatever would prompt.
- The hook needs `sh` on the developer's machine.

## Prove

In the target repository, try only harmless actions:

- Read a planted `.env.guardrail-test` holding no secret: denied. Create it with a shell command, and delete it afterwards.
- `git push --force --dry-run guardrail-test-no-such-remote`: denied. Confirm first that no remote has that name.
- Pipe sample tool input into the hook, once with a marker and once without.

If a rule does not apply in this session, mark it untested and ask the user to retry in a new one. Ask rules are untested unless the user saw the prompt.
