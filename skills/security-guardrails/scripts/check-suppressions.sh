#!/bin/sh
# Usage: check-suppressions.sh <base>. Fails when a line added since <base> suppresses a scanner
# without "suppression-reason: <why>" on the line above.
markers='gitleaks:allow|nosem(grep)?([^[:alpha:]]|$)|IgnoredVulns'
diff=$(git diff --no-color --no-ext-diff -U1 "${1:?base commit required}...HEAD" -- . \
  ':(exclude,glob)**/check-suppressions.sh' ':(exclude,glob)**/ask-on-suppression.sh' \
  ':(exclude)docs/security-guardrails.md') || exit 2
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
