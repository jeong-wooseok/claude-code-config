#!/bin/bash
# Stop hook: DoD 자동 검증 — 실패 시 exit 2로 에이전트 재개
# 성공 시 침묵 (컨텍스트 절약), 실패 시 에러 + 수정 지침 출력
dir="${CLAUDE_PROJECT_DIR:-.}"
errors=""

# 1. TypeScript 빌드 검증
if [[ -f "$dir/tsconfig.json" ]]; then
  tsc_out=$(cd "$dir" && npx tsc --noEmit 2>&1)
  if [[ $? -ne 0 ]]; then
    err_count=$(echo "$tsc_out" | grep -c "error TS")
    errors="${errors}[DoD] TypeScript 컴파일 에러 ${err_count}건 발견.\n"
    errors="${errors}$(echo "$tsc_out" | grep "error TS" | head -5)\n"
    errors="${errors}→ 각 에러를 수정한 후 다시 시도하세요.\n\n"
  fi
fi

# 2. ESLint 검증
if [[ -f "$dir/package.json" ]] && grep -q '"lint"' "$dir/package.json" 2>/dev/null; then
  lint_out=$(cd "$dir" && npm run lint 2>&1)
  if [[ $? -ne 0 ]]; then
    err_lines=$(echo "$lint_out" | grep -E "error|warning" | head -5)
    errors="${errors}[DoD] Lint 에러 발견.\n${err_lines}\n"
    errors="${errors}→ npm run lint -- --fix 실행 후 남은 에러를 수동 수정하세요.\n\n"
  fi
fi

# 3. 수정 파일에 TODO/FIXME 잔존 체크
if command -v git &>/dev/null && git -C "$dir" rev-parse --git-dir &>/dev/null; then
  todo_files=$(cd "$dir" && git diff --cached --name-only --diff-filter=ACM 2>/dev/null | head -20)
  [[ -z "$todo_files" ]] && todo_files=$(cd "$dir" && git diff --name-only 2>/dev/null | head -20)
  if [[ -n "$todo_files" ]]; then
    todo_hits=$(echo "$todo_files" | xargs grep -n "TODO\|FIXME" 2>/dev/null | head -5)
    if [[ -n "$todo_hits" ]]; then
      errors="${errors}[DoD] 수정 파일에 TODO/FIXME 잔존:\n${todo_hits}\n"
      errors="${errors}→ 해당 TODO/FIXME를 해결하거나 제거하세요.\n\n"
    fi
  fi
fi

# 4. Entity 변경 시 프론트 타입 동기화 여부 체크
if command -v git &>/dev/null && git -C "$dir" rev-parse --git-dir &>/dev/null; then
  changed_entities=$(cd "$dir" && git diff --name-only 2>/dev/null | grep '\.entity\.ts$' | head -5)
  if [[ -n "$changed_entities" ]]; then
    types_changed=$(cd "$dir" && git diff --name-only 2>/dev/null | grep 'types/index.ts' | head -1)
    if [[ -z "$types_changed" ]]; then
      errors="${errors}[DoD] Entity 파일이 변경되었으나 types/index.ts가 업데이트되지 않았습니다.\n"
      errors="${errors}→ 프론트엔드 types/index.ts에 Entity 변경사항을 반영하세요.\n\n"
    fi
  fi
fi

# 결과 출력
if [[ -n "$errors" ]]; then
  echo -e "BLOCKED: DoD 미충족. 아래 문제를 해결한 후 다시 완료하세요.\n\n${errors}" >&2
  exit 2
fi
exit 0
