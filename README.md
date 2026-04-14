# Claude Code Environment Configuration

> SECTA9INE IT PLANNING팀 Claude Code 운영 환경 설정 패키지

SECTA9INE IT PLANNING팀의 Claude Code 운영 설정.
NestJS + TypeORM / Next.js + shadcn/ui + Tailwind 기반 프로젝트를 위한 규칙, 참조 체크리스트, 자동화 hooks를 정의한다.

기획자 중심 워크플로우에 맞춰 **구현 위임, 품질 게이트 자동화, 보안 강제**를 달성하는 구조.

---

## 설치 방법

### 방법 1: 직접 복사

```bash
git clone https://github.com/jeong-wooseok/claude-code-config.git
cp -r claude-code-config/* ~/.claude/
cp claude-code-config/.gitignore ~/.claude/
cp claude-code-config/.gitattributes ~/.claude/
```

### 방법 2: 심볼릭 링크 (업데이트 용이)

```bash
git clone https://github.com/jeong-wooseok/claude-code-config.git ~/claude-code-config

# 규칙/참조/hooks/명령어만 링크
ln -sf ~/claude-code-config/rules ~/.claude/rules
ln -sf ~/claude-code-config/references ~/.claude/references
ln -sf ~/claude-code-config/hooks ~/.claude/hooks
ln -sf ~/claude-code-config/commands ~/.claude/commands

# CLAUDE.md, settings.json은 직접 복사 후 커스터마이징
cp ~/claude-code-config/CLAUDE.md ~/.claude/
cp ~/claude-code-config/settings.json ~/.claude/
```

### 직접 생성 필요 파일 (레포에 미포함)

| 파일 | 용도 | 예시 |
|------|------|------|
| `settings.local.json` | 로컬 전용 권한 오버라이드 | `{"permissions":{"allow":["Bash(codex:*)"]}}` |
| `server.json` | MCP 서버 설정 (API 키 포함) | OpenAI, 외부 서비스 키 |
| `channels/telegram/.env` | Telegram 알림 연동 | `TELEGRAM_BOT_TOKEN=...`, `TELEGRAM_CHAT_ID=...` |

---

## 기술 스택 컨텍스트

| 영역 | 기술 |
|------|------|
| 백엔드 | NestJS + TypeORM |
| 프론트엔드 | Next.js + shadcn/ui + Tailwind |
| 런타임 | Python 3.12~3.13, Node.js 23 + npm |
| 환경 | Windows 11 (Git Bash), Docker는 인프라에만 |
| 언어 | UI 한국어, 코드/주석 영어 |
| 모델 | Claude Opus 4.6 (1M context), effort: high |

---

## 디렉토리 구조

```
claude-code-config/              # 이 레포 = ~/.claude/ 내용물
├── CLAUDE.md                    # 글로벌 지시문 (라우팅 문서)
├── settings.json                # 모델, 권한, hooks, 플러그인 설정
├── README.md                    # 이 문서
│
├── rules/                       # 개발 프로세스 규칙 (11개)
│   ├── planning-gate.md         # 계획 수립 게이트 + 태스크 분해
│   ├── sdd-requirement.md       # Schema-Driven Development
│   ├── tdd-protocol.md          # Test-Driven Development
│   ├── incremental-implementation.md  # 점진적 구현 (Vertical Slice)
│   ├── definition-of-done.md    # 작업 완료 체크리스트
│   ├── e2e-review-checklist.md  # 프론트↔백엔드 E2E 검수
│   ├── code-review-standard.md  # 5축 코드 리뷰 프레임워크
│   ├── debugging-triage.md      # 디버깅 트리아지 프로세스
│   ├── security-hardening.md    # 보안 하드닝 규칙
│   ├── authorization-design.md  # RBAC/ABAC/ReBAC 권한 설계
│   └── agent-personas.md        # 서브에이전트 페르소나 정의
│
├── references/                  # 참조 체크리스트 (3개)
│   ├── security-checklist.md    # OWASP + NestJS 보안 점검
│   ├── performance-checklist.md # Core Web Vitals + DB/번들 최적화
│   └── testing-patterns.md      # Jest/NestJS 테스트 패턴 레퍼런스
│
├── hooks/                       # 자동화 hooks (8개)
│   ├── session-init.sh          # [SessionStart] 프로젝트 감지 + 상태 보고
│   ├── guard-sensitive-files.sh # [PreToolUse] 민감 파일 편집 차단
│   ├── guard-destructive-cmd.sh # [PreToolUse] 파괴적 명령 차단
│   ├── post-edit-lint.sh        # [PostToolUse] TS/JS 편집 후 ESLint 자동 실행
│   ├── check-sdd-tdd.sh         # [PostToolUse] SDD/TDD 경고 메시지
│   ├── verify-before-stop.sh    # [Stop] DoD 자동 검증 (빌드/린트/TODO)
│   ├── notify-telegram.sh       # [Notification] Telegram 알림
│   └── parse-json.js            # hooks 공용 JSON 파서 유틸리티
│
└── commands/                    # 슬래시 명령 (6개)
    ├── status.md               # /status — 프로젝트 상태 체크리스트
    ├── review.md               # /review — 서브에이전트 코드 리뷰
    ├── progress.md             # /progress — 세션 간 진행 추적
    ├── handoff.md              # /handoff — 다음 세션 인계 요약
    ├── init-project.md         # /init-project — CLAUDE.md 오버레이 생성
    └── agent-rules.md          # /agent-rules — 멀티에이전트 운영 원칙
```

