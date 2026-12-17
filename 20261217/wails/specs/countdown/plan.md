# Implementation Plan: 카운트다운

## Summary

Go `Timer`가 시스템 시계로 남은 시간을 계산하고,
`Service`가 일정 주기로 상태를 살펴 변화가 있을 때만 `tick` 이벤트를 보낸다.
`App`이 이를 프런트엔드에 `window.go.main.App`으로 노출하고, `App.tsx`가 표시한다.

## Requirements

1. 시작, 일시정지, 초기화를 제공한다
2. 남은 시간을 시스템 시계로 계산한다
3. 끝나면 0에서 멈추고 실행 상태를 해제한다
4. 남은 시간을 부채꼴과 `mm:ss`로 표시한다
5. 상태가 바뀔 때만 이벤트를 보낸다

## Critical Files

### New Files

- `app.go`
- `app_test.go`

### Modified Files

- `main.go`
- `internal/timer/timer.go`
- `internal/timer/timer_test.go`
- `internal/timer/service.go`
- `internal/timer/service_test.go`
- `frontend/src/App.tsx`
- `frontend/src/App.test.tsx`
- `frontend/src/wails.ts`
- `frontend/src/wails.test.ts`

### Reference Files

- `frontend/src/Dial.tsx`

## Architecture

<!-- Outside-In 순서로 다이어그램을 표현합니다. -->

### User Flow

```text
사용자 → [시작 / 일시정지 / 초기화] → App.tsx
                                         ↓
                          window.go.main.App.Start/Pause/Reset
                                         ↓
                                   Timer (시계 기준)
                                         ↓
                    Service → "tick" 이벤트 → App.tsx → 화면
```

### Event Flow

```text
1. App.tsx: 버튼 클릭 → backend.Start()
       ↓
2. App.Start → Service(Timer).Start: endAt = now + remaining
       ↓
3. Service.Run: 50ms마다 publish
       ↓
4. Timer.State: settle()로 남은 시간 계산
       ↓
5. 이전 상태와 다르면 emit("tick", state)
       ↓
6. App.tsx: setState → 부채꼴과 mm:ss 갱신
```

### Domain Model

```text
Timer
├── remaining, endAt, running
├── Start()  ← remaining > 0 이고 멈춰 있을 때만
├── Pause()  ← settle 후 running = false
├── Reset()  ← Set(0)
├── settle() ← running이면 remaining = endAt - now, 0이면 running = false, expired = true
└── takeExpired()  ← 시계가 끝에 도달했을 때만 한 번 참

Service
└── publish()  ← 만료되면 finished, 마지막으로 보낸 상태와 다를 때만 tick
```

## Implementation Steps

<!-- Outside-In TDD 방식으로 구현 단계를 작성합니다. -->

### Step 1: UI Layer - App 인수 테스트

**Red:** `frontend/src/App.test.tsx`

```tsx
// 시작 → Start 호출, tick으로 15:00 유지, 일시정지 버튼 표시
// 일시정지와 초기화를 백엔드에 전달
```

**Green:** `frontend/src/App.tsx`

```tsx
// toggle(): running이면 Pause, 아니면 Start / 초기화 → Reset
// onTick(setState), format(): 초는 올림 mm:ss
```

**Refactoring:** Promise를 `void`로 명시하고 `onClick` 핸들러를 정리한다

### Step 2: Bridge Layer - wails.ts

**Red:** `frontend/src/wails.test.ts`

```ts
// backend.Start가 window.go.main.App.Start에 위임된다
// onTick과 onFinished가 EventsOn에 위임되고 해제 함수를 돌려준다
```

**Green:** `frontend/src/wails.ts`

```ts
// Proxy로 window.go.main.App을 호출, EventsOn 래핑
```

**Refactoring:** `type`을 `interface`로 바꾼다

### Step 3: Application Layer - App

**Red:** `app_test.go`

```go
// App이 Timer에 위임한다 / 시작 시 ctx와 함께 tick을 보낸다
// *App이 main.App으로 바인딩된다 / 프런트엔드가 쓰는 메서드만 노출한다
```

**Green:** `app.go`, `main.go`

```go
// App{service, ctx}, startup(ctx)에서 go service.Run(ctx)
```

**Refactoring:** `main()`은 `runApp(wails.Run)` 한 줄로 줄인다

### Step 4: Service Layer - 이벤트 발행

**Red:** `internal/timer/service_test.go`

```go
// 멈춰 있고 상태가 같으면 tick은 1번만
// 실행 중에는 바뀔 때마다 tick
// 멈춰 있어도 Set으로 상태가 바뀌면 tick
```

**Green:** `internal/timer/service.go`

```go
// last *TimerState를 두고 달라졌을 때만 emit
```

**Refactoring:** 필요 없음

### Step 5: Domain Layer - Timer

**Red:** `internal/timer/timer_test.go`

```go
// 시작하면 줄어든다 / 시간 없이 시작은 무시 / 일시정지는 고정
// 끝나면 0에서 멈춘다 / 초기화는 0
```

**Green:** `internal/timer/timer.go`

```go
// endAt = now + remaining, settle()
```

**Refactoring:** 필요 없음

## Verification

### Build

```bash
make check
```

### Test

```bash
go test -race -cover -ldflags "-linkmode=external" . ./internal/...
npm --prefix frontend run coverage
```

### Acceptance Test

- `frontend/src/App.test.tsx`: 시작, `tick` 반영, 일시정지, 초기화를 백엔드에 전달한다
- `internal/timer/service_test.go`: 시계를 흘려 카운트다운이 끝까지 동작한다 (`TestServiceCountdownAcceptance`)

## Considerations

### 기존 코드 재사용

`Service`는 `Timer`를 포함해 `Timer`의 메서드를 그대로 쓰고,
`App`은 프런트엔드에 필요한 메서드만 골라 노출한다.

### 호환성

Wails는 바인딩 경로를 타입의 패키지와 이름으로 만든다.
프런트엔드가 `window.go.main.App`을 쓰므로 바인딩 대상은 `main` 패키지의 `App`이어야 한다.
