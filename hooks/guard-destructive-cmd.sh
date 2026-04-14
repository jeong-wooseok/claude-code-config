#!/bin/bash
# PreToolUse hook: 파괴적 명령 패턴 감지 → 차단
cmd=$(node ~/.claude/hooks/parse-json.js tool_input.command)
[[ -z "$cmd" ]] && exit 0

if echo "$cmd" | grep -qiE '(rm\s+-rf\s+/|DROP\s+(DATABASE|TABLE)|format\s+[cCdD]:|del\s+/[sS])'; then
  echo "BLOCKED: 파괴적 명령 감지. 수동 실행 필요." >&2; exit 2
fi

if echo "$cmd" | grep -qiE '(git\s+push\s+--force|git\s+reset\s+--hard)'; then
  echo "BLOCKED: force push / hard reset 차단. 필요시 수동 실행." >&2; exit 2
fi

exit 0
