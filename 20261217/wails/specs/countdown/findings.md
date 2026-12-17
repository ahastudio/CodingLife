# Findings & Decisions

> **기술적 발견, 중요한 결정이 있을 때마다 이 파일을 즉시 업데이트하세요.**

## Requirements

- 시작, 일시정지, 초기화를 제공한다
- 남은 시간은 시스템 시계로 계산한다
- 끝나면 0에서 멈추고 실행 상태를 해제한다
- 상태가 바뀔 때만 화면 갱신 이벤트를 보낸다

## Research Findings

### 코드베이스 구조

- `internal/timer/timer.go`: 시간 계산(`Timer`)
- `internal/timer/service.go`: 주기적 발행(`Service`)
- `app.go`: 프런트엔드에 노출되는 `App`
- `frontend/src/App.tsx`: 화면과 버튼

### 기존 패턴

- 남은 시간은 `endAt - now`로 계산하고 `State()`와 `Pause()` 때 `settle()`로 확정한다
- 시계를 `func() time.Time`으로 주입해 테스트에서 가짜 시계로 시간을 흘린다

## Resources

### 코드 참조

- 바인딩 이름 생성: Wails v2.3.1 `internal/binding/reflect.go`의 `baseName`
- 변경 감지: `internal/timer/service.go`의 `publish`

## Technical Decisions

| Decision                                              | Rationale                                                           |
| ----------------------------------------------------- | ------------------------------------------------------------------- |
| 남은 시간을 틱 횟수가 아니라 시스템 시계로 계산한다   | 화면 갱신이 늦어도 실제 흐른 시간과 어긋나지 않는다                 |
| `main` 패키지에 `App`을 두고 이것을 바인딩한다        | Wails가 `패키지.타입`으로 경로를 만들어 `window.go.main.App`이 된다 |
| `App`은 필요한 메서드만 골라 노출한다                 | 바인딩은 공개 메서드를 모두 노출하므로 `startup`과 `Run`을 숨긴다   |
| `Service`가 마지막으로 보낸 상태를 기억해 변화 시에만 | 멈춰 있을 때 초당 20건씩 나가던 이벤트가 사라진다                   |
| `main()`은 `runApp(wails.Run)` 한 줄로 둔다           | 나머지 조립을 테스트할 수 있고 `wails.Run`만 테스트에서 제외된다    |

## Issues Encountered

### 1. 프런트엔드가 존재하지 않는 바인딩 경로를 호출

**문제**:

프런트엔드는 `window.go.main.App`을 호출하는데,
바인딩된 것은 `timer.Service`였다.
프런트엔드 테스트가 `window.go`를 가짜로 채워서 이 불일치를 잡지 못했다.

**원인**:

Wails는 바인딩 경로를 `reflect`의 타입 문자열(`*timer.Service`)에서 만든다.
따라서 실제 경로는 `window.go.timer.Service`다.

**해결**:

`main` 패키지에 `App`을 만들고 그것을 바인딩했다.
바인딩된 타입과 노출 메서드를 확인하는 테스트(`TestBindsAppAsMainApp`,
`TestBoundMethodsMatchFrontend`)를 추가했다.

**결과**:

경로가 `window.go.main.App`과 일치한다.

### 2. 멈춰 있어도 50ms마다 이벤트가 나감

**문제**:

상태가 바뀌지 않아도 `tick`이 초당 20건씩 계속 나갔다.

**원인**:

`publish`가 상태 비교 없이 매번 `emit`했다.

**해결**:

변화 감지 테스트 세 개로 RED를 만든 뒤 `last` 상태와 비교하도록 바꿨다.

**결과**:

멈춰 있으면 처음 한 번만 나가고, 실행 중에는 바뀔 때마다 나간다.

## Learnings

### 가짜로 채운 경계는 계약을 검증하지 못한다 (2026-12-17)

프런트엔드 테스트가 `window.go`를 가짜로 채우면 이름이 틀려도 통과한다.
실제 경계의 이름과 노출 범위는 그 경계를 만드는 쪽(Go)에서 따로 테스트한다.
