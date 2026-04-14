# Security Checklist

NestJS + Next.js 프로젝트용 보안 점검 체크리스트.
코드 리뷰 또는 릴리스 전 참조한다.

---

## 1. Pre-Commit 보호
- [ ] `.gitignore`에 `.env`, `.env.local`, `*.key`, `*.pem` 등록
- [ ] 스테이징된 파일에 하드코딩된 시크릿 없음
- [ ] `.env.example`은 값 없이 키 이름만 포함

## 2. 인증 (Authentication)
- [ ] 비밀번호 해싱: bcrypt (saltRounds ≥ 12), scrypt, 또는 argon2
- [ ] 세션 쿠키: `httpOnly: true`, `secure: true`, `sameSite: 'strict'`
- [ ] 로그인 엔드포인트 rate limiting (~10 attempts/15min)
- [ ] 비밀번호 리셋 토큰: 시간 제한 + 1회용
- [ ] JWT 사용 시: 짧은 만료 시간, refresh token은 httpOnly 쿠키

## 3. 인가 (Authorization)
- [ ] 모든 보호 라우트에 AuthGuard 적용
- [ ] 리소스 접근 시 소유권/역할 검증 (IDOR 방지)
- [ ] 관리자 엔드포인트에 역할 기반 가드 적용
- [ ] "인증 ≠ 인가" — 로그인 여부뿐 아니라 권한도 확인

## 4. 입력 검증 (Input Validation)
- [ ] 글로벌 ValidationPipe: `whitelist: true`, `forbidNonWhitelisted: true`
- [ ] 모든 DTO에 class-validator 데코레이터
- [ ] 문자열 길이, 숫자 범위, enum 값 제한
- [ ] 파일 업로드: MIME 타입 제한 + 크기 제한
- [ ] 파라미터화된 쿼리만 사용 (문자열 보간 SQL 금지)

## 5. 보안 헤더
- [ ] `helmet()` 미들웨어 적용
- [ ] Content-Security-Policy 설정
- [ ] Strict-Transport-Security: `max-age=31536000; includeSubDomains`
- [ ] X-Content-Type-Options: `nosniff`
- [ ] X-Frame-Options: `DENY`

## 6. CORS
- [ ] origin에 명시적 도메인 나열 (와일드카드 `*` 금지)
- [ ] 허용 HTTP 메서드 제한
- [ ] credentials: true일 때 origin 와일드카드 절대 금지

## 7. 데이터 보호
- [ ] API 응답에서 민감 필드 제외 (password, token 등)
- [ ] 규제 대상 개인정보 암호화 (저장 시)
- [ ] 외부 통신 HTTPS 강제
- [ ] 로그에 민감 데이터 출력 안 함

## 8. 의존성 관리
- [ ] `npm audit` 실행 — critical/high 취약점 없음
- [ ] 취약 패키지 즉시 업데이트
- [ ] 미사용 의존성 제거

## 9. 에러 처리
- [ ] 프로덕션 에러 응답: 제네릭 메시지만 (스택 트레이스 노출 금지)
- [ ] 데이터베이스 상세 정보 노출 금지
- [ ] 내부 시스템 정보 노출 금지

## 10. OWASP Top 10 매핑

| # | 취약점 | 방어 |
|---|--------|------|
| A01 | Broken Access Control | Guards + 소유권 검증 |
| A02 | Cryptographic Failures | bcrypt, HTTPS, 환경변수 시크릿 |
| A03 | Injection | 파라미터화 쿼리, class-validator |
| A04 | Insecure Design | DTO whitelist, 최소 권한 |
| A05 | Security Misconfiguration | helmet, CORS 명시, NODE_ENV |
| A06 | Vulnerable Components | npm audit |
| A07 | Auth Failures | Rate limiting, 세션 만료 |
| A08 | Data Integrity | CSRF 토큰, 입력 검증 |
| A09 | Logging Failures | 감사 로그 (민감 데이터 제외) |
| A10 | SSRF | 외부 URL 검증, 내부 네트워크 차단 |
