#!/bin/sh
# Claude Code PreToolUse hook: ask before an edit that touches a scanner suppression.
markers='gitleaks:allow|nosem(grep)?([^[:alpha:]]|$)|IgnoredVulns'
grep -qE "$markers"
case $? in
  0) printf '%s' '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"ask","permissionDecisionReason":"This edit touches a scanner suppression."}}' ;;
  1) ;;
  *) exit 2 ;;
esac
