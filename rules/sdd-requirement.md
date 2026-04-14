# SDD (Schema-Driven Development) Requirement

## 원칙
스키마/스펙이 구현보다 먼저. Entity → DTO → Service → Controller 순서.

## 적용 대상
- `*.entity.ts` — DB 스키마 정의
- `*.dto.ts` / `dto/*.ts` — API 입출력 스펙
- `migration/*.ts` — DB 마이그레이션
- `types/index.ts` (프론트) — 공유 타입 정의

## 워크플로우
1. Entity 변경 → migration 생성 검토 (`npm run migration:generate`)
2. DTO 정의 → class-validator 데코레이터 포함
3. Service 구현 → Entity/DTO에 맞춰 작성
4. Controller 연결 → Swagger 데코레이터 포함
5. 프론트 타입 동기화 → `types/index.ts` 업데이트

## 스펙 문서 6대 영역
신규 기능/모듈 구현 시 아래 영역을 먼저 정의한다.

1. **Objective**: 무엇을, 왜, 성공 기준은 무엇인가
2. **Commands**: 빌드/테스트/린트/개발 실행 명령어
3. **Project Structure**: 소스 구성과 테스트 위치
4. **Code Style**: 설명이 아닌 실제 코드 스니펫으로 패턴 제시
5. **Testing Strategy**: 프레임워크, 커버리지 기준, 테스트 레벨
6. **Boundaries**: Always do / Ask first / Never do 분류

## Living Document 원칙
- 결정이 바뀌면 스펙 문서 업데이트
- 스코프 변경 시 스펙에 반영 후 구현
- 스펙은 버전 관리에 커밋하고 PR에서 참조

## 반합리화

| 합리화 시도 | 현실 |
|------------|------|
| "뻔한 기능이라 스펙 불필요" | '뻔한' 기능에서 가정 충돌이 가장 많이 발생 |
| "코드가 곧 스펙이다" | 코드는 '어떻게'만 말하지, '왜'와 '경계'를 설명 못함 |
| "스펙 쓸 시간에 코딩하겠다" | 스펙 없이 시작한 구현의 재작업 비용이 스펙 작성 비용보다 큼 |

## 강제 방식
- **Hook (PostToolUse)**: `*.entity.ts` 편집 시 systemMessage 경고
  → "Entity 변경됨. migration 생성 및 DTO 동기화 필요"
- **Hook (PostToolUse)**: `*.dto.ts` 편집 시 systemMessage
  → "DTO 변경됨. 프론트 타입 동기화 확인"
