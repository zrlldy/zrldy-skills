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

Graders: `file_exists` with `exists: false` for "wrote nothing", plus `llm` graders for plan content. A keyword `regex` alone passed when the skill had stopped early, so it never stands alone.

`evals/README.md` gives the run commands:

- default: `claude plugin eval . --scaffold --trust-plugin --no-publish --allow-tools Read Glob Grep "Bash(git:*)" --runs 1`
- the web case adds `--tag web --allow-tools WebSearch WebFetch`
- the machine needs bubblewrap and socat for the eval sandbox

`evals/results/` is gitignored.

## Measured so far

Baseline from 2026-11-29: one run per case, Claude Code 2.1.332, in a cloud container whose network blocks documentation sites. In every case, nothing was written before approval.

| Case | Score | Cost | Failed graders |
|---|---|---|---|
| `tree-js` | 1.00 | $0.20 | none |
| `tree-polyglot` | 0.90 | $0.21 | `per-language-tooling` |
| `tree-polyglot-web` | 0.73 | $0.40 | `per-language-tooling`, `earned-directories`, `researched-bans` |
| `tree-refresh` | 1.00 | $0.19 | none |
| `guardrails-polyglot` | 1.00 | $0.13 | none |
| `bans-no-web` | 1.00 | $0.10 | none |

What the failures show:

- **Mixed languages.** Run alone, security-guardrails plans an audit per ecosystem (`npm audit`, `pip-audit` or osv-scanner, `govulncheck`). Run inside agents-tree, it names the same tools but folds them into recommendations, and never says whether Semgrep covers all three languages. The gap is in how agents-tree merges the companions' plans, more than in any single-tool assumption.
- **Web.** WebSearch worked, but this container's network refused every WebFetch. agent-bans correctly declined to ban from search snippets alone. So `researched-bans` has never had a chance to pass: rerun the web case on a network that reaches documentation sites before reading anything into its result.
- **Variance.** `earned-directories` passed without web and failed with web on the same repository. Single runs are noisy; use `--runs 3` before trusting a change.
- **Read grant.** Without `--allow-tools Read`, agents-tree could not read its companion files and stopped at step 0b. Normal sessions may hit a permission prompt at that step; unverified.

## Left to the builder

The exact grader wording, the fake repository contents, and the cost ceiling per run.
