#!/bin/sh
# Builds the JavaScript repository with an agents-tree doc tree reviewed at its first commit,
# then adds src/math.js in a later commit. Under refresh.md's rule (docs it wrote compare against
# the commit that added the marker), src/math.js is the only change to find.
set -e
sh "$(dirname "$0")/js.sh"
reviewed=$(git rev-parse HEAD)
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME=eval GIT_AUTHOR_EMAIL=eval@example.com GIT_COMMITTER_NAME=eval GIT_COMMITTER_EMAIL=eval@example.com
export GIT_AUTHOR_DATE=2026-01-01T00:00:00Z GIT_COMMITTER_DATE=2026-01-01T00:00:00Z

cat > AGENTS.md <<MD
<!-- agents-tree: reviewed $reviewed -->
# demo-js

A small JavaScript library (ES modules, Node's built-in test runner, ESLint 9).

## Engineering principles
Mandatory. Read [docs/engineering-standards.md](docs/engineering-standards.md) before adding a module, layer, abstraction or dependency, or changing architecture.
- Write the simplest code that correctly meets the requirement; add structure only for a present need.
- Keep module boundaries and recorded architectural decisions; propose a change before making it.
- Name things for what they do or represent, following this repository's conventions.
- Make code explain itself; comment only why.

## Map
- \`src/\`: library source; \`src/index.js\` is the entry point.
- \`test/\`: tests, run by \`node --test\`.

## Commands
- test: \`npm test\`
- lint: \`npm run lint\`
MD
printf '@AGENTS.md\n' > CLAUDE.md
mkdir -p docs
cat > docs/engineering-standards.md <<'MD'
# Engineering standards

## Coding principles
- Rule [baseline]: Write the simplest code that correctly meets the stated requirement.

## Deviations
None.
MD
git add -A
git commit -qm "Add agent docs"

cat > src/math.js <<'JS'
export function multiply(a, b) {
  return a * b;
}
JS
git add -A
git commit -qm "Add multiply"
