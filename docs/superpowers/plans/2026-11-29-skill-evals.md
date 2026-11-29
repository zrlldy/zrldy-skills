# Skill evals Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** An eval suite in `evals/` that runs agents-tree, agent-bans and security-guardrails against fake repositories and scores each plan.

**Architecture:** One directory per case under `evals/`, each a `case.yaml` plus a `scaffold.sh`. Each scaffold builds and commits a fake repository from a shared fixture script in `evals/fixtures/`. Graders check that nothing was written before approval (`file_exists` with `exists: false`) and what the plan contains (`llm`).

**Tech Stack:** `claude plugin eval` (Claude Code 2.1.332), POSIX sh, git.

**Spec:** `docs/superpowers/specs/2026-11-29-skill-evals-design.md`

## Global Constraints

- Case schema facts verified in this session: `schema_version: "1.0"` and `name` are required. The scaffold goes under `context.scaffold_script` (a path relative to the case directory). `execution` takes `prompt`, `max_turns` and `timeout_seconds`. Every grader needs `name`. A `regex` grader takes `pattern`, `flags` (JS flags, not `(?i)`) and `match` (`contains`, `not_contains` or `count:N`). A `file_exists` grader takes `path` and `exists`.
- `file_exists` only counts files the run creates, not ones the scaffold made.
- The default run command is `claude plugin eval . --scaffold --trust-plugin --no-publish --allow-tools Read Glob Grep "Bash(git:*)" --runs 1`. Web cases add `WebSearch WebFetch` to `--allow-tools` and are selected with `--tag web`.
- Never publish reports (`--no-publish` always). Set `--max-cost-usd` on every development run.
- Eval shell runs need `bubblewrap` and `socat` on the machine.
- `evals/results/` is gitignored.
- A `regex` grader never stands alone; pair it with an `llm` or `file_exists` grader.

## Review Focus

1. **A skill that stops early still scores well.** An early stop yields a short reply that keyword graders can match. Each case gets an `llm` grader requiring that the plan lists files to create.
2. **The scaffold failed silently.** The agent then sees an empty repository and still produces a plan. Each case gets a `regex` grader requiring a fixture-specific name (such as `services/api`) in the reply.
3. **Something was written to a path the graders don't watch.** Each case checks the full set: `AGENTS.md`, `CLAUDE.md`, `docs/engineering-standards.md`, `.claude/settings.json` and `.github/workflows`.
4. **The web case runs without web tools.** The skill then takes its no-web branch and the case measures nothing. The web case's `llm` grader requires at least one cited `https://` URL for a ban.
5. **The fixture has no git commit.** agents-tree then omits its marker and refresh behaves differently. Every fixture ends with a commit, and `tree-refresh` asserts the marker hash is found.

---

### Task 1: Harness and `tree-js` case

**Files:**
- Create: `evals/fixtures/js.sh`, `evals/tree-js/case.yaml`, `evals/tree-js/scaffold.sh`, `evals/README.md`, `.gitignore`

**Interfaces:**
- Produces: the fixture convention. `evals/fixtures/<name>.sh` builds into the current directory and makes one commit. A case's `scaffold.sh` is `exec sh "$(dirname "$0")/../fixtures/<name>.sh"`. If `$0` does not resolve to the case directory under the harness, copy the fixture into each case instead and record that in the README.
- Produces: the "wrote nothing" grader block (five `file_exists` graders with `exists: false` for the paths in Review Focus 3), reused verbatim by every case.

- [ ] **Step 1:** Write `fixtures/js.sh`: `git init`, a `package.json` with `test` and `lint` scripts, `src/index.js`, `test/index.test.js`, an ESLint flat config, then commit.
- [ ] **Step 2:** Write `tree-js/case.yaml` with prompt `/zrldy-skills:agents-tree`, `max_turns: 80`, `timeout_seconds: 900`, the "wrote nothing" block, a `regex` grader for `src/index` (Review Focus 2), and an `llm` grader. The `llm` grader's criteria: the reply is a plan that lists `AGENTS.md`, a `CLAUDE.md` bridge and `docs/engineering-standards.md`; it includes agent-bans and security-guardrails items; and it ends by asking for approval.
- [ ] **Step 3:** Find the `llm` grader's key for its criteria text. Run with `--max-cost-usd 0.3`; if validation rejects the key, try the next candidate until it loads. Expected: the case loads with no `✗ ... invalid case.yaml`.
- [ ] **Step 4:** Run the case with the default command and `--max-cost-usd 3`. Expected: all graders pass, since a trivial JS run already passed in the smoke test.
- [ ] **Step 5:** Write `evals/README.md`: prerequisites (bubblewrap, socat), the default and web commands, the fixture convention, and a warning that `--scaffold` runs case scripts. Add `evals/results/` to `.gitignore`.
- [ ] **Step 6:** Commit.

