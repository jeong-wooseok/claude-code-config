#!/bin/bash
# PostToolUse hook: TS/JS 파일 편집 후 가장 가까운 eslint 실행
file_path=$(node ~/.claude/hooks/parse-json.js tool_input.file_path)
[[ -z "$file_path" ]] && exit 0

case "$file_path" in *.ts|*.tsx|*.js|*.jsx) ;; *) exit 0 ;; esac

dir="$(dirname "$file_path")"
while [[ "$dir" != "/" && "$dir" != "." && ${#dir} -gt 2 ]]; do
  if [[ -f "$dir/node_modules/.bin/eslint" ]]; then
    output=$("$dir/node_modules/.bin/eslint" --fix "$file_path" 2>&1)
    if [[ $? -ne 0 ]]; then
      echo "{\"systemMessage\": \"[LINT] 에러 발견. 수정하세요:\\n$(echo "$output" | grep -E 'error|warning' | head -8)\\n→ eslint --fix로 자동 수정 불가한 항목입니다. 수동으로 해결하세요.\"}"
    fi
    exit 0
  fi
  dir="$(dirname "$dir")"
done
exit 0
