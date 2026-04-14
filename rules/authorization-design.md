# Authorization Design (권한 관리 설계 지침)

## 원칙
"인증(Authentication)은 '누구인가', 인가(Authorization)는 '무엇을 할 수 있는가'."
인증 통과 후에도 **모든 리소스 접근에 인가 검증**이 필요하다.

---

## 권한 모델 비교

| 모델 | 핵심 개념 | 판단 기준 | 적합 시나리오 |
|------|----------|----------|-------------|
| **RBAC** | 역할(Role) → 권한(Permission) | 사용자의 역할 | 역할이 고정적이고 5개 이하, 조직 구조가 단순 |
| **ABAC** | 속성(Attribute) 기반 정책 | 주체/리소스/환경 속성 조합 | 부서/직급/시간대 등 다차원 조건, 동적 정책 필요 |
| **ReBAC** | 관계(Relationship) 그래프 | 주체와 리소스 간 관계 | 소유권/멤버십/계층 기반 접근, 공유/위임 기능 |

### 모델 선택 의사결정 트리

```
Q1. 역할 5개 이하 + 권한이 역할에 1:1 매핑?
  → YES → RBAC (가장 단순, 대부분의 사내 시스템에 충분)
  → NO ↓

Q2. "같은 역할이라도 조건에 따라 다른 권한" 필요?
    (예: 본인 부서만, 근무 시간만, 특정 등급 이상만)
  → YES → ABAC (정책 엔진 도입)
  → NO ↓

Q3. "이 리소스의 소유자/멤버/상위관리자"처럼 관계로 판단?
    (예: 프로젝트 멤버만 편집, 상위 부서장 승인)
  → YES → ReBAC (관계 그래프)
  → NO → RBAC + 소유권 검증 조합으로 충분
```

### 혼합 모델 (실무에서 가장 흔함)
순수 단일 모델보다 **RBAC + 소유권 검증**(ReBAC 요소)이 실무에서 가장 흔하다.
- 기본 접근: RBAC로 역할 기반 필터링
- 세부 접근: 리소스 소유자/관련자 검증 (ReBAC 요소)
- 예외 정책: 시간/IP/속성 기반 조건 (ABAC 요소)

---

## 1. RBAC (Role-Based Access Control)

### 개념
사용자 → 역할 → 권한. 역할이 권한의 묶음 역할을 한다.

### 설계 원칙
- **최소 권한 원칙**: 각 역할에 필요한 최소 권한만 부여
- **역할 계층**: 상위 역할이 하위 역할의 권한을 포함 (ADMIN ⊃ MANAGER ⊃ MEMBER ⊃ VIEWER)
- **역할 폭발 방지**: 역할이 10개 이상 늘어나면 ABAC 전환 검토

### NestJS 구현 패턴

#### 역할 정의 (Enum)
```typescript
export enum Role {
  ADMIN = 'ADMIN',
  MANAGER = 'MANAGER',
  MEMBER = 'MEMBER',
  VIEWER = 'VIEWER',
}
```

#### 역할 데코레이터
```typescript
// roles.decorator.ts
export const Roles = (...roles: Role[]) => SetMetadata('roles', roles);
```

#### RolesGuard
```typescript
@Injectable()
export class RolesGuard implements CanActivate {
  constructor(private reflector: Reflector) {}

  canActivate(context: ExecutionContext): boolean {
    const requiredRoles = this.reflector.getAllAndOverride<Role[]>('roles', [
      context.getHandler(),
      context.getClass(),
    ]);
    if (!requiredRoles) return true; // 역할 미지정 = 인증만 필요

    const { user } = context.switchToHttp().getRequest();
    return requiredRoles.some(role => user.role === role);
  }
}
```

#### Controller 적용
```typescript
@Post()
@Roles(Role.ADMIN, Role.MANAGER)
create(@Body() dto: CreateDto, @CurrentUser() user: User) { ... }

@Get()
@Roles(Role.ADMIN, Role.MANAGER, Role.MEMBER, Role.VIEWER)
findAll(@CurrentUser() user: User) { ... }
```

