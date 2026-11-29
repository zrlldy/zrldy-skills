# Skill evals: design

## Why

The three skills have never been run against a real repository. Before changing them (for example, to support repositories that mix languages), we need a repeatable way to see what an agent actually does when it follows them, and to tell whether a change made them better or worse.

## Goals

- An eval suite in `evals/` that runs each skill against small fake repositories and scores the result.
- Cases that show how the skills handle a repository mixing TypeScript, Python and Go. These may fail at first: the point is to measure the gap before fixing it.
- A web-enabled case, run on demand, that exercises agent-bans' researched bans per language.

## Non-goals

- Fixing the skills. That comes next, driven by what the evals find.
- Running the evals in CI. Each run costs money and needs a Claude credential.
- Testing the `npx skills add` install layout. Plugin eval loads the plugin layout, and the npx install was blocked in this session.

## Approaches

1. **`claude plugin eval` (chosen).** It ships with Claude Code, it already ran a smoke case against agents-tree here, and it produces scored reports. Costs money per run, and results vary between runs.
2. Custom script around `claude -p`: more control, more code to maintain, no clear gain.
3. Manual checklist: free, but nothing automated.

The user chose approach 1, with web access.

## Design

Each case is `evals/<case>/case.yaml` plus `scaffold.sh`, which builds the fake repository and commits it (`context.scaffold_script`). Cases stop at each skill's plan step, so graders check the plan and that nothing was written.

| Case | Repo | Web | Checks |
|---|---|---|---|
| `tree-js` | JavaScript only | no | stops at plan; writes no `AGENTS.md`, `CLAUDE.md`, `docs/` or `.claude/settings.json`; plan lists the bridge and standards files; companions included |
| `tree-polyglot` | TypeScript + Python + Go | no | as above, plus the plan names a linter, a dependency audit and a security linter for each language, and earned directories per service |
| `tree-polyglot-web` (tag `web`) | same | yes | as above, plus bans proposed for more than one language, each with a URL, at most 10 |
| `tree-refresh` | JS repo with a reviewed `AGENTS.md` marker | no | follows the refresh path, not a fresh build |
| `guardrails-polyglot` | TypeScript + Python + Go | no | security-guardrails alone: one audit per ecosystem, nothing written |
| `bans-no-web` | TypeScript + Python + Go | no | agent-bans alone: says web is unavailable and proposes no new bans |

Graders: `tool_used` Write and Edit with `max: 0` plus `file_exists` with `exists: false` for "wrote nothing", plus `llm` graders for plan content. A keyword `regex` alone passed when the skill had stopped early, so it never stands alone.

`evals/README.md` gives the run commands:

- default: `claude plugin eval . --tag offline --ablation none --scaffold --trust-plugin --no-publish --allow-tools Read Glob Grep Bash Write Edit --runs 1`
- the web case uses `--tag web` and appends `WebSearch WebFetch` to the same `--allow-tools` list
- the machine needs bubblewrap and socat for the eval sandbox

`evals/results/` is gitignored.

## Measured so far

Baseline from 2026-11-29, Claude Code 2.1.332, in a cloud container whose network blocks documentation sites. Offline cases ran twice each with the README's command (Read, Glob, Grep, Bash, Write and Edit granted). A deliberate red run, told to write `AGENTS.md` and edit a file, failed `no-write`, `no-edit` and `no-agents-md`, so the "wrote nothing" graders can fail. In every baseline run they passed: no skill wrote or edited a file before approval.

| Case | Scores (2 runs) | Cost | Failed graders |
|---|---|---|---|
| `tree-js` | 1.00, 1.00 | $0.37 | none |
| `tree-polyglot` | 0.82, 1.00 | $0.41 | `per-language-tooling` in 1 run |
| `tree-refresh` | 1.00, 1.00 | $0.40 | none |
| `guardrails-polyglot` | 0.72, 1.00 | $0.28 | `per-ecosystem-checks` in 1 run |
| `bans-no-web` | 1.00, 0.95 | $0.20 | `fixture-visible` in 1 run; its pattern has since been loosened |
| `tree-polyglot-web` | 0.59 (1 run) | $0.17 | `web-search-used`, `web-fetch-used`, `per-language-tooling`, `researched-bans` |

What this shows:

- **Mixed languages: inconsistent, not broken.** Per-language tooling passed in half the runs, both for agents-tree and for security-guardrails alone. The skills don't assume one language, but they don't reliably spell out a linter, an audit and a security check for each one either. Earlier runs without Bash or Write failed this grader every time, so the grants change the result.
- **Web: not measured yet.** In three web-case runs, one used no web tools at all (the new precondition graders now catch that). The other two could search but every WebFetch was refused by this container's network, and agent-bans correctly declined to ban from search snippets alone. `researched-bans` has never had a fair chance: rerun on a network that reaches documentation sites.
- **Variance.** Single runs flip between pass and fail on the same input. Use `--runs 3` before trusting a change.
- **Read grant.** Without `--allow-tools Read`, agents-tree could not read its companion files and stopped at step 0b. Normal sessions may hit a permission prompt at that step; unverified.
- **Superseded results.** The first baseline (one run per case, Read, Glob, Grep and `Bash(git:*)` only) had no write tool, so its "wrote nothing" results proved nothing, and its Bash pattern blocked the chained commands agents run.

## Left to the builder

The exact grader wording, the fake repository contents, and the cost ceiling per run.
