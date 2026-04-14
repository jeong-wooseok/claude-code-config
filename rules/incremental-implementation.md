# Incremental Implementation

## 원칙
얇은 수직 슬라이스로 구현. 한 조각 구현 → 테스트 → 검증 → 커밋 → 다음 조각.

> "Slice 1의 버그를 방치하면 Slice 2-5가 전부 틀린다."

## 반복 사이클

```
Implement → Test → Verify → Commit → Next Slice
```

매 슬라이스 후 검증 게이트:
- [ ] 기존 테스트 통과 (`npm test`)
- [ ] 빌드 성공 (`npm run build`)
- [ ] 타입 체크 통과
- [ ] 린트 통과
- [ ] 새 기능 정상 동작
- [ ] 서술적 커밋 메시지로 커밋

## 슬라이싱 전략

### Vertical Slice (수직)
전체 스택을 관통하는 얇은 조각.
```
Slice 1: User Entity + CreateUserDto + Service.create() + POST /users
Slice 2: Service.findAll() + GET /users + 페이지네이션
Slice 3: Service.update() + UpdateUserDto + PUT /users/:id
Slice 4: Service.delete() + DELETE /users/:id + 소프트 삭제
```

### Contract-First (계약 우선)
API 스펙 먼저 정의 → 백엔드/프론트 병렬 작업.

### Risk-First (위험 우선)
불확실하거나 기술적 위험이 큰 부분을 먼저 구현하여 가정 검증.

## 핵심 규칙

1. **단순함 우선**: 명백하고 직관적인 해결책 선택. 조기 추상화 금지
2. **스코프 규율**: 태스크가 요구하는 것만 수정. 관련 없는 문제는 메모만
3. **한 번에 하나**: 커밋에 관심사 섞지 않음
4. **컴파일 가능 상태 유지**: 슬라이스 사이에 빌드 깨뜨리지 않음
5. **안전한 기본값**: 새 코드는 보수적이고 opt-in
6. **롤백 친화**: 각 슬라이스는 독립적으로 revert 가능

## Red Flags
- 테스트 전 100줄 이상 작성
- 관련 없는 변경을 한 커밋에 혼합
- 검증 단계 건너뛰기
- 커밋하지 않은 변경사항 누적