### 역할 계층 패턴
역할 계층이 있으면 Guard에서 계층 비교:
```typescript
const ROLE_HIERARCHY: Record<Role, number> = {
  [Role.VIEWER]: 1,
  [Role.MEMBER]: 2,
  [Role.MANAGER]: 3,
  [Role.ADMIN]: 4,
};

// Guard 내부: 사용자 역할 레벨 >= 요구 역할 레벨
const userLevel = ROLE_HIERARCHY[user.role];
const minRequired = Math.min(...requiredRoles.map(r => ROLE_HIERARCHY[r]));
return userLevel >= minRequired;
```

---

## 2. ABAC (Attribute-Based Access Control)

### 개념
정책(Policy)이 주체(Subject), 리소스(Resource), 행위(Action), 환경(Environment)의 **속성 조합**으로 접근을 결정한다.

### 설계 원칙
- **정책은 선언적**: 코드가 아닌 정책 정의로 관리 (JSON/YAML/DSL)
- **속성 수집 계층 분리**: 속성 제공자(PIP) → 정책 판단(PDP) → 정책 실행(PEP)
- **기본 거부**: 명시적 허용 정책이 없으면 거부

### 정책 구조 예시
```typescript
interface Policy {
  effect: 'allow' | 'deny';
  subjects: { role?: Role[]; department?: string[]; grade?: number };
  resources: { type: string; owner?: 'self' | 'department' | 'any' };
  actions: string[];   // 'create' | 'read' | 'update' | 'delete'
  conditions?: {
    timeRange?: { start: string; end: string };  // 근무 시간 제한
    ipRange?: string[];                           // 네트워크 제한
    resourceAge?: { maxDays: number };            // 리소스 생성 후 N일 이내
  };
}
```

### NestJS 구현 패턴

#### 정책 데코레이터
```typescript
export const CheckPolicy = (resource: string, action: string) =>
  SetMetadata('policy', { resource, action });
```

#### PolicyGuard (PEP)
```typescript
@Injectable()
export class PolicyGuard implements CanActivate {
  constructor(
    private reflector: Reflector,
    private policyService: PolicyService,
  ) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const policy = this.reflector.get('policy', context.getHandler());
    if (!policy) return true;

    const request = context.switchToHttp().getRequest();
    const { user } = request;

    // 속성 수집
    const attributes = {
      subject: { id: user.id, role: user.role, department: user.departmentId },
      resource: { type: policy.resource, id: request.params.id },
      action: policy.action,
      environment: { ip: request.ip, time: new Date() },
    };

    return this.policyService.evaluate(attributes);
  }
}
```

#### PolicyService (PDP)
```typescript
@Injectable()
export class PolicyService {
  private policies: Policy[] = [...]; // DB 또는 설정 파일에서 로드

  evaluate(attrs: PolicyAttributes): boolean {
    const applicable = this.policies.filter(p => this.matches(p, attrs));
    // 명시적 deny가 하나라도 있으면 거부 (deny-overrides)
    if (applicable.some(p => p.effect === 'deny')) return false;
    // 허용 정책이 하나라도 있으면 허가
    return applicable.some(p => p.effect === 'allow');
  }
}
```

### ABAC 도입 시점 (RBAC에서 전환)
- "MANAGER인데 자기 부서만" → 역할 + 부서 속성 조합 필요
- "근무 시간에만 승인 가능" → 환경 속성(시간) 필요
- "3일 이내 생성된 요청만 수정 가능" → 리소스 속성(생성일) 필요
- 역할별 분기 if문이 Service에 10개 이상 → 정책 엔진으로 추출

---

## 3. ReBAC (Relationship-Based Access Control)

### 개념
주체와 리소스 간의 **관계(Relationship)**로 접근을 결정한다.
"이 사용자가 이 리소스의 소유자/멤버/관리자인가?"

### 설계 원칙
- **관계 튜플**: `(주체, 관계, 리소스)` — 예: `(user:1, owner, project:5)`
- **관계 추론**: 직접 관계뿐 아니라 간접 관계도 평가 (부서장 → 부서 → 프로젝트)
- **관계 스키마**: 어떤 관계가 어떤 권한을 암시하는지 정의

