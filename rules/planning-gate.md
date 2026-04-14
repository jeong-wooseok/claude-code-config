# Planning Gate

## 진입 조건 (하나라도 해당 시 plan mode 진입)
- 3개 이상 파일 변경 예상
- 신규 모듈/기능 추가
- 아키텍처 변경 (DB 스키마, API 구조, 라우팅)
- 사용자가 "~해줘" 형태의 모호한 요구 → 먼저 계획 수립

## 스킵 허용
- 단일 파일 버그 수정, 타이포, 설정 변경
- 사용자가 구체적 파일/라인/변경사항을 지정한 경우

## 버그 수정 세션 스코핑
- 여러 버그를 한 세션에서 처리할 때도 **한 번에 하나씩** 순차 처리
- 각 버그 수정 후 검증 게이트 통과 → 다음 버그
- 버그 수정 중 발견한 다른 문제는 메모만, 현재 버그에 집중
- 3개 이상 파일 변경이 필요한 버그 수정은 plan mode 진입

## 계획 필수 포함 사항
- Context: 왜 이 변경이 필요한가
- 영향 범위: 수정 대상 파일 목록
- 접근법: 선택한 방식과 그 이유
- 검증 방법: 어떻게 확인할 것인가

## 태스크 분해 프로세스
계획 수립 시 작업을 atomic task로 분해한다.

### Atomic Task 요건
- 단일 세션에서 완료 가능
- 명시적 acceptance criteria 포함
- 검증 단계 포함 (테스트, 빌드, 수동 확인)
- 의존성 순서대로 정렬

### 슬라이싱 전략
- **Vertical Slice**: 전체 스택을 얇게 관통 (Entity → DTO → Service → Controller → 프론트)
- **Contract-First**: API 스펙 먼저 정의 → 백엔드/프론트 병렬 작업
- **Risk-First**: 불확실하거나 위험한 부분을 먼저 검증

### 예시
```
Task 1: User Entity + CreateUserDto 정의 (SDD)
  - AC: Entity 생성, migration 생성, DTO에 class-validator
  - 검증: npx tsc --noEmit

Task 2: UserService.create() 구현 + 테스트 (TDD)
  - AC: service 구현, spec.ts 작성, 테스트 통과
  - 검증: npx jest --testPathPattern=user.service

Task 3: UserController + Swagger 연결
  - AC: POST /users 엔드포인트, @ApiProperty, 수동 테스트
  - 검증: npm run build && curl 테스트
```

## 반합리화

| 합리화 시도 | 현실 |
|------------|------|
| "간단해서 계획 필요 없다" | '간단한' 작업이 3파일 이상 건드리면 예측 실패 확률 높음 |
| "계획 세우면 느려진다" | 계획 없이 시작한 작업의 재작업 비용이 더 큼 |
| "코드 짜면서 생각하겠다" | 아키텍처 결정은 코딩 전에 내려야 변경 비용 최소화 |

## 강제 방식
- CLAUDE.md 가이던스 (소프트) — plan mode 진입은 Claude 판단에 위임
- Hook 강제 불가: 변경 규모를 사전에 판단하기 어려움
