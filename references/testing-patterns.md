# Testing Patterns

NestJS + Next.js 프로젝트용 테스트 패턴 레퍼런스.
TDD Protocol(`rules/tdd-protocol.md`)과 함께 참조한다.

---

## 1. 기본 구조: Arrange-Act-Assert

```typescript
it('should return user when valid id', async () => {
  // Arrange — 준비
  const mockUser = { id: 1, name: 'Kim' };
  jest.spyOn(repo, 'findOne').mockResolvedValue(mockUser);

  // Act — 실행
  const result = await service.findById(1);

  // Assert — 검증
  expect(result).toEqual(mockUser);
});
```

## 2. 네이밍 컨벤션

`[대상] [기대 동작] [조건]`

```typescript
// Good
'createUser should throw ConflictException when email duplicated'
'findAll should return empty array when no users exist'
'updateUser should update only provided fields'

// Bad
'test create', 'should work', 'user test'
```

## 3. Jest 어설션 기법

### 동등성
```typescript
expect(a).toBe(b);           // strict (===)
expect(a).toEqual(b);        // deep equal
expect(a).toStrictEqual(b);  // deep + type strict
```

### Truthiness
```typescript
expect(a).toBeNull();
expect(a).toBeDefined();
expect(a).toBeTruthy();
```

### 숫자
```typescript
expect(a).toBeGreaterThan(3);
expect(a).toBeCloseTo(0.3, 5);  // 부동소수점
```

### 문자열 / 컬렉션
```typescript
expect(str).toMatch(/pattern/);
expect(arr).toContain(item);
expect(arr).toHaveLength(3);
```

### 에러
```typescript
expect(() => fn()).toThrow(ConflictException);
expect(() => fn()).toThrow('specific message');
await expect(asyncFn()).rejects.toThrow(NotFoundException);
```

### 비동기
```typescript
await expect(asyncFn()).resolves.toEqual(expected);
await expect(asyncFn()).rejects.toThrow(Error);
```

## 4. 모킹 전략

### Mock 대상 (시스템 경계)
- TypeORM Repository
- HTTP 요청 (외부 API)
- 파일 시스템
- 외부 서비스 (메일, 알림, 결제)

### Mock 금지 (내부)
- 비즈니스 로직 함수
- 순수 유틸리티 함수
- 같은 모듈의 private 메서드

### Repository Mock 패턴
```typescript
const mockRepo = {
  find: jest.fn(),
  findOne: jest.fn(),
  save: jest.fn(),
  create: jest.fn(),
  delete: jest.fn(),
};

const module = await Test.createTestingModule({
  providers: [
    UserService,
    { provide: getRepositoryToken(User), useValue: mockRepo },
  ],
}).compile();
```

### 모듈 Mock (선택적 오버라이드)
```typescript
jest.mock('./utils', () => ({
  ...jest.requireActual('./utils'),
  fetchExternal: jest.fn(),  // 외부 호출만 mock
}));
```

## 5. NestJS Testing Module 패턴

### Service 테스트
```typescript
describe('UserService', () => {
  let service: UserService;
  let repo: jest.Mocked<Repository<User>>;

  beforeEach(async () => {
    const module = await Test.createTestingModule({
      providers: [
        UserService,
        { provide: getRepositoryToken(User), useValue: createMockRepo() },
      ],
    }).compile();

    service = module.get(UserService);
    repo = module.get(getRepositoryToken(User));
  });

  // tests...
});
```

### Controller 테스트 (e2e 스타일)
```typescript
describe('UserController (e2e)', () => {
  let app: INestApplication;

  beforeAll(async () => {
    const module = await Test.createTestingModule({
      imports: [AppModule],
    }).compile();

    app = module.createNestApplication();
    app.useGlobalPipes(new ValidationPipe({ whitelist: true }));
    await app.init();
  });

  it('POST /users should create user', () => {
    return request(app.getHttpServer())
      .post('/users')
      .send({ name: 'Kim', email: 'kim@test.com' })
      .expect(201)
      .expect(res => {
        expect(res.body.name).toBe('Kim');
      });
  });
});
```

## 6. React Testing Library 패턴 (참고)

```typescript
// 역할 기반 쿼리 우선 (test-id 지양)
screen.getByRole('button', { name: '저장' });
screen.getByLabelText('이메일');

// 비동기 대기
await waitFor(() => {
  expect(screen.getByText('저장 완료')).toBeInTheDocument();
});

// 사용자 상호작용
await userEvent.click(screen.getByRole('button', { name: '제출' }));
await userEvent.type(screen.getByLabelText('이름'), 'Kim');
```

## 7. 안티패턴

| 안티패턴 | 문제 |
|---------|------|
| 구현 세부사항 테스트 | 리팩토링 시 테스트 깨짐 → 내부가 아닌 동작 테스트 |
| 과도한 스냅샷 | 의미 없는 변경에 실패 → 핵심 출력만 스냅샷 |
| 테스트 간 상태 공유 | 테스트 순서 의존성 → 각 테스트에서 독립 setup |
| 서드파티 코드 테스트 | 유지보수 부담 → 우리 코드와의 통합만 테스트 |
| 영구 skip/xtest | 숨겨진 문제 → skip 시 이슈 트래킹, 기한 내 해결 |
| 비동기 에러 미처리 | 테스트 통과하지만 실제 실패 → rejects/try-catch 필수 |
| DAMP 대신 DRY 과다 적용 | 테스트 가독성 저하 → 테스트에서는 약간의 중복 허용 |

## 8. 테스트 피라미드

```
        /  E2E  \        ~5%  (Playwright, supertest)
       / Integration \    ~15% (Controller + Service + DB)
      /    Unit Tests  \  ~80% (Service, 유틸리티)
```

> "If you liked it, you should have put a test on it." — Beyonce Rule