> **레포에 미포함** (직접 생성 필요): `settings.local.json`, `server.json`, `channels/`, `plugins/`, `projects/`

---

## Rules 상세

### 개발 라이프사이클

아래 규칙들은 개발 워크플로우의 각 단계를 커버한다.

```
Define ──→ Plan ──→ Build ──→ Verify ──→ Review ──→ Ship
  │          │        │          │          │
  SDD    Planning  Incremental  TDD     Code Review
         Gate     Implementation       E2E Checklist
                                       Security
                                       Debugging
```

#### 1. Planning Gate (`rules/planning-gate.md`)
| 항목 | 내용 |
|------|------|
| 트리거 | 3+파일 변경, 신규 모듈, 아키텍처 변경, 모호한 요구 |
| 스킵 | 단일 파일 수정, 타이포, 사용자가 구체적 지시 |
| 핵심 | plan mode 진입 → Context/영향범위/접근법/검증 포함 |
| 강화 | 태스크 분해(atomic task + acceptance criteria), 슬라이싱 전략(Vertical/Contract-First/Risk-First) |

#### 2. SDD (`rules/sdd-requirement.md`)
| 항목 | 내용 |
|------|------|
| 원칙 | 스키마가 구현보다 먼저. Entity → DTO → Service → Controller |
| 스펙 6대 영역 | Objective, Commands, Structure, Style, Testing, Boundaries |
| Living Document | 결정 변경 시 스펙 업데이트, 버전 관리 커밋 |
| 강제 | Hook이 Entity/DTO 편집 감지 → migration/타입 동기화 경고 |

#### 3. TDD Protocol (`rules/tdd-protocol.md`)
| 항목 | 내용 |
|------|------|
| 원칙 | 구현 파일에 대응 `.spec.ts` 필수 |
| 워크플로우 | Red(실패 테스트) → Green(최소 통과) → Refactor(개선) |
| 네이밍 | `[대상] [기대 동작] [조건]` |
| 구조 | Arrange-Act-Assert |
| 모킹 경계 | 시스템 경계(DB, HTTP, 외부 서비스)만 mock, 내부 로직 mock 금지 |
| 강제 | Hook이 `.service.ts`/`.controller.ts` 편집 시 `.spec.ts` 존재 확인 |

#### 4. Incremental Implementation (`rules/incremental-implementation.md`)
| 항목 | 내용 |
|------|------|
| 원칙 | 얇은 수직 슬라이스: 구현 → 테스트 → 검증 → 커밋 → 다음 |
| 검증 게이트 | 매 슬라이스: test + build + type check + lint |
| 핵심 규칙 | 단순함 우선, 스코프 규율, 한 번에 하나, 컴파일 가능 유지 |

#### 5. Definition of Done (`rules/definition-of-done.md`)
| 항목 | 내용 |
|------|------|
| 필수 | lint 통과, TypeScript 빌드, 테스트 통과, TODO/FIXME 없음 |
| 권장 | migration 생성, 프론트 타입 동기화, Swagger 데코레이터 |
| 강제 | `verify-before-stop.sh` Hook이 Stop 시점에 자동 검증 |

