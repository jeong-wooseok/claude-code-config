#!/bin/bash
# PreToolUse hook: .env, credentials, lock 파일, .git/ 내부 편집 차단
file_path=$(node ~/.claude/hooks/parse-json.js tool_input.file_path)
[[ -z "$file_path" ]] && exit 0

case "$file_path" in
  *.env|*.env.*|*credentials.json|*credentials.yml|*credentials.yaml|*secrets.json|*secrets.yml|*secrets.yaml|*.key|*.pem|*.p12)
    echo "BLOCKED: 민감 파일 직접 편집 차단 ($file_path)" >&2; exit 2 ;;
  *package-lock.json|*yarn.lock|*pnpm-lock.yaml)
    echo "BLOCKED: lock 파일은 패키지 매니저로 관리 ($file_path)" >&2; exit 2 ;;
  *.git/*)
    echo "BLOCKED: .git 내부 파일 ($file_path)" >&2; exit 2 ;;
  *) exit 0 ;;
esac