### 관계 모델 예시
```
project:
  relations:
    owner: user           # 프로젝트 소유자
    member: user          # 프로젝트 멤버
    viewer: user          # 프로젝트 조회자
  permissions:
    edit: owner | member  # 소유자 또는 멤버가 편집 가능
    view: edit | viewer   # 편집 가능자 또는 조회자가 조회 가능
    delete: owner         # 소유자만 삭제 가능

work-log:
  relations:
    author: user
    project: project
  permissions:
    edit: author & project.member  # 작성자이면서 프로젝트 멤버
    view: project.viewer           # 프로젝트 조회자
    approve: project.owner         # 프로젝트 소유자가 승인
```

### NestJS 구현 패턴

#### 소유권 검증 (가장 흔한 ReBAC 요소)
```typescript
// 서비스 레벨에서 소유권 검증
async update(id: string, dto: UpdateDto, currentUser: User) {
  const entity = await this.repo.findOne({ where: { id } });
  if (!entity) throw new NotFoundException();

  // 소유자 또는 ADMIN만 수정 가능
  if (entity.userId !== currentUser.id && currentUser.role !== Role.ADMIN) {
    throw new ForbiddenException('본인 또는 관리자만 수정할 수 있습니다');
  }

  return this.repo.save({ ...entity, ...dto });
}
```

#### 관계 기반 Guard (범용)
```typescript
export const CheckRelation = (resource: string, relation: string) =>
  SetMetadata('relation', { resource, relation });

@Injectable()
export class RelationGuard implements CanActivate {
  constructor(
    private reflector: Reflector,
    private relationService: RelationService,
  ) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const meta = this.reflector.get('relation', context.getHandler());
    if (!meta) return true;

    const request = context.switchToHttp().getRequest();
    const resourceId = request.params.id;
    const userId = request.user.id;

    return this.relationService.check(userId, meta.relation, meta.resource, resourceId);
  }
}
```

#### 관계 서비스 (간단 구현)
```typescript
@Injectable()
export class RelationService {
  constructor(
    @InjectRepository(ProjectMember) private memberRepo: Repository<ProjectMember>,
  ) {}

  async check(userId: string, relation: string, resource: string, resourceId: string): Promise<boolean> {
    if (resource === 'project') {
      const membership = await this.memberRepo.findOne({
        where: { userId, projectId: resourceId, role: relation },
      });
      return !!membership;
    }
    return false;
  }
}
```

### 외부 ReBAC 엔진
규모가 커지면 자체 구현 대신 전문 엔진 도입 검토:
- **OpenFGA** (CNCF, Zanzibar 기반) — 관계 튜플 저장/쿼리
- **SpiceDB** (Zanzibar 기반) — gRPC API, 스키마 정의
- **Casbin** (Go/Node.js) — RBAC/ABAC/ReBAC 통합 라이브러리
- **CASL** (Node.js) — 프론트/백엔드 통합 권한 라이브러리, NestJS 친화적

---

## 4. 프론트엔드 권한 처리

### 원칙
- 프론트엔드 권한 검사는 **UX 목적** (버튼 숨기기, 메뉴 비활성화)
- **보안은 백엔드에서만 보장** — 프론트 검사를 우회하면 API가 차단해야 함
- 동일한 권한 로직을 프론트/백엔드에서 중복 작성하지 말 것 → 공유 타입 또는 API 응답에 포함

### 패턴: API 응답에 권한 포함
```typescript
// 백엔드 응답
interface ProjectResponse {
  id: string;
  name: string;
  permissions: {
    canEdit: boolean;
    canDelete: boolean;
    canApprove: boolean;
  };
}

// 프론트 사용
<Button disabled={!project.permissions.canEdit}>수정</Button>
```

### 패턴: 역할 기반 UI 분기
```typescript
// 역할 상수 (프론트)
const canManage = ['ADMIN', 'MANAGER'].includes(user.role);

// 컴포넌트
{canManage && <Button onClick={handleApprove}>승인</Button>}
```

### 주의사항
- disabled 버튼에는 **왜 비활성인지** 시각적 안내 제공 (툴팁 등)
- 역할 하드코딩보다 **permissions 객체**를 API에서 받는 것이 유연

---

## 5. 공통 구현 규칙

