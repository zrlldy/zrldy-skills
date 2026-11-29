#!/bin/sh
# Builds a small JavaScript repository in the current directory and commits it.
set -e
# Hermetic git: ignore the user's config, fix identity and dates so hashes repeat.
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME=eval GIT_AUTHOR_EMAIL=eval@example.com GIT_COMMITTER_NAME=eval GIT_COMMITTER_EMAIL=eval@example.com
export GIT_AUTHOR_DATE=2026-01-01T00:00:00Z GIT_COMMITTER_DATE=2026-01-01T00:00:00Z
git init -q -b main .
cat > package.json <<'JSON'
{
  "name": "demo-js",
  "version": "1.0.0",
  "type": "module",
  "scripts": { "test": "node --test", "lint": "eslint ." },
  "devDependencies": { "eslint": "9.17.0" }
}
JSON
mkdir -p src test
cat > src/index.js <<'JS'
export function add(a, b) {
  return a + b;
}
JS
cat > test/index.test.js <<'JS'
import { test } from "node:test";
import assert from "node:assert/strict";
import { add } from "../src/index.js";

test("add", () => assert.equal(add(1, 2), 3));
JS
cat > eslint.config.js <<'JS'
export default [{ files: ["**/*.js"], rules: { "no-unused-vars": "error" } }];
JS
git add -A
git commit -qm "Initial commit"
