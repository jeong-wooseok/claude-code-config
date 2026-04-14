# Global Operational Context

## Operator Profile
- 섹타나인(SECTA9INE) IT PLANNING팀 기획자, 한국어 화자
- 주 업무: 사내 시스템 구축(ITMS 등), AI 자동화, 보고/입찰/제안 문서 작성
- 기획자 관점: 아키텍처 설계와 요구사항 정의가 주, 구현은 Claude Code에 위임

## Cross-Project Conventions
- 한국어 UI: 사용자 노출 문자열 한국어, 코드/주석은 영어
- 백엔드: NestJS + TypeORM / 프론트: Next.js + shadcn/ui + Tailwind
- Python 3.12~3.13, Node.js 23 + npm
- Path alias: 프로젝트 tsconfig 별칭 항상 사용
- Git: 한국어 프로젝트는 한국어 커밋 허용
- **환경**: Windows 11 (Git Bash). Docker는 인프라에만 사용, 앱은 네이티브 실행
- **금지 패턴**: /dev/stdin, /dev/null 등 Unix 전용 경로 사용 금지

## Workflow
- 요구사항 전달 → 아키텍처 리뷰 → 계획 승인 → 구현 위임
- 문서 생성(PPTX/XLSX/PDF): document-skills 플러그인
- 이전 세션 이어받기: git log + CLAUDE.md 확인 후 시작

## Completion Protocol (완료 선언 규약)
- lint/build 통과만으로 완료 선언 금지
- 구현 완료 후 반드시 수행:
  1. 변경 기능의 주요 시나리오를 코드 추적으로 검증 (e2e-review-checklist 참조)
  2. 새 필드 추가 시 프론트→백엔드 전체 경로 확인
  3. 검증 결과를 검수 보고 형식으로 제출

## Bug-Fix Protocol (버그 수정 규약)
- **한 번에 하나**: 버그 1건 수정 → 검증 → 완료 보고 → 다음 버그
- 수정 중 다른 문제 발견 시: 메모만 남기고 현재 버그에 집중
- 완료 기준: (1) 원인 식별 (2) 수정 (3) 회귀 테스트 (4) 기존 테스트 통과
- 스코프 확대 금지 — "이것도 같이 고치자"는 별도 작업으로 분리

## Rules (세부 규칙은 .claude/rules/ 참조)
- **Planning Gate**: 3+파일 변경 / 신규 기능 / 아키텍처 변경 시 plan mode 필수 → `rules/planning-gate.md`
- **SDD**: Entity→DTO→Service→Controller 순서, 스키마 우선 → `rules/sdd-requirement.md`
- **TDD**: Red-Green-Refactor, 구현 파일에 대응 .spec.ts 필수 → `rules/tdd-protocol.md`
- **DoD**: lint/build/test 통과, TODO 잔존 없음 → `rules/definition-of-done.md`
- **Debugging**: Stop-the-Line + 6단계 트리아지 → `rules/debugging-triage.md`
- **Security**: OWASP 기반 3단계 경계 (Always/Ask/Never) → `rules/security-hardening.md`
- **Code Review**: 5축 리뷰 (Correctness/Readability/Architecture/Security/Performance) → `rules/code-review-standard.md`
- **Incremental**: Vertical Slice + 매 슬라이스 검증 게이트 → `rules/incremental-implementation.md`
- **E2E Review**: 프론트→백엔드 타입 정합성, UI 시나리오 추적 → `rules/e2e-review-checklist.md`
- **Authorization**: RBAC/ABAC/ReBAC 모델 선택, NestJS Guard/소유권 패턴 → `rules/authorization-design.md`
- **Agent Personas**: 서브에이전트 페르소나 (Code Reviewer, Security Auditor) → `rules/agent-personas.md`
- **Agent 운영**: `/agent-rules` 명령으로 로드

## References (참조 체크리스트, .claude/references/)
- **Security Checklist**: OWASP + NestJS 보안 점검 → `references/security-checklist.md`
- **Performance Checklist**: Core Web Vitals + DB/번들 최적화 → `references/performance-checklist.md`
- **Testing Patterns**: AAA 패턴, Jest 기법, NestJS 테스트 → `references/testing-patterns.md`

## Enforcement (hooks에서 자동 강제)
- 민감 파일(.env/credentials) 편집 차단 → `hooks/guard-sensitive-files.sh`
- 파괴적 명령(rm -rf, force push) 차단 → `hooks/guard-destructive-cmd.sh`
- TS/JS 편집 후 eslint 자동 실행 → `hooks/post-edit-lint.sh`
- Entity/DTO 변경 시 SDD 경고, 테스트 미존재 시 TDD 경고 → `hooks/check-sdd-tdd.sh`
- Telegram 알림 → `hooks/notify-telegram.sh`
