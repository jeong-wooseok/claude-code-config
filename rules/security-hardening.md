# Security & Hardening

## 원칙
외부 입력은 적대적, 시크릿은 신성불가침, 인가 검증은 필수.

## 3단계 경계 시스템

### Always Do (예외 없음)
- 모든 외부 입력을 시스템 경계에서 검증 (class-validator + ValidationPipe)
- 파라미터화된 쿼리만 사용 (TypeORM 쿼리 빌더, Repository API)
- 출력 인코딩으로 XSS 방지 (React JSX 자동 이스케이프 활용)
- 외부 통신 HTTPS 강제
- 비밀번호 해싱 bcrypt(saltRounds ≥ 12) / scrypt / argon2
- 보안 헤더 설정 (helmet 미들웨어)
- 쿠키: httpOnly, secure, sameSite
- 릴리스 전 `npm audit` 실행

### Ask First (사용자 승인 필요)
- 새 인증 플로우 또는 auth 로직 변경
- 민감 데이터 저장 범위 추가
- 새 외부 서비스 통합
- CORS 설정 변경
- 파일 업로드 핸들러 추가
- Rate limiting 조정
- 권한/역할 상승 로직

### Never Do (절대 금지)
- 시크릿을 코드/git에 커밋 (.env, API 키, 토큰)
- 민감 데이터 로그 출력 (비밀번호, 토큰, PII)
- 클라이언트 사이드 검증만으로 보안 의존
- 편의를 위해 보안 헤더 비활성화
- `eval()`, `innerHTML`에 사용자 데이터 삽입
- 인증 토큰을 localStorage에 저장 (httpOnly 쿠키 사용)
- 사용자에게 스택 트레이스 노출

## NestJS 특화 보안 패턴

### 입력 검증
```typescript
// main.ts — 글로벌 ValidationPipe
app.useGlobalPipes(new ValidationPipe({
  whitelist: true,        // DTO에 없는 필드 자동 제거
  forbidNonWhitelisted: true,
  transform: true,
}));
```
- 모든 DTO에 class-validator 데코레이터 필수
- zod 스키마 사용 시 route handler 레벨에서 적용

### 인증/인가
- NestJS Guards로 엔드포인트 보호 (`@UseGuards(AuthGuard)`)
- "인증만이 아니라 인가도 확인" — 매 엔드포인트에서 소유권/역할 검증
- Rate limiting: 일반 API ~100req/15min, 인증 엔드포인트 ~10req/15min

### TypeORM 보안
- Raw SQL 금지. Repository/QueryBuilder의 파라미터 바인딩 사용
- `createQueryBuilder().where("user.id = :id", { id })` — 문자열 보간 금지

### CORS
```typescript
app.enableCors({
  origin: ['https://specific-domain.com'],  // 와일드카드(*) 금지
  methods: ['GET', 'POST', 'PUT', 'DELETE'],
  credentials: true,
});
```

## OWASP Top 10 매핑

| OWASP | NestJS/Next.js 대응 |
|-------|-------------------|
| A01 Broken Access Control | Guards + 소유권 검증 매 엔드포인트 |
| A02 Cryptographic Failures | bcrypt 해싱, HTTPS 강제, 환경변수 시크릿 |
| A03 Injection | TypeORM 파라미터 바인딩, class-validator |
| A04 Insecure Design | DTO whitelist, 최소 권한 원칙 |
| A05 Security Misconfiguration | helmet, CORS 명시적 설정, NODE_ENV=production |
| A06 Vulnerable Components | npm audit, 의존성 업데이트 |
| A07 Auth Failures | Rate limiting, 세션 만료, 안전한 쿠키 |
| A08 Data Integrity | 입력 검증, CSRF 토큰 |
| A09 Logging Failures | 감사 로그 (민감 데이터 제외) |
| A10 SSRF | 외부 URL 입력 검증, 내부 네트워크 접근 차단 |

## npm audit 트리아지 기준
우선순위: (1) 심각도 → (2) 취약 코드 도달 가능성 → (3) 패치 가용성
- Critical/High: 즉시 수정
- Moderate: 도달 가능하면 수정, 아니면 다음 스프린트
- Low: 기록 후 정기 리뷰에서 처리

## Secrets 관리
- `.env.example` — 템플릿만 커밋 (값 없이 키 이름만)
- `.env`, `.env.local`, `*.key`, `*.pem` — `.gitignore`에 등록
- guard-sensitive-files.sh hook이 .env 편집 자동 차단

## 파일 업로드 보안
- MIME 타입 제한 (허용 목록 방식)
- 파일 크기 제한
- 중요 파일은 magic bytes 검증
- 업로드 경로를 public 디렉토리 외부에 격리

## 반합리화

| 합리화 시도 | 현실 |
|------------|------|
| "내부 API니까 검증 불필요" | 내부 서비스도 공격 경로가 될 수 있음 |
| "프레임워크가 알아서 해준다" | 프레임워크 기본값이 항상 안전하진 않음 |
| "개발 환경에서만 이러니까" | 개발 설정이 프로덕션에 유출될 수 있음 |
| "나중에 보안 리뷰하겠다" | 보안 부채는 기술 부채보다 비용이 크다 |

## Red Flags
- SQL 쿼리에 사용자 입력 직접 삽입
- git 히스토리에 시크릿 존재
- 보호 엔드포인트에 인증/인가 누락
- CORS origin: '*'
- 인증 엔드포인트 rate limiting 없음
- 에러 응답에 스택 트레이스 노출
- npm audit critical 취약점 미패치