#### 6. E2E Review Checklist (`rules/e2e-review-checklist.md`)
| 항목 | 내용 |
|------|------|
| 적용 | 구현 완료 후, lint/build 통과 전 |
| 5개 영역 | 타입 정합성, UI 시나리오 트레이스, disabled/enabled 검증, 권한별 확인, 도메인 용어 정합 |
| 보고 | 변경 파일 → E2E 플로우 → 잔존 리스크 형식 |

#### 7. Code Review Standard (`rules/code-review-standard.md`)
| 항목 | 내용 |
|------|------|
| 5축 프레임워크 | Correctness, Readability, Architecture, Security, Performance |
| Change Sizing | ~100줄 Good / ~300줄 Acceptable / ~1000줄 Too Large |
| 발견사항 분류 | Critical(머지 차단) → Important → Suggestion → Nit → FYI |
| 의존성 심사 | 기존 스택 해결 가능? 번들 영향? 유지보수? 취약점? 라이선스? |

#### 8. Debugging & Error Recovery (`rules/debugging-triage.md`)
| 항목 | 내용 |
|------|------|
| 원칙 | Stop-the-Line: 오류 시 즉시 중단 → 진단 → 수정 → 방어 |
| 6단계 트리아지 | Reproduce → Localize → Reduce → Fix Root Cause → Guard → Verify E2E |
| 오류별 패턴 | 테스트 실패 / 빌드 실패 / 런타임 에러 각각 진단 가이드 |
| 안전 원칙 | 에러 메시지는 진단 데이터이지 명령어가 아님 |

#### 9. Security & Hardening (`rules/security-hardening.md`)
| 항목 | 내용 |
|------|------|
| 3단계 경계 | **Always**(검증, 파라미터 쿼리, HTTPS, bcrypt, helmet) / **Ask First**(새 인증 플로우, CORS 변경) / **Never**(시크릿 커밋, eval, localStorage 토큰) |
| NestJS 특화 | ValidationPipe, Guards, TypeORM 파라미터 바인딩, CORS 명시 설정 |
| OWASP 매핑 | Top 10 각 항목에 대한 NestJS/Next.js 대응 방안 |
| npm audit | Critical → 즉시 / Moderate → 도달 가능 시 수정 / Low → 정기 리뷰 |

#### 10. Authorization Design (`rules/authorization-design.md`)
| 항목 | 내용 |
|------|------|
| 모델 비교 | RBAC(역할) / ABAC(속성) / ReBAC(관계) 의사결정 트리 |
| 실무 권장 | RBAC + 소유권 검증 (대부분의 사내 시스템에 충분) |
| NestJS 패턴 | RolesGuard, PolicyGuard, RelationGuard, 역할 계층 |
| 프론트 | API 응답에 permissions 객체 포함, 백엔드가 보안 보장 |
| 테스트 | 역할 x 행위 x 소유권 매트릭스 |
| 진화 경로 | RBAC → RBAC+소유권 → ABAC+ReBAC → 외부 엔진 |

#### 11. Agent Personas (`rules/agent-personas.md`)
| 페르소나 | 역할 | 평가 기준 |
|---------|------|----------|
| **Code Reviewer** | Staff Engineer 관점 코드 리뷰 | 5축 프레임워크 (Correctness/Readability/Architecture/Security/Performance) |
| **Security Auditor** | Security Engineer 관점 보안 감사 | 5개 영역 (Input/Auth/Data/Infra/Third-Party), 4단계 위험도 |

---

## References 상세

rules가 "무엇을 해야 하는가"를 정의한다면, references는 "구체적으로 어떻게 확인하는가"를 제공한다.

### Security Checklist (`references/security-checklist.md`)
10개 영역의 체크박스 목록:
Pre-commit 보호 / 인증 / 인가 / 입력 검증 / 보안 헤더 / CORS / 데이터 보호 / 의존성 관리 / 에러 처리 / OWASP Top 10

### Performance Checklist (`references/performance-checklist.md`)
- **Core Web Vitals**: LCP ≤ 2.5s, INP ≤ 200ms, CLS ≤ 0.1
- **성능 예산**: JS < 200KB gzip, CSS < 50KB gzip, API p95 < 200ms
- **프론트엔드**: 코드 스플리팅, 이미지 최적화, React 리렌더 방지
- **백엔드**: N+1 쿼리, 인덱스, 페이지네이션, 캐싱
- **워크플로우**: MEASURE → IDENTIFY → FIX → VERIFY → GUARD

