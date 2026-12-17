# Implementation Plan: 종료 알림

## Summary

`Timer`가 시계가 끝에 도달해 만료된 사실을 기록하고, `Service`가 그것을 한 번 꺼내 `finished` 이벤트를 보내고,
`App.tsx`가 이를 받아 `beep()`를 부른다.
`beep()`는 하나의 `AudioContext`를 재사용하고, 정지 상태이면 재개한 뒤 소리를 예약한다.

## Requirements

1. 실행 중이던 타이머가 0이 되면 종료 이벤트를 한 번 보낸다
2. 종료 이벤트를 받으면 삑 소리를 세 번 낸다
3. 소리 장치를 하나만 만들어 재사용한다
4. 정지된 장치는 재개한다
5. 화면이 사라질 때 구독을 해제한다

## Critical Files

### New Files

- `frontend/src/beep.test.ts`

### Modified Files

- `frontend/src/beep.ts`
- `frontend/src/App.tsx`
- `frontend/src/App.test.tsx`
- `frontend/src/wails.ts`
- `internal/timer/service.go`
- `internal/timer/service_test.go`
- `internal/timer/timer.go`
- `internal/timer/timer_test.go`
- `frontend/src/test-setup.ts`

### Reference Files

- `app.go`

## Architecture

<!-- Outside-In 순서로 다이어그램을 표현합니다. -->

### User Flow

```text
타이머가 0이 됨
      ↓
Service: "finished" 이벤트
      ↓
App.tsx: beep()
      ↓
사용자: 삑 소리 × 3
```

### Event Flow

```text
1. Service.publish: Timer.takeExpired() (시계가 끝에 도달했을 때만 참, 한 번만)
       ↓
2. emit("finished") → emit("tick", state) 순서
       ↓
3. wails.ts: onFinished(callback)
       ↓
4. App.tsx: onFinished(beep)
       ↓
5. beep(): audioContext() → wakeUp() → scheduleBeep × 3
```

### Domain Model

```text
Timer
├── expired  ← 시계가 0에 도달하면 참, takeExpired()가 꺼내며 지운다
└── takeExpired()  ← 일시정지, 초기화, 시간 설정은 만료가 아니다

beep.ts
├── BEEP_FREQUENCY_HZ = 880
├── BEEP_DURATION_SEC = 0.15
├── BEEP_OFFSETS_SEC = [0, 0.3, 0.6]
├── audioContext()   ← 하나만 만들어 재사용
├── wakeUp(ctx)      ← suspended이면 resume
└── scheduleBeep()   ← 오실레이터 한 번 예약
```

## Implementation Steps

<!-- Outside-In TDD 방식으로 구현 단계를 작성합니다. -->

### Step 1: UI Layer - App 인수 테스트

**Red:** `frontend/src/App.test.tsx`

```tsx
// tick이 0이 되고 finished가 오면 오실레이터 3개가 만들어진다
// 언마운트하면 구독 해제가 두 번 호출된다
```

**Green:** `frontend/src/App.tsx`

```tsx
// useEffect에서 onFinished(beep) 구독, 정리 함수에서 해제
```

**Refactoring:** `act` 호출을 블록으로 정리한다

### Step 2: Sound Layer - beep

**Red:** `frontend/src/beep.test.ts`

```ts
// 처음 호출하면 오실레이터 세 개
// 두 번 호출해도 AudioContext는 하나
// suspended이면 resume을 한 번 부른다
// running이면 resume을 부르지 않는다
```

**Green:** `frontend/src/beep.ts`

```ts
// sharedContext ??= new AudioContext(); wakeUp(); scheduleBeep × 3
```

**Refactoring:** 상수와 함수 이름으로 의도를 드러낸다(`wakeUp`, `scheduleBeep`)

### Step 3: Bridge Layer - wails.ts

**Red:** `frontend/src/wails.test.ts`

```ts
// onFinished가 EventsOn('finished')에 위임되고 해제 함수를 돌려준다
```

**Green:** `frontend/src/wails.ts`

```ts
// export const onFinished = (callback) => window.runtime.EventsOn('finished', callback)
```

**Refactoring:** 필요 없음

### Step 4: Service Layer - 종료 이벤트

**Red:** `internal/timer/service_test.go`

```go
// 끝나면 finished가 정확히 한 번 나가고 마지막 tick보다 먼저 나간다
// 일시정지로 멈추면 finished가 나가지 않는다
```

**Green:** `internal/timer/service.go`

```go
// takeExpired()가 참일 때만 emit("finished")
```

**Refactoring:** `publish`에서 `wasRunning` 인자를 없앤다

### Step 5: Domain Layer - Timer 만료

**Red:** `internal/timer/timer_test.go`

```go
// 시계가 끝에 도달하면 만료가 한 번만 보고된다
// 일시정지, 초기화, 시간 설정은 만료가 아니다 / 끝나기 전에는 보고되지 않는다
```

**Green:** `internal/timer/timer.go`

```go
// settle()이 expired를 기록하고 takeExpired()가 꺼내며 지운다
```

**Refactoring:** 필요 없음

## Verification

### Build

```bash
make check
```

### Test

```bash
npm --prefix frontend run coverage
go test -race -cover -ldflags "-linkmode=external" ./internal/...
```

### Acceptance Test

- `frontend/src/App.test.tsx`: `finished` 이벤트가 오면 소리 세 번이 예약된다
- `internal/timer/service_test.go`: 끝나면 `finished`가 한 번 나간다

## Considerations

### 기존 코드 재사용

종료 판단은 남은 시간을 계산하는 `Timer`의 `settle()`에서 한다.
`Service`는 판단하지 않고 `takeExpired()`의 결과만 전달한다.

### 호환성

브라우저는 사용자 조작 없이 소리를 내는 것을 막을 수 있어 장치가 `suspended`일 수 있다.
그래서 알림 전에 재개를 시도한다.
