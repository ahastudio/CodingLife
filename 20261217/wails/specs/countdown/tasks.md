# Tasks: 카운트다운

## Goal

시작, 일시정지, 초기화가 동작하고,
남은 시간이 시스템 시계에 맞게 부채꼴과 `mm:ss`로 보이며,
상태가 바뀔 때만 이벤트가 나간다.

## Current Phase

✅ Phase 4: Testing

## Phases

### Phase 1: Requirements & Discovery ✅

- [x] 요구사항 정의
- [x] 기존 코드 분석
- [x] 스펙 문서 작성 (spec.md)

### Phase 2: Planning & Structure ✅

- [x] 구현 계획 작성 (plan.md)
- [x] 기존 코드 상세 분석
- [x] 관련 클래스/메서드 존재 여부 확인

### Phase 3: Implementation ✅

- [x] UI Layer 구현 (`App.tsx`)
- [x] Bridge Layer 구현 (`wails.ts`)
- [x] Application Layer 구현 (`app.go`, `main.go`)
- [x] Service Layer 구현 (`service.go`)
- [x] Domain Layer 구현 (`timer.go`)
- [x] 단계별 컴파일 검증

### Phase 4: Testing ✅

- [x] 전체 빌드 확인 (`make check`)
- [x] 전체 테스트 통과 확인 (`-race` 포함)
- [x] 인수 테스트 (`frontend/src/App.test.tsx`)

## Notes

- 진행할 때마다 Phase 상태를 업데이트하세요: ⏸️ 대기 → 🔄 진행 중 → ✅ 완료
- 결정 사항은 findings.md의 Technical Decisions에 기록하세요.
- 오류는 findings.md의 Issues Encountered에 기록하세요.