### 인가 검증 위치
| 검증 유형 | 위치 | 방법 |
|----------|------|------|
| 역할 기반 (RBAC) | Guard (Controller 진입 전) | `@Roles()` + `RolesGuard` |
| 소유권/관계 (ReBAC) | Service (비즈니스 로직 내) | 엔티티 조회 후 소유자 비교 |
| 속성/정책 (ABAC) | Guard 또는 Interceptor | PolicyGuard + PolicyService |
| 프론트 UI | 컴포넌트 렌더링 | permissions 객체 또는 역할 분기 |

### 필수 검증 패턴
```typescript
// 1. 역할 검증 (Guard 레벨)
@Roles(Role.ADMIN, Role.MANAGER)

// 2. 소유권 검증 (Service 레벨) — 모든 수정/삭제 엔드포인트에 필수
if (entity.userId !== currentUser.id && currentUser.role !== Role.ADMIN) {
  throw new ForbiddenException();
}

// 3. 범위 제한 (Query 레벨) — 목록 조회 시
const where: FindOptionsWhere<Entity> = {};
if (currentUser.role === Role.MEMBER) {
  where.userId = currentUser.id; // 본인 데이터만
} else if (currentUser.role === Role.MANAGER) {
  where.departmentId = currentUser.departmentId; // 부서 데이터만
}
// ADMIN: 제한 없음
```

### 감사 로깅
권한 관련 이벤트는 반드시 로깅:
- 권한 부여/변경/회수
- 접근 거부 (403) 발생
- 관리자의 타인 데이터 접근
- 역할 승격/강등

### 테스트 전략
권한 테스트는 **역할 × 행위 × 소유권** 매트릭스로 작성:
```typescript
describe('WorkLogService.update', () => {
  it('MEMBER: 본인 작업 수정 → 성공');
  it('MEMBER: 타인 작업 수정 → ForbiddenException');
  it('MANAGER: 본인 부서 작업 수정 → 성공');
  it('MANAGER: 타 부서 작업 수정 → ForbiddenException');
  it('ADMIN: 모든 작업 수정 → 성공');
  it('VIEWER: 모든 작업 수정 → ForbiddenException');
});
```

---

## 모델 진화 경로

```
RBAC (역할 기반)
  ↓ 역할 5+ 또는 조건부 권한 필요 시
RBAC + 소유권 검증 (ReBAC 요소 혼합)
  ↓ 부서/시간/속성 기반 정책 필요 시
ABAC (정책 엔진) + ReBAC (관계 그래프)
  ↓ 대규모 멀티테넌트, 복잡한 공유/위임
외부 엔진 (OpenFGA, SpiceDB, Casbin)
```

> 대부분의 사내 시스템은 **RBAC + 소유권 검증** 단계에서 충분하다.
> 과도한 권한 모델은 복잡성만 증가시킨다. 필요에 의해서만 진화시킬 것.

---

## 반합리화

| 합리화 시도 | 현실 |
|------------|------|
| "내부 시스템이라 권한 불필요" | 내부 사용자도 실수하고 오용한다. 최소 권한 원칙은 보편적 |
| "프론트에서 버튼 숨기면 된다" | 프론트 검사는 UX일 뿐. API가 차단하지 않으면 보안이 아님 |
| "ADMIN이면 다 되게 하자" | ADMIN도 로깅 필수. 감사 추적 없는 전권은 사고 시 추적 불가 |
| "나중에 권한 추가하겠다" | 권한 없이 배포된 API는 공격 표면. 초기부터 Guard 적용 |
| "복잡한 모델이 더 안전하다" | 이해할 수 없는 권한 모델은 우회당한다. 단순하고 명확한 것이 안전 |

## Red Flags
- 인증만 있고 인가 없는 API 엔드포인트
- Service에 역할 분기 if문이 10개 이상 (정책 엔진 추출 필요)
- 프론트에서만 권한 검사하고 백엔드 Guard 없음
- ADMIN 역할이 로깅 없이 모든 작업 가능
- 하드코딩된 사용자 ID로 권한 우회
- 목록 조회 API에 범위 제한 없음 (모든 사용자가 전체 데이터 조회)
