# Performance Checklist

NestJS + Next.js 프로젝트용 성능 점검 체크리스트.
"측정 없는 최적화는 추측이다."

---

## 1. Core Web Vitals 타겟

| 메트릭 | Good | 설명 |
|--------|------|------|
| LCP (Largest Contentful Paint) | ≤ 2.5s | 최대 콘텐츠 요소 렌더링 시간 |
| INP (Interaction to Next Paint) | ≤ 200ms | 상호작용-반응 지연 |
| CLS (Cumulative Layout Shift) | ≤ 0.1 | 레이아웃 변동 누적 |

## 2. 성능 예산

| 항목 | 기준 |
|------|------|
| JavaScript 번들 | < 200KB gzipped |
| CSS | < 50KB gzipped |
| API 응답 시간 (p95) | < 200ms |
| Lighthouse Performance | ≥ 90 |

## 3. 프론트엔드 (Next.js) 체크리스트

### 번들 & 로딩
- [ ] 코드 스플리팅 적용 (`dynamic()`, `lazy()`)
- [ ] 미사용 의존성 tree-shaking
- [ ] 이미지: `next/image` 사용 (자동 최적화, lazy loading)
- [ ] 이미지에 width/height 명시 (CLS 방지)
- [ ] 폰트: `next/font` 사용 (FOUT/FOIT 방지)

### React 리렌더 방지
- [ ] 불필요한 리렌더: `React.memo`, `useMemo`, `useCallback` 적절히 사용
- [ ] 안정적 참조: 렌더 함수 내에서 객체/배열 리터럴 생성 최소화
- [ ] 컨텍스트 분리: 자주 변하는 값과 드물게 변하는 값 분리
- [ ] 무거운 계산: `useMemo`로 캐싱

### 대용량 목록
- [ ] 가상화 적용 (react-virtual, react-window) — 1000+ 아이템
- [ ] 무한 스크롤 or 페이지네이션

## 4. 백엔드 (NestJS + TypeORM) 체크리스트

### DB 쿼리
- [ ] N+1 쿼리 방지: `relations` 옵션 또는 `leftJoinAndSelect`
- [ ] 자주 조회하는 컬럼에 인덱스 존재
- [ ] 목록 API에 페이지네이션 필수 (`take`, `skip`)
- [ ] 바운드 없는 조회 금지 (항상 limit 설정)

### 캐싱
- [ ] 자주 조회되는 정적 데이터: 인메모리 캐시 (TTL 포함)
- [ ] HTTP 캐시 헤더 적절히 설정
- [ ] CDN 캐싱 활용 (정적 자산)

### 비동기 처리
- [ ] CPU 집약 작업: 큐(BullMQ 등)로 비동기 처리
- [ ] 동기 블로킹 I/O 금지

### API 응답
- [ ] 필요한 필드만 select (`queryBuilder.select()`)
- [ ] 큰 응답: 압축(gzip) 활성화
- [ ] 불필요한 join 제거

## 5. 최적화 워크플로우

```
MEASURE → IDENTIFY → FIX → VERIFY → GUARD
```

1. **MEASURE**: Lighthouse, DevTools, APM으로 baseline 측정
2. **IDENTIFY**: 프로파일링으로 실제 병목 특정 (추측 금지)
3. **FIX**: 특정된 병목만 수정
4. **VERIFY**: 수정 후 재측정으로 개선 확인
5. **GUARD**: CI에 성능 예산 추가하여 회귀 방지

## 6. 안티패턴

| 안티패턴 | 해결 |
|---------|------|
| N+1 쿼리 (루프 내 개별 조회) | `relations`/`join`으로 일괄 조회 |
| 바운드 없는 전체 조회 | 항상 `take`/`skip` 페이지네이션 |
| 이미지 크기 미지정 | width/height 필수, next/image 사용 |
| 렌더 내 객체 리터럴 생성 | useMemo/useCallback으로 안정적 참조 |
| 거대 번들 | dynamic import + tree-shaking |
| 캐시 미적용 | HTTP 헤더 + 인메모리 캐시 (TTL) |

## 7. 참고 기준
> "100ms 지연이 전환율에 영향을 미친다." — 성능은 UX이자 비즈니스 지표.
