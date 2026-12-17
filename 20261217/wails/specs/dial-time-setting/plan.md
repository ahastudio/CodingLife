# Implementation Plan: 다이얼 시간 설정

## Summary

`Dial` 컴포넌트가 포인터와 키보드 입력을 초 단위 값으로 바꿔 `onChange`로 올리고,
`App`이 백엔드 `Set`을 호출한다. 값을 범위 안으로 맞추는 책임은 Go `Timer.Set`이 진다.

## Requirements

1. 다이얼 위치를 0~3600초로 바꾼다 (12시 방향은 이전 값으로 판단한다)
2. 드래그와 방향키, Home, End를 지원한다
3. 슬라이더 역할과 현재 분을 알린다
4. 범위를 벗어난 값과 NaN을 안전하게 처리한다
5. 시간을 정하면 실행을 멈춘다

## Critical Files

### New Files

- `frontend/src/Dial.test.tsx`

### Modified Files

- `frontend/src/Dial.tsx`
- `frontend/src/App.tsx`
- `frontend/src/App.test.tsx`
- `app.go`
- `internal/timer/timer.go`
- `internal/timer/timer_test.go`

### Reference Files

- `frontend/src/wails.ts`

## Architecture

<!-- Outside-In 순서로 다이어그램을 표현합니다. -->

### User Flow

```text
사용자 → [다이얼 누르기 / 방향키] → Dial
                                     ↓
                       App (화면 즉시 갱신)
                                     ↓
                          backend.Set(초)
                                     ↓
                         Timer.Set (범위 보정)
```

### Event Flow

```text
1. Dial: onPointerDown / onPointerMove / onKeyDown
       ↓
2. secondsAt() / keyTarget() → 초
       ↓
3. App: setState({ remaining, running: false })
       ↓
4. window.go.main.App.Set(초)
       ↓
5. App.Set → Service.Set → Timer.Set
```

### Domain Model

```text
Timer
├── Set(seconds)  ← NaN은 0, 범위는 0~3600으로 보정
└── running = false  ← 설정하면 멈춘다
```

## Implementation Steps

<!-- Outside-In TDD 방식으로 구현 단계를 작성합니다. -->

### Step 1: UI Layer - App 인수 테스트

**Red:** `frontend/src/App.test.tsx`

```tsx
// 다이얼 3시 방향을 누르면 Set(900)이 호출되고 15:00이 보인다
```

**Green:** `frontend/src/App.tsx`

```tsx
// Dial의 onChange에서 setState와 backend.Set을 호출한다
```

**Refactoring:** `void`로 Promise를 명시하고 핸들러를 분리한다

### Step 2: UI Layer - Dial

**Red:** `frontend/src/Dial.test.tsx`

```tsx
// 3/6/9시, 12시 직전과 직후, 드래그, 키보드, ARIA 속성
```

**Green:** `frontend/src/Dial.tsx`

```tsx
// secondsAt(), keyTarget(), clamp(), role="slider"
```

**Refactoring:** 눈금을 모듈 상수 `marks`로 분리하고 `minute`을 한 번만 계산한다

### Step 3: Application Layer - App.Set

**Red:** `app_test.go`

```go
// App.Set이 Timer에 위임되고 State에 반영된다
```

**Green:** `app.go`

```go
// func (a *App) Set(seconds float64) { a.service.Set(seconds) }
```

**Refactoring:** 필요 없음

### Step 4: Domain Layer - Timer.Set

**Red:** `internal/timer/timer_test.go`

```go
// NaN → 0, +Inf → 3600, -Inf → 0, 범위 밖 → 끝값
```

**Green:** `internal/timer/timer.go`

```go
// math.IsNaN이면 0, 이후 min(max(seconds, 0), maxSeconds)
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
go test -race -ldflags "-linkmode=external" . ./internal/...
```

### Acceptance Test

- `frontend/src/App.test.tsx`: 다이얼을 누르면 `Set`이 호출되고 화면에 반영된다
- `frontend/src/Dial.test.tsx`: 마우스, 드래그, 키보드, ARIA 속성

## Considerations

### 기존 코드 재사용

시간 보정은 `Timer.Set` 한 곳에서만 한다.
프런트엔드는 화면에 즉시 보이도록 같은 범위를 따르지만 보정의 기준은 백엔드다.

### 호환성

`window.go.main.App.Set`은 프런트엔드가 의존하는 이름이므로 바꾸지 않는다.
