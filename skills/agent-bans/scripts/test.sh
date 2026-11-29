#!/bin/sh
# Self-check for the three hook and CI scripts: sh scripts/test.sh
here=$(cd "$(dirname "$0")" && pwd)
tmp=$(mktemp -d) && trap 'rm -rf "$tmp"' EXIT && cd "$tmp" || exit 1
fail() { echo "FAIL: $1"; exit 1; }

ask() { printf '%s' "$1" | sh "$here/ask-on-suppression.sh"; }
for marker in '// eslint-disable-next-line x' '/* eslint no-restricted-syntax: off */' \
  '# noqa: TID251' '# ruff: noqa' '//nolint' '#[allow(clippy::disallowed_methods)]'; do
  ask "{\"new_string\":\"$marker\"}" | grep -q '"ask"' || fail "hook missed $marker"
done
[ -z "$(ask '{"new_string":"import eslint from \"eslint\""}')" ] || fail "hook flagged clean input"

printf 'case $1 in *bad*) echo "banned: use y"; exit 1;; esac\n' > check.sh
edit() { printf '%s' "$1" | CLAUDE_PROJECT_DIR="$tmp" sh "$here/lint-on-edit.sh" check.sh 2>err; }
edit "{\"tool_input\":{\"file_path\":\"$tmp/ok.ts\"}}" || fail "clean file blocked"
edit "{\"tool_input\":{\"file_path\":\"$tmp/a bad.ts\",\"content\":\"x\"}}"
[ $? -eq 2 ] && grep -q 'use y' err || fail "banned file passed or message lost"
edit "{\"tool_input\": {\"notebook_path\": \"$tmp/bad.ipynb\"}}"
[ $? -eq 2 ] || fail "notebook skipped"
edit '{"tool_input":{"file_path":"/elsewhere/bad.ts"}}' || fail "outside file checked"
edit '{"tool_input":{}}'
[ $? -eq 2 ] || fail "missing path passed"

git init -q . && git config user.email t@example.invalid && git config user.name t || fail "git setup"
commit() { git add -A && git commit -qm "$1" --no-verify --no-gpg-sign; }
check() { sh "$here/check-suppressions.sh" "$1" >/dev/null 2>&1; }
echo 'old = 1  # noqa' > a.py && commit base
base=$(git rev-parse HEAD)

echo 'new = 2' >> a.py && echo 'Never write # noqa' > doc.md && commit clean
check "$base" || fail "existing suppression, doc or clean line blocked"
printf '# suppression-reason: test fixture\nx = 3  # noqa\n' >> a.py && commit reasoned
check "$base" || fail "reasoned suppression blocked"
printf '# suppression-reason:\ny = 4  # noqa\n' >> a.py && commit empty
check "$base"; [ $? -eq 1 ] || fail "empty reason passed"
check no-such-ref; [ $? -eq 2 ] || fail "bad base did not error"
echo ok
