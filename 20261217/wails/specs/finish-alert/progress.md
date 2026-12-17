# Progress Log

> **각 단계를 완료하거나 문제가 발생하면 업데이트하세요.**

## Session 2026-12-17

### Phase 1: Requirements & Discovery ✅

**작업 내역**:

1. 기존 `beep`와 종료 이벤트 흐름을 읽었다
2. 알림마다 `AudioContext`를 새로 만드는 문제를 발견했다

**생성/수정 파일**:

- `specs/finish-alert/spec.md` (새로 생성)

### Phase 2: Planning & Structure ✅

**작업 내역**:

1. 바깥(App 인수 테스트)에서 안쪽(`beep`, `Service`)으로 가는 단계를 계획했다

**생성/수정 파일**:

- `specs/finish-alert/plan.md` (새로 생성)

### Phase 3: Implementation ✅

**작업 내역**:

1. `beep.test.ts`를 먼저 작성해 두 건이 실패(RED)하는 것을 확인했다
2. `beep.ts`를 상수와 작은 함수로 나누고 장치를 재사용하도록 구현했다(GREEN)
3. 일시정지 때 종료 알림이 울리는 버그를 테스트로 먼저 확인하고(RED) `Timer`의 만료 기록으로 고쳤다(GREEN)

**생성/수정 파일**:

- `frontend/src/beep.ts` (수정)
- `frontend/src/beep.test.ts` (새로 생성)
- `internal/timer/timer.go` (수정)
- `internal/timer/timer_test.go` (수정)
- `internal/timer/service.go` (수정)
- `internal/timer/service_test.go` (수정)

### Phase 4: Testing ✅

**작업 내역**:

1. 프런트엔드 테스트와 커버리지가 통과했다
2. 인수 테스트는 `frontend/src/App.test.tsx`로 자동화했다

## Test Results

> **테스트를 실행할 때마다 해당 행을 갱신하세요. (이력 누적 ❌, 종류별 최신 결과만 유지)**

| Test                        | Input             | Expected       | Actual         | Status |
| --------------------------- | ----------------- | -------------- | -------------- | ------ |
| 처음 호출                   | `beep()`          | 오실레이터 3   | 오실레이터 3   | ✅     |
| 여러 번 호출                | `beep()` × 2      | 장치 1, 소리 6 | 장치 1, 소리 6 | ✅     |
| 장치가 정지 상태            | `suspended`       | resume 1회     | resume 1회     | ✅     |
| 장치가 실행 중              | `running`         | resume 없음    | resume 없음    | ✅     |
| 끝나면 `finished` 한 번     | 시계 끝 도달      | 1회            | 1회            | ✅     |
| `finished`가 마지막 tick 앞 | 이벤트 순서       | finished, tick | finished, tick | ✅     |
| 일시정지, 초기화, 설정      | 실행 중에 멈춤    | finished 없음  | finished 없음  | ✅     |
| 인수 테스트 끝남 → 소리     | `finished` 이벤트 | 오실레이터 3   | 오실레이터 3   | ✅     |
| 언마운트 시 구독 해제       | unmount           | 해제 2회       | 해제 2회       | ✅     |
| 프런트엔드 커버리지         | `make check`      | 100%           | 100%           | ✅     |

## Error Log

| Timestamp  | Error                             | Attempt | Resolution                             |
| ---------- | --------------------------------- | ------- | -------------------------------------- |
| 2026-12-17 | 알림마다 `AudioContext` 새로 생성 | 1       | 모듈 변수 하나를 재사용                |
| 2026-12-17 | 일시정지해도 종료 알림이 울림     | 1       | `Timer`가 만료를 기록하고 한 번만 꺼냄 |

## 5-Question Reboot Check

작업 재개 시 이 질문들로 컨텍스트 복구:

| Question               | Answer                                   |
| ---------------------- | ---------------------------------------- |
| 1. 현재 어느 단계인가? | 모든 Phase 완료                          |
| 2. 다음에 할 일은?     | 없음                                     |
| 3. 목표는?             | 매번 한 번씩 안정적으로 울리는 종료 알림 |
| 4. 지금까지 배운 것?   | findings.md 참고                         |
| 5. 완료한 작업은?      | 위 Phase 1~3 내용 참고                   |
