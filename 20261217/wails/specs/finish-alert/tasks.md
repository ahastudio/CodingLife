# Tasks: 종료 알림

## Goal

실행 중이던 타이머가 끝나면 알림음이 매번 정확히 한 번 울리고,
소리 장치가 새로 만들어지거나 정지 상태여도 안정적으로 동작한다.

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
- [x] Sound Layer 구현 (`beep.ts`)
- [x] Bridge Layer 구현 (`wails.ts`)
- [x] Service Layer 구현 (`service.go`)
- [x] 단계별 컴파일 검증

### Phase 4: Testing ✅

- [x] 전체 빌드 확인 (`make check`)
- [x] 전체 테스트 통과 확인
- [x] 인수 테스트 (`frontend/src/App.test.tsx`)

## Notes

- 진행할 때마다 Phase 상태를 업데이트하세요: ⏸️ 대기 → 🔄 진행 중 → ✅ 완료
- 결정 사항은 findings.md의 Technical Decisions에 기록하세요.
- 오류는 findings.md의 Issues Encountered에 기록하세요.
