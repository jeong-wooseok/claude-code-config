# TDD Protocol

## 원칙
구현 파일에는 대응하는 테스트 파일이 존재해야 한다.

## 적용 대상
- `*.service.ts` → `*.service.spec.ts`
- `*.controller.ts` → `*.controller.spec.ts`
- `lib/**/*.ts` (유틸리티) → 같은 경로에 `*.spec.ts` 또는 `*.test.ts`

## 제외 대상
- `*.entity.ts`, `*.dto.ts` — 스키마 정의는 테스트 불필요
- `*.module.ts` — NestJS 모듈 등록
- `*.config.ts` — 설정 파일
- 프론트엔드 컴포넌트 (현재 테스트 프레임워크 미구성)

## Red-Green-Refactor 워크플로우
1. **Red**: 실패하는 테스트 먼저 작성 (기대 동작 정의)
2. **Green**: 테스트를 통과시키는 최소한의 코드 작성
3. **Refactor**: 동작 유지하면서 코드 개선 (테스트가 보호)
4. 반복

### 워크플로우
1. 새 서비스/컨트롤러 생성 시 → `.spec.ts` 파일 동시 생성
2. 기존 파일 수정 시 → 관련 테스트 업데이트 또는 추가
3. 구현 완료 후 → `npx jest --testPathPattern=<module>` 실행

## 테스트 작성 규칙

### 네이밍 패턴
`[대상] [기대 동작] [조건]`
```typescript
// Good
it('createUser should throw ConflictException when email already exists')
it('findById should return null when user not found')

// Bad
it('test createUser')
it('should work')
```

### 구조: Arrange-Act-Assert
```typescript
it('should return user when valid id provided', async () => {
  // Arrange — 테스트 데이터 준비
  const user = createMockUser({ id: 1 });
  jest.spyOn(repo, 'findOne').mockResolvedValue(user);

  // Act — 대상 동작 실행
  const result = await service.findById(1);

  // Assert — 결과 검증
  expect(result).toEqual(user);
});
```

### 모킹 경계 원칙
**Mock 대상** (시스템 경계):
- DB (TypeORM Repository)
- HTTP 요청 (외부 API 호출)
- 파일 시스템
- 외부 서비스 (메일, 알림)

**Mock 금지** (내부 로직):
- 내부 유틸리티 함수
- 비즈니스 로직 함수
- 순수 함수
- 같은 모듈의 private 메서드

### NestJS Testing Module 패턴
```typescript
beforeEach(async () => {
  const module = await Test.createTestingModule({
    providers: [
      UserService,
      { provide: getRepositoryToken(User), useValue: mockRepo },
    ],
  }).compile();
  service = module.get(UserService);
});
```

## 반합리화

| 합리화 시도 | 현실 |
|------------|------|
| "시간이 없어서 테스트는 나중에" | 테스트 없는 코드는 다음 변경에서 버그 확률 급증 |
| "간단한 로직이라 테스트 불필요" | '간단한' 로직에서 엣지 케이스 버그 가장 많이 발생 |
| "수동 테스트로 확인했다" | 수동 확인은 1회성, 회귀 방지 불가 |
| "mock이 너무 많아서 테스트 의미 없다" | mock이 많으면 설계 문제 신호. 리팩토링 우선 |

## 강제 방식
- **Hook (PostToolUse)**: `.service.ts` / `.controller.ts` 편집 시
  대응 `.spec.ts` 존재 여부 체크 → 없으면 systemMessage 경고
