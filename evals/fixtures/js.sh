#!/bin/sh
# Builds a small JavaScript repository in the current directory and commits it.
set -e
git init -q -b main .
git config user.email eval@example.com
git config user.name eval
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
