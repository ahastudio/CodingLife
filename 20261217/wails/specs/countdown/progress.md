# Progress Log

> **각 단계를 완료하거나 문제가 발생하면 업데이트하세요.**

## Session 2026-12-17

### Phase 1: Requirements & Discovery ✅

**작업 내역**:

1. `Timer`, `Service`, `App.tsx`의 동작을 읽고 요구사항을 정리했다
2. 바인딩 경로 불일치를 발견했다

**생성/수정 파일**:

- `specs/countdown/spec.md` (새로 생성)

### Phase 2: Planning & Structure ✅

**작업 내역**:

1. 바깥(App 인수 테스트)에서 안쪽(`Timer`)으로 가는 단계를 계획했다

**생성/수정 파일**:

- `specs/countdown/plan.md` (새로 생성)

### Phase 3: Implementation ✅

**작업 내역**:

1. 바인딩과 노출 메서드 테스트를 먼저 쓰고(RED) `main` 패키지의 `App`을 구현했다
2. `main()`을 `runApp(wails.Run)`으로 줄여 조립을 테스트 가능하게 했다
3. 변화 감지 테스트 세 개를 먼저 쓰고(RED) `publish`가 변화 시에만 보내게 했다
4. 종료 판단을 `Timer`의 만료 기록으로 옮겼다(자세한 내용은 `specs/finish-alert/` 참고)

**생성/수정 파일**:

- `app.go` (새로 생성)
- `app_test.go` (새로 생성)
- `main.go` (수정)
- `internal/timer/service.go` (수정)
- `internal/timer/service_test.go` (수정)

### Phase 4: Testing ✅

**작업 내역**:

1. `make check`가 통과했다
2. 인수 테스트는 `frontend/src/App.test.tsx`로 자동화했다

## Test Results

> **테스트를 실행할 때마다 해당 행을 갱신하세요. (이력 누적 ❌, 종류별 최신 결과만 유지)**

| Test                      | Input            | Expected        | Actual          | Status |
| ------------------------- | ---------------- | --------------- | --------------- | ------ |
| 시작하면 줄어든다         | 시계 진행        | 남은 시간 감소  | 남은 시간 감소  | ✅     |
| 시간 없이 시작            | Start            | 실행 안 됨      | 실행 안 됨      | ✅     |
| 실행 중 재시작            | Start 두 번      | 종료 시각 유지  | 종료 시각 유지  | ✅     |
| 일시정지                  | 20초 경과 후     | 40초 유지       | 40초 유지       | ✅     |
| 끝나면 0에서 멈춤         | 시간 초과        | 0, 정지         | 0, 정지         | ✅     |
| 초기화                    | Reset            | 0               | 0               | ✅     |
| 멈춘 상태에서 갱신 생략   | publish 5회      | tick 1회        | tick 1회        | ✅     |
| 실행 중 갱신              | publish 3회      | tick 3회        | tick 3회        | ✅     |
| 바인딩 타입과 노출 메서드 | `runApp`         | `*main.App`     | `*main.App`     | ✅     |
| 인수 테스트(App.test.tsx) | 시작과 tick      | 15:00, 일시정지 | 15:00, 일시정지 | ✅     |
| `go test -race` 커버리지  | `internal/timer` | 100%            | 100%            | ✅     |

## Error Log

| Timestamp  | Error                               | Attempt | Resolution                       |
| ---------- | ----------------------------------- | ------- | -------------------------------- |
| 2026-12-17 | 바인딩 경로 불일치(`timer.Service`) | 1       | `main.App`을 만들어 바인딩       |
| 2026-12-17 | 멈춘 상태에서도 `tick`이 계속 나감  | 1       | 마지막 상태와 비교해 변화 시에만 |

## 5-Question Reboot Check

작업 재개 시 이 질문들로 컨텍스트 복구:

| Question               | Answer                                  |
| ---------------------- | --------------------------------------- |
| 1. 현재 어느 단계인가? | 모든 Phase 완료                         |
| 2. 다음에 할 일은?     | 없음                                    |
| 3. 목표는?             | 시계 기준 카운트다운과 변화 시에만 갱신 |
| 4. 지금까지 배운 것?   | findings.md 참고                        |
| 5. 완료한 작업은?      | 위 Phase 1~3 내용 참고                  |
