#!/bin/bash
# PostToolUse hook: SDD/TDD 경고 (비차단, systemMessage만 출력)
file_path=$(node ~/.claude/hooks/parse-json.js tool_input.file_path)
[[ -z "$file_path" ]] && exit 0

# SDD: Entity 변경 시 migration/DTO 동기화 알림
case "$file_path" in
  *.entity.ts)
    echo "{\"systemMessage\": \"[SDD] Entity 변경됨. 다음을 수행하세요:\\n1. npm run migration:generate -- -n <MigrationName>\\n2. 대응 DTO 파일 확인 및 동기화\\n3. 프론트 types/index.ts 업데이트\"}"
    exit 0 ;;
  *.dto.ts|*/dto/*.ts)
    echo "{\"systemMessage\": \"[SDD] DTO 변경됨. 다음을 수행하세요:\\n1. 프론트 types/index.ts에 해당 타입 동기화\\n2. class-validator 데코레이터 포함 여부 확인\\n3. Swagger 데코레이터(@ApiProperty) 포함 여부 확인\"}"
    exit 0 ;;
esac

# TDD: service/controller 편집 시 .spec.ts 존재 여부 체크
case "$file_path" in
  *.service.ts|*.controller.ts)
    spec_file="${file_path%.ts}.spec.ts"
    if [[ ! -f "$spec_file" ]]; then
      echo "{\"systemMessage\": \"[TDD] 테스트 파일 없음: $spec_file\\n→ 동일 경로에 $spec_file을 생성하고, 주요 메서드에 대한 유닛 테스트를 작성하세요.\\n  describe/it 구조, jest.mock()으로 의존성 모킹.\"}"
    fi
    exit 0 ;;
esac

exit 0
