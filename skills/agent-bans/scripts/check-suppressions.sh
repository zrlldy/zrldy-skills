#!/bin/sh
# Usage: check-suppressions.sh <base>. Fails when a line added since <base> suppresses a linter
# without "suppression-reason: <why>" on the line above.
markers='eslint-disable|oxlint-disable|/\*[[:space:]]*eslint[[:space:]]|biome-ignore|#.*noqa|//[[:space:]]*nolint|(allow|expect)\(clippy::|rubocop:disable'
diff=$(git diff --no-color --no-ext-diff -U1 "${1:?base commit required}...HEAD" -- . \
  ':(exclude,glob)**/check-suppressions.sh' ':(exclude,glob)**/ask-on-suppression.sh' \
  ':(exclude,glob)**/*.md') || exit 2
printf '%s\n' "$diff" | MARKERS="$markers" awk '
  /^diff --git/ || /^@@/ { prev = ""; next }
  /^\+\+\+ / { file = substr($0, 7); next }
  /^[+ ]/ {
    if (/^\+/ && $0 ~ ENVIRON["MARKERS"] && prev !~ /suppression-reason:[[:space:]]*[^[:space:]]/) {
      print file ": suppression without a reason: " substr($0, 2); bad = 1
    }
    prev = $0
  }
  END { exit bad }
'
