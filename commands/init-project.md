현재 프로젝트를 분석하여 얇은 CLAUDE.md 오버레이를 생성하세요.

절차:
1. README.md, package.json 또는 pyproject.toml, docker-compose.yml 읽기
2. src/ 또는 app/ 구조 1단계 스캔
3. 다음 섹션만 포함하는 CLAUDE.md 생성:
   - Project Overview (1문단)
   - Development Commands (빌드/테스트/실행)
   - Architecture (모듈, 패턴, 핵심 파일)
   - Domain Notes (비즈니스 규칙)

포함하지 않을 것:
- 운영 스타일 (글로벌 CLAUDE.md에 있음)
- 일반적 코딩 조언
- hooks로 강제할 규칙

작성 전 사용자 리뷰를 위해 내용을 먼저 출력하세요.
