# Evals

Eval cases for the skills in this plugin, run with `claude plugin eval`. Each case builds a small fake repository, runs one skill up to its plan step, and scores the reply.

## Prerequisites

- Claude Code 2.1.332 or later, signed in. Every run is billed to your account.
- `bubblewrap` and `socat`. The eval sandbox needs them before it will grant Bash (`apt install bubblewrap socat`).

## Run

From the repository root:

```sh
claude plugin eval . --scaffold --trust-plugin --no-publish \
  --allow-tools Read Glob Grep "Bash(git:*)" --runs 1 --max-cost-usd 15
```

Cases tagged `web` let the skills search, which is the only way agent-bans proposes bans. They cost more and their results vary more:

```sh
claude plugin eval . --tag web --scaffold --trust-plugin --no-publish \
  --allow-tools Read Glob Grep "Bash(git:*)" WebSearch WebFetch --runs 1 --max-cost-usd 10
```

- `--scaffold` runs each case's `scaffold.sh` as you. Pass it only for cases you have read.
- `--no-publish` keeps the report local. Without it the report, transcripts included, is published to claude.ai.
- `--allow-tools Read` is required: without it the skills cannot read their own reference files and stop at the first step.
- Use `--case <name>` to run one case. It takes one glob; a second `--case` replaces the first. The default of 3 runs per case triples the cost; `--runs 1` is enough while developing.

Results go to `evals/results/`, which is not committed.

## Writing a case

- `evals/<case>/case.yaml` sets the prompt (the skill's slash command) and graders. `evals/<case>/scaffold.sh` is `exec sh "$(dirname "$0")/../fixtures/<name>.sh"`.
- `evals/fixtures/<name>.sh` builds a repository in the current directory and ends with a commit.
- Every case starts its graders with the "wrote nothing" block: `file_exists` with `exists: false` for each path the skills write before approval. `file_exists` counts only files the run creates, and it cannot see `.claude/`, so that directory goes unchecked.
- A `regex` grader alone can pass on a reply that stopped early. Pair it with an `llm` grader that checks the plan's content.
- Check that a new grader can fail before trusting it passes.
