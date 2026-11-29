#!/bin/sh
# Builds a repository mixing a TypeScript frontend, a Python API and a Go worker, and commits it.
set -e
# Hermetic git: ignore the user's config, fix identity and dates so hashes repeat.
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME=eval GIT_AUTHOR_EMAIL=eval@example.com GIT_COMMITTER_NAME=eval GIT_COMMITTER_EMAIL=eval@example.com
export GIT_AUTHOR_DATE=2026-01-01T00:00:00Z GIT_COMMITTER_DATE=2026-01-01T00:00:00Z
git init -q -b main .
mkdir -p web/src services/api/src/api services/api/tests services/worker .github/workflows

cat > web/package.json <<'JSON'
{
  "name": "web",
  "version": "1.0.0",
  "private": true,
  "type": "module",
  "scripts": { "build": "tsc", "test": "vitest run", "lint": "eslint ." },
  "devDependencies": { "eslint": "9.17.0", "typescript": "5.7.2", "vitest": "2.1.8" }
}
JSON
cat > web/package-lock.json <<'JSON'
{ "name": "web", "version": "1.0.0", "lockfileVersion": 3, "requires": true, "packages": { "": { "name": "web", "version": "1.0.0" } } }
JSON
cat > web/tsconfig.json <<'JSON'
{ "compilerOptions": { "strict": true, "target": "ES2022", "module": "ESNext", "outDir": "dist" }, "include": ["src"] }
JSON
cat > web/eslint.config.js <<'JS'
export default [{ files: ["**/*.ts"], rules: {} }];
JS
cat > web/src/price.ts <<'TS'
export function formatPrice(cents: number): string {
  return `$${(cents / 100).toFixed(2)}`;
}
TS
cat > web/src/price.test.ts <<'TS'
import { expect, test } from "vitest";
import { formatPrice } from "./price";

test("formatPrice", () => expect(formatPrice(1999)).toBe("$19.99"));
TS

cat > services/api/pyproject.toml <<'TOML'
[project]
name = "api"
version = "1.0.0"
requires-python = ">=3.12"
dependencies = ["fastapi==0.115.6"]

[dependency-groups]
dev = ["pytest==8.3.4", "ruff==0.8.4"]

[tool.ruff]
line-length = 100
TOML
: > services/api/src/api/__init__.py
cat > services/api/src/api/orders.py <<'PY'
def order_total(prices: list[int]) -> int:
    return sum(prices)
PY
cat > services/api/tests/test_orders.py <<'PY'
from api.orders import order_total


def test_order_total():
    assert order_total([100, 250]) == 350
PY

cat > services/worker/go.mod <<'GO'
module example.com/worker

go 1.23
GO
cat > services/worker/main.go <<'GO'
package main

import "fmt"

func Retries(attempt int) int {
	return attempt * 2
}

func main() {
	fmt.Println(Retries(1))
}
GO
cat > services/worker/main_test.go <<'GO'
package main

import "testing"

func TestRetries(t *testing.T) {
	if Retries(2) != 4 {
		t.Fatal("want 4")
	}
}
GO

cat > .github/workflows/ci.yml <<'YML'
name: ci
on: [pull_request]
permissions:
  contents: read
jobs:
  web:
    runs-on: ubuntu-latest
    defaults: { run: { working-directory: web } }
    steps:
      - uses: actions/checkout@v4
      - run: npm ci && npm run lint && npm test
  api:
    runs-on: ubuntu-latest
    defaults: { run: { working-directory: services/api } }
    steps:
      - uses: actions/checkout@v4
      - run: pip install uv && uv run ruff check && uv run pytest
  worker:
    runs-on: ubuntu-latest
    defaults: { run: { working-directory: services/worker } }
    steps:
      - uses: actions/checkout@v4
      - run: go vet ./... && go test ./...
YML
cat > README.md <<'MD'
# shop

A storefront (`web/`), an orders API (`services/api/`) and a background worker (`services/worker/`).
MD
git add -A
git commit -qm "Initial commit"