### Testing Patterns (`references/testing-patterns.md`)
- **기본 구조**: Arrange-Act-Assert, 네이밍 컨벤션
- **Jest 기법**: 동등성, truthiness, 에러, 비동기 어설션
- **모킹 전략**: Repository mock, 모듈 mock, 경계 원칙
- **NestJS 패턴**: Testing Module, Service 테스트, Controller e2e
- **React 패턴**: 역할 기반 쿼리, waitFor, userEvent
- **테스트 피라미드**: Unit 80% / Integration 15% / E2E 5%

---

## Commands 요약

| 명령 | 용도 |
|------|------|
| `/status` | Git 상태, Docker 컨테이너, 세션 작업 요약 |
| `/review` | 서브에이전트로 독립 코드 리뷰 (context firewall) |
| `/progress` | `claude-progress.txt` 기반 세션 간 진행 추적 (append-only) |
| `/handoff` | 다음 세션에 붙여넣을 인계 요약 생성 |
| `/init-project` | 프로젝트 분석 → 얇은 CLAUDE.md 오버레이 생성 |
| `/agent-rules` | 멀티에이전트 병렬 운영 원칙 활성화 |

---

## Hooks 상세

### 실행 타이밍

```
SessionStart ──→ PreToolUse ──→ [Tool 실행] ──→ PostToolUse ──→ ... ──→ Stop
     │                │                              │                    │
session-init.sh  guard-sensitive   post-edit-lint.sh  verify-before-stop.sh
                 guard-destructive check-sdd-tdd.sh
                                                          Notification
                                                               │
                                                      notify-telegram.sh
```

### 각 Hook 설명

| Hook | 타이밍 | 동작 | 차단 |
|------|--------|------|------|
| `session-init.sh` | SessionStart | 프로젝트 타입 감지, Git 상태, 빌드 건강 체크, progress 파일 확인 | No |
| `guard-sensitive-files.sh` | PreToolUse (Edit/Write) | `.env`, credentials, lock, `.git/` 편집 시 차단 | **Yes** (exit 2) |
| `guard-destructive-cmd.sh` | PreToolUse (Bash) | `rm -rf /`, `DROP TABLE`, `git push --force`, `git reset --hard` 차단 | **Yes** (exit 2) |
| `post-edit-lint.sh` | PostToolUse (Edit/Write) | TS/JS 편집 후 가장 가까운 ESLint로 `--fix` 실행, 에러 보고 | No |
| `check-sdd-tdd.sh` | PostToolUse (Edit/Write) | Entity 편집 → SDD 경고, Service/Controller 편집 → .spec.ts 존재 확인 | No |
| `verify-before-stop.sh` | Stop | TypeScript 빌드 + ESLint + TODO/FIXME 잔존 검사 | **Yes** (exit 2) |
| `notify-telegram.sh` | Notification | 권한 대기, 유휴 등 이벤트를 Telegram 채널로 알림 | No |
| `parse-json.js` | (유틸리티) | stdin JSON에서 특정 필드 추출. 다른 hooks에서 호출 | - |

### 차단 동작
- `exit 0`: 통과 (정상)
- `exit 2`: **차단** — Claude 에이전트에게 에러를 전달하고 작업 재개 유도

---

## 플러그인

`settings.json`에서 활성화된 플러그인:

| 플러그인 | 출처 | 용도 |
|---------|------|------|
| `document-skills` | anthropic-agent-skills | PPTX, XLSX, PDF, DOCX 문서 생성/편집 |
| `example-skills` | anthropic-agent-skills | 알고리즘 아트, 프론트엔드 디자인, 캔버스 등 |
| `telegram` | claude-plugins-official | Telegram 채널 연동 (메시지 수신/발신) |
| `codex` | openai-codex | Codex 보조 에이전트 연동 |

---

## 설정 (settings.json)

### 모델
- **기본 모델**: `opus[1m]` (Claude Opus 4.6, 1M 컨텍스트)
- **Effort**: `high`

### 권한
**허용 (allow)**:
`npm`, `npx`, `node`, `pip`, `python`, `git`, `docker`, `docker-compose`, `where`, `which`, `ls`, `cat`, `head`, `tail`, `wc`, `curl`, `codex`, plugins 디렉토리 읽기

**차단 (deny)**:
`rm -rf /`, `git push --force`, `git reset --hard`, `format`, `del /s`

---

## 규칙 간 관계

