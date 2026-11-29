#!/bin/sh
# Claude Code PostToolUse hook: sh lint-on-edit.sh <ban check>. Runs the check on the edited file
# and hands a failure to the agent (exit 2).
check=${1:?ban check path required}
# shortcut: \uXXXX escapes in the path stay encoded; parse with the stack's JSON tool if such paths occur.
file=$(grep -oE '"(file_path|notebook_path)"[[:space:]]*:[[:space:]]*"([^"\\]|\\.)*"' |
  head -n 1 | sed 's/^[^:]*:[[:space:]]*"//; s/"$//; s/\\\(.\)/\1/g')
[ -n "$file" ] || { echo "lint-on-edit: no file path in hook input" >&2; exit 2; }
case $file in
  "${CLAUDE_PROJECT_DIR:?}"/*) ;;
  *) exit 0 ;;
esac
out=$(sh "$check" "$file" 2>&1) && exit 0
printf '%s\n' "$out" >&2
exit 2
