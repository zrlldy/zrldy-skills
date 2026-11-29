#!/bin/sh
# Builds the JavaScript repository with an agents-tree doc tree reviewed at its first commit,
# then adds one source file in a later commit, so a refresh has exactly one change to find.
set -e
sh "$(dirname "$0")/js.sh"
reviewed=$(git rev-parse HEAD)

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