```
┌─────────────────────────────────────────────────────────────┐
│                    Planning Gate                             │
│  3+ files / 신규 모듈 / 아키텍처 변경 → plan mode 진입      │
└─────────┬───────────────────────────────────────────────────┘
          │ 계획 승인 후
          ▼
┌─────────────────────┐    ┌──────────────────────────────────┐
│  SDD                │───→│  Incremental Implementation      │
│  Entity → DTO →     │    │  Vertical Slice 반복:            │
│  Service → Controller│    │  구현 → 테스트 → 검증 → 커밋     │
└─────────────────────┘    └───────────┬──────────────────────┘
                                       │ 각 슬라이스마다
                                       ▼
                           ┌──────────────────────────────────┐
                           │  TDD Protocol                    │
                           │  Red → Green → Refactor          │
                           │  + Security Hardening 적용       │
                           └───────────┬──────────────────────┘
                                       │ 구현 완료 후
                                       ▼
                           ┌──────────────────────────────────┐
                           │  E2E Review Checklist            │
                           │  타입 정합 / 시나리오 트레이스    │
                           │  + Code Review Standard (5축)    │
                           └───────────┬──────────────────────┘
                                       │ 리뷰 완료 후
                                       ▼
                           ┌──────────────────────────────────┐
                           │  Definition of Done              │
                           │  lint + build + test + TODO 검사 │
                           │  (verify-before-stop.sh 자동)    │
                           └──────────────────────────────────┘
```

오류 발생 시 어느 단계에서든 **Debugging Triage**가 개입:
Stop-the-Line → 6단계 트리아지 → 근본 원인 수정 → 회귀 테스트 → 원래 흐름 복귀

---

## 반합리화 (Anti-Rationalization)

각 규칙에는 "합리화 시도 vs 현실" 테이블이 포함되어 있다.
이는 addyosmani/agent-skills의 Rationalizations 패턴을 적용한 것으로, AI 에이전트가 프로세스를 건너뛰려는 일반적인 합리화를 사전에 차단한다.

**대표 예시:**

| 합리화 시도 | 현실 | 출처 규칙 |
|------------|------|----------|
| "간단해서 계획 필요 없다" | 3파일 이상이면 예측 실패 확률 높음 | Planning Gate |
| "코드가 곧 스펙이다" | 코드는 '어떻게'만 말함. '왜'와 '경계' 없음 | SDD |
| "시간 없어서 테스트는 나중에" | 테스트 없는 코드는 다음 변경에서 버그 급증 | TDD |
| "동작하니까 됐다" | 읽기 어렵거나 안전하지 않은 코드는 복리 부채 | Code Review |
| "재현 안 해도 원인 안다" | 재현 없이는 오진 확률 높음 | Debugging |
| "내부 API니까 검증 불필요" | 내부 서비스도 공격 경로가 될 수 있음 | Security |
| "AI 생성 코드니까 괜찮다" | AI 코드는 자신감 있게 그럴듯해서 더 주의 필요 | Code Review |

---

## 설계 원칙

이 구조는 다음 원칙에 기반한다:

1. **CLAUDE.md는 라우팅 문서** — 세부 내용은 rules/와 references/에 분리
2. **Rules = 프로세스, References = 체크리스트** — 규칙과 참조의 역할 구분
3. **Hooks = 자동 강제** — 사람이 기억하지 않아도 시스템이 강제
4. **반합리화** — 프로세스 건너뛰기를 사전 차단
5. **NestJS/Next.js 특화** — 범용 원칙을 실제 기술 스택에 매핑
6. **프로젝트별 확장** — 글로벌 규칙 위에 프로젝트 CLAUDE.md로 오버레이

---

## 참고

- 기반: [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills)
- 커스터마이징: SECTA9INE 업무 환경 + NestJS/Next.js 스택에 맞게 조정
- 라이선스: MIT

### zip에서 제외된 항목
- `server.json` — API 키 포함
- `.credentials.json` — 인증 정보
- `channels/` — 봇 토큰
- `backups/`, `cache/`, `debug/`, `file-history/`, `plans/` — 런타임 생성 파일
- `plugins/marketplaces/` — `claude plugin install`로 자동 설치

---

## 참고

- 기반: [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills) (19 skills, 3 agents, 4 references)
- 커스터마이징: SECTA9INE 업무 환경 + NestJS/Next.js 스택에 맞게 조정
- 마지막 업데이트: 2026-04-13
