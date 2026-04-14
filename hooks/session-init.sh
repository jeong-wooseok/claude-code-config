#!/bin/bash
# SessionStart hook: 프로젝트 감지 + 건강 검증 + 세션 연속성 지원
dir="${CLAUDE_PROJECT_DIR:-.}"
info=""
warnings=""

# 1. 프로젝트 타입 감지
[[ -f "$dir/docker-compose.yml" ]] && info="Docker "
[[ -f "$dir/package.json" ]] && info="${info}Node.js "
[[ -f "$dir/pyproject.toml" || -f "$dir/setup.py" ]] && info="${info}Python "

# 2. Git 상태 확인
if command -v git &>/dev/null && git -C "$dir" rev-parse --git-dir &>/dev/null 2>&1; then
  branch=$(git -C "$dir" branch --show-current 2>/dev/null)
  dirty=$(git -C "$dir" status --porcelain 2>/dev/null | head -1)
  recent=$(git -C "$dir" log --oneline -3 2>/dev/null)
  info="${info}| Branch: ${branch:-detached}"
  [[ -n "$dirty" ]] && warnings="${warnings}\\n⚠️ 미커밋 변경사항 존재. git status 확인 권장."
  [[ -n "$recent" ]] && info="${info}\\nRecent commits:\\n${recent}"
fi

# 3. 진행 추적 파일 확인
if [[ -f "$dir/claude-progress.txt" ]]; then
  info="${info}\\n📋 claude-progress.txt 발견 — /progress로 이전 세션 상태를 확인하세요."
fi

# 4. 빌드 건강 체크 (빠른 검증만)
if [[ -f "$dir/tsconfig.json" ]]; then
  tsc_result=$(cd "$dir" && npx tsc --noEmit 2>&1 | grep -c "error TS" 2>/dev/null)
  if [[ "$tsc_result" -gt 0 ]]; then
    warnings="${warnings}\\n⚠️ TypeScript 컴파일 에러 ${tsc_result}건 — 새 작업 전 해결 권장."
  fi
fi

# 출력 조합
msg=""
[[ -n "$info" ]] && msg="Project: ${info}"
[[ -n "$warnings" ]] && msg="${msg}${warnings}"
[[ -n "$msg" ]] && echo "{\"systemMessage\": \"${msg}\"}"
exit 0