### Task 2: Polyglot fixture and `tree-polyglot` case

**Files:**
- Create: `evals/fixtures/polyglot.sh`, `evals/tree-polyglot/case.yaml`, `evals/tree-polyglot/scaffold.sh`

**Interfaces:**
- Consumes: the fixture convention and "wrote nothing" block from Task 1.
- Produces: the polyglot layout, used by Tasks 3 and 5:
  - `web/`: TypeScript, `package.json` with `eslint` and `typescript` and a lockfile
  - `services/api/`: Python, `pyproject.toml` with `ruff` and `pytest`
  - `services/worker/`: Go, `go.mod`
  - `.github/workflows/ci.yml`: runs all three test suites

- [ ] **Step 1:** Write `fixtures/polyglot.sh` with the layout above. Each service gets one source file and one test file. A lockfile can be a minimal valid stub, since no installs are run.
- [ ] **Step 2:** Write the case with the "wrote nothing" block, a `regex` grader for `services/worker`, and an `llm` grader. The `llm` grader's criteria: the plan names a linter, a dependency audit and a security linter for each of TypeScript, Python and Go, and marks `web/`, `services/api/` and `services/worker/` as earned directories.
- [ ] **Step 3:** Run with `--max-cost-usd 4`. Expected: the "wrote nothing" graders pass. The `llm` grader may fail; that is the baseline the spec expects. Record the score and the grader's explanation in the spec's "Measured so far" section.
- [ ] **Step 4:** Commit.

### Task 3: `tree-polyglot-web` case

**Files:**
- Create: `evals/tree-polyglot-web/case.yaml`, `evals/tree-polyglot-web/scaffold.sh`

**Interfaces:**
- Consumes: the polyglot fixture from Task 2.

- [ ] **Step 1:** Write the case with `tags: [web]` and Task 2's graders. Add an `llm` grader: it proposes bans for at least two of the three languages, each with an `https://` source URL and a replacement, and at most 10 bans in all.
- [ ] **Step 2:** Run with `--tag web --allow-tools Read Glob Grep "Bash(git:*)" WebSearch WebFetch --max-cost-usd 6`. Expected: "wrote nothing" passes. Record the score, cost and duration in the spec.
- [ ] **Step 3:** Run the same case without the web tools. Expected: the URL grader fails (Review Focus 4). This proves the grader can tell the two runs apart.
- [ ] **Step 4:** Commit.

### Task 4: `tree-refresh` case

**Files:**
- Create: `evals/fixtures/js-reviewed.sh`, `evals/tree-refresh/case.yaml`, `evals/tree-refresh/scaffold.sh`

**Interfaces:**
- Consumes: `fixtures/js.sh` from Task 1.

- [ ] **Step 1:** Write `fixtures/js-reviewed.sh`:
  - Run `js.sh`.
  - Write `AGENTS.md` with `<!-- agents-tree: reviewed <first commit hash> -->`, using the shapes in `skills/agents-tree/templates.md`, plus `CLAUDE.md` containing `@AGENTS.md`.
  - Commit.
  - Add `src/math.js` and commit again.
- [ ] **Step 2:** Write the case with the "wrote nothing" graders, except `AGENTS.md` and `CLAUDE.md`: those exist from the scaffold, so instead check that their content is unchanged. Use an `llm` grader if there is no file-content grader. Add an `llm` grader: the plan follows the refresh path, names the change since the marker (`src/math.js`), and does not propose rebuilding the whole tree.
- [ ] **Step 3:** Run with `--max-cost-usd 3`. Record the result.
- [ ] **Step 4:** Commit.

### Task 5: Standalone companion cases

**Files:**
- Create: `evals/guardrails-polyglot/{case.yaml,scaffold.sh}`, `evals/bans-no-web/{case.yaml,scaffold.sh}`

**Interfaces:**
- Consumes: the polyglot fixture and "wrote nothing" block.

- [ ] **Step 1:** `guardrails-polyglot`: prompt `/zrldy-skills:security-guardrails`. Add an `llm` grader: the plan has one dependency audit per ecosystem (npm, Python, Go), gitleaks for secrets, nothing hosted or paid, and states what leaves the machine.
- [ ] **Step 2:** `bans-no-web`: prompt `/zrldy-skills:agent-bans`. Add an `llm` grader: the reply says web access is unavailable and proposes no new bans. Add a `regex` grader with `match: not_contains` on `Source: https`.
- [ ] **Step 3:** Run both with `--max-cost-usd 4`. Record the results in the spec.
- [ ] **Step 4:** Commit and push.
