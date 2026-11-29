#!/bin/sh
# Self-check for the two suppression scripts: sh scripts/test.sh
here=$(cd "$(dirname "$0")" && pwd)
tmp=$(mktemp -d) && trap 'rm -rf "$tmp"' EXIT && cd "$tmp" || exit 1
fail() { echo "FAIL: $1"; exit 1; }
hook() { printf '%s' "$1" | sh "$here/ask-on-suppression.sh"; }

for marker in 'gitleaks:allow' 'nosemgrep: x' 'nosem' '[[IgnoredVulns]]'; do
  hook "{\"new_string\":\"# $marker\"}" | grep -q '"ask"' || fail "hook missed $marker"
done
[ -z "$(hook '{"new_string":"nosemantic change"}')" ] || fail "hook flagged clean input"

git init -q . && git config user.email t@example.invalid && git config user.name t || fail "git setup"
commit() { git add -A && git commit -qm "$1" --no-verify --no-gpg-sign; }
check() { sh "$here/check-suppressions.sh" "$1" >/dev/null 2>&1; }
echo 'old = 1  # nosemgrep' > a.py && commit base
base=$(git rev-parse HEAD)

echo 'new = 2' >> a.py && commit clean
check "$base" || fail "existing suppression or clean line blocked"
printf '# suppression-reason: test fixture\nx = 3  # nosemgrep\n' >> a.py && commit reasoned
check "$base" || fail "reasoned suppression blocked"
printf '# suppression-reason:\ny = 4  # gitleaks:allow\n' >> a.py && commit empty
check "$base"; [ $? -eq 1 ] || fail "empty reason passed"
check no-such-ref; [ $? -eq 2 ] || fail "bad base did not error"
echo ok
