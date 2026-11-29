---
name: security-guardrails
description: Add checks that block secrets, vulnerable dependencies, insecure code and risky coding-agent actions in a repository.
disable-model-invocation: true
---

# security-guardrails

Put **guardrails** in the target repository: checks that block a security violation, either in code entering it or in what a coding agent does there.

Three constraints hold in every step:

- **Config only.** Write guardrail config, hooks, CI jobs, `docs/security-guardrails.md`, the Security block in `AGENTS.md` and its `CLAUDE.md` bridge. Application code and dependency versions stay untouched; fixes and runtime hardening (auth, headers, rate limits, input validation) are recommendations.
- **New violations block; existing findings are reported.** An **existing finding** is a violation already in the repository or its history. Report it in chat only, secret values redacted. Scan reports go to a temporary directory outside the repository and are deleted afterwards; committed files hold no findings.
- **Free and local.** Use free tools that need no account and upload no source code. Anything hosted or paid is a recommendation.

## 0. Choose the path

If `docs/security-guardrails.md` exists, this is a rerun: run steps 1 to 5, treating each guardrail it lists as present only once its config exists, is wired in and passes step 5 again. Check that pinned tools are still maintained. Plan only gaps and broken guardrails; with none, say so and stop.

## 1. Survey

Read the manifests, lockfiles, CI config, hook manager config, existing scanner and linter config, `.gitignore`, `.claude/`, agent and security docs, and how the repository is hosted. Check `git config core.hooksPath` and the active files in `.git/hooks`. List secret files by name; leave their contents unread.

Done when the stack, CI, hook manager and secret file names are each named or marked absent, and every existing check is mapped to what it blocks.

## 2. Choose checks

Follow the "Choose" section of [incoming.md](incoming.md) and read [agent.md](agent.md). Keep any check the repository already has and add only what is missing. Research current tool versions, maintenance state and security guidance for the stack, preferring official documentation and recording URLs. Send only public technology names and versions in queries. Without web access, say so in the plan and pin only versions you can verify locally.

Done when secret scanning, dependency audit, static analysis and agent guardrails each have a tool and pinned version, an existing check, or a stated reason for having none.

## 3. Plan, then stop

Show the user:

- each file to create or edit, with the reason and what it blocks
- each tool to download or install, with its version, and each scan to run
- what leaves the machine (dependency audits send package names and versions, private ones included) and tool license limits
- the written rules, one line each, with source label, for the user to approve, change or drop
- conflicts with existing config or docs
- recommendations, one line each, and the limits of what will be enforced

Then end your turn. Write, install and scan only after the user approves this plan.

## 4. Write

Follow [incoming.md](incoming.md), [agent.md](agent.md) and [templates.md](templates.md). Existing files hold human work: merge, keep their content and report conflicts. Write `.claude/settings.json` last, since its hook and ask rules apply to your own edits. Before writing a tool command, confirm its flags with `--help` at the pinned version.

Done when every approved file is written and each guardrail is wired to something that runs it.

## 5. Prove

Feed each guardrail one planted violation and one clean input. Use a scratch repository outside the target, with copies of the config, for scanners and hooks. A guardrail is **proven** when it blocks the first and passes the second; otherwise fix it or mark it **untested** with the reason.

- Secrets: generate a random fake token at run time in a format the scanner detects (documented example keys are often allowlisted).
- Dependencies: a lockfile that gains a package version with a known high advisory.
- Static analysis: a file with a pattern the ruleset rates high.
- Suppressions: `sh scripts/test.sh` from this skill's directory, then the copied scripts on a planted marker.
- Agent rules: see "Prove" in [agent.md](agent.md).
- CI: run the job's commands locally. The workflow itself stays untested until it runs on the host.

Done when every guardrail is marked proven or untested in `docs/security-guardrails.md`.

## 6. Report

Run the approved scans for existing findings. Report them in chat, redacted, worst first. A secret found in the files or history is urgent: tell the user to revoke and rotate it at its provider, update its users and check access logs. Rewriting history does not undo a leak, and is the user's decision to make.

Finish with the files written, each guardrail's status, the manual steps (branch protection, per-clone hook setup) and the recommendations. Check `git status` shows only planned changes beyond what was there before.
