# Definition of Done

## 작업 완료 체크리스트
구현 작업 종료 전 아래 항목을 확인한다.

### 필수 (Must)
- [ ] 코드가 lint 통과 (`npm run lint`)
- [ ] TypeScript 컴파일 에러 없음 (`npm run build` 또는 `npx tsc --noEmit`)
- [ ] 수정된 모듈의 테스트 통과 (`npx jest --testPathPattern=<module>`)
- [ ] 수정 파일에 TODO/FIXME 주석 잔존 없음
- [ ] 변경 기능의 주요 시나리오를 코드 추적으로 검증 (프론트→API→서비스→DB→응답→UI)
- [ ] 새 필드 추가 시 Entity/DTO + types/index.ts + API 함수 3곳 동기화 확인

### 권장 (Should)
- [ ] Entity 변경 시 migration 생성됨
- [ ] DTO 변경 시 프론트 타입 동기화됨
- [ ] 신규 API 엔드포인트에 Swagger 데코레이터 포함
- [ ] 비즈니스 로직 변경 시 관련 테스트 추가/수정

### 선택 (Nice to have)
- [ ] 복잡한 로직에 인라인 주석 추가
- [ ] 커밋 메시지가 변경 내용을 정확히 반영

## 강제 방식
- **Hook (PostToolUse)**: post-edit-lint.sh가 TS/JS 편집 후 eslint 자동 실행
- **Hook (Stop)**: verify-before-stop.sh가 TSC/lint/TODO + Entity-타입 동기화 검증
- **가이던스**: Claude가 작업 완료 시 이 체크리스트 + e2e-review-checklist.md 기준으로 자체 점검
