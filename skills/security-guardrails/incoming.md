# Incoming code

Guardrails for secrets, dependencies and static analysis.

## Choose

An existing check wins. Otherwise:

| Check | Tool | Blocks |
|---|---|---|
| Secrets | gitleaks CLI | any new secret |
| Dependencies | the ecosystem's own audit, else osv-scanner | new advisories rated high or critical |
| Static analysis | the stack's security linter, else Semgrep CE | new findings rated high or critical |

Lower severities warn. Block an advisory with no rating, and say so in the plan.

- gitleaks: call the CLI directly. `gitleaks-action` has its own license, needs a key for organisation repositories and may collect telemetry. The CLI was in security-patch-only mode in 2026; check its state, and if unmaintained, name a successor in the plan.
- Semgrep: pass a named ruleset (`--config p/<name>`) and `--metrics=off`; `--config auto` sends metrics. `--baseline-commit <base>` limits results to new findings, and `ERROR` is the high tier. Registry rules are licensed for internal use and may not be redistributed, so reference them by name.
- Dependency audits compare **base and head**: audit both, and fail on advisory-and-package pairs present only in head, filtered by severity from the JSON output. An ignore list of existing advisories would commit the existing findings, so it is not a baseline. osv-scanner has no severity threshold of its own.
- An advisory published after a dependency was added appears in both base and head and does not block. Recommend a scheduled audit.

## Pre-commit

Secret scanning only, on staged changes (`gitleaks git --pre-commit --staged --redact`). A missing scanner fails the hook with the install instruction.

Use the existing hook manager. Without one, commit `.githooks/pre-commit` (executable) and document `git config core.hooksPath .githooks`, which each clone runs once. That setting disables everything in `.git/hooks`, so if hooks exist there or `core.hooksPath` is already set, add the check to what is in use or ask the user.

## CI

Add a job to the existing CI. With no CI on a GitHub repository, create a workflow; elsewhere CI is a recommendation. The job runs on pull requests and on pushes to the default branch, and:

- scans only the new range: secrets with `gitleaks git --redact --log-opts="<base>..HEAD"`, so history findings do not fail it. Fetch enough history to resolve `<base>`, and define it for a first push, where the previous commit is all zeros.
- runs the dependency audit and static analysis against the same base
- runs `sh <path>/check-suppressions.sh <base>`, copied from [scripts/check-suppressions.sh](scripts/check-suppressions.sh)
- fails when a scanner cannot run or exits with an error
- redacts secrets in its logs

Harden the job: tools pinned to a version and verified by SHA-256 stored in the config, actions pinned to a full commit SHA, `permissions: contents: read`, no repository secrets, and `pull_request` as the trigger (`pull_request_target` runs untrusted code with write access).

A pull request can edit the job and scanner config it is checked by. List as manual steps: require this check in branch protection, and require review for guardrail files (for example with CODEOWNERS).

## Suppressions

Every suppression carries `suppression-reason: <why>` in a comment on the line above. [scripts/check-suppressions.sh](scripts/check-suppressions.sh) enforces this for added lines. Extend the `markers` pattern in it, and in the agent hook, with the markers of each chosen tool (such as `nosec` or `eslint-disable`). Ignore files that take entries without markers (`.gitleaksignore`, `.semgrepignore`) are covered by review and the agent's ask rules.
