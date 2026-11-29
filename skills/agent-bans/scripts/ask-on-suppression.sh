#!/bin/sh
# Claude Code PreToolUse hook: ask before an edit that touches a lint suppression.
markers='eslint-disable|oxlint-disable|/\*[[:space:]]*eslint[[:space:]]|biome-ignore|#.*noqa|//[[:space:]]*nolint|(allow|expect)\(clippy::|rubocop:disable'
grep -qE "$markers"
case $? in
  0) printf '%s' '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"ask","permissionDecisionReason":"This edit touches a lint suppression."}}' ;;
  1) ;;
  *) exit 2 ;;
esac
