# Findings & Decisions

> **기술적 발견, 중요한 결정이 있을 때마다 이 파일을 즉시 업데이트하세요.**

## Requirements

- 실행 중이던 타이머가 끝나면 알림음이 한 번 울린다
- 몇 번을 반복해도 매번 울린다
- 소리 장치가 정지 상태여도 울린다

## Research Findings

### 코드베이스 구조

- `internal/timer/service.go`: 종료 이벤트 발행(`publish`)
- `frontend/src/wails.ts`: `onFinished` 구독
- `frontend/src/beep.ts`: 소리 재생
- `frontend/src/App.tsx`: 구독과 해제

### 기존 패턴

- 종료는 시계가 0에 도달한 순간이며 `Timer`가 `expired`로 기록한다. 실행 상태가 바뀐 것만으로는 판단하지 않는다
- 소리는 Web Audio 오실레이터를 `currentTime` 기준으로 예약한다

## Resources

### 문서

- [AudioContext (MDN)](https://developer.mozilla.org/en-US/docs/Web/API/AudioContext)
- [Autoplay guide for media and Web Audio APIs (MDN)](https://developer.mozilla.org/en-US/docs/Web/Media/Guides/Autoplay)

### 코드 참조

- 종료 판단: `internal/timer/timer.go`의 `settle`과 `takeExpired`
- 종료 이벤트 발행: `internal/timer/service.go`의 `publish`
- 장치 재사용: `frontend/src/beep.ts`의 `audioContext`

## Technical Decisions

| Decision                                            | Rationale                                                                       |
| --------------------------------------------------- | ------------------------------------------------------------------------------- |
| 종료 이벤트를 Go가 보낸다                           | 남은 시간을 계산하는 쪽이 끝난 순간을 가장 정확히 안다                          |
| 종료는 `Timer`가 기록하고 `Service`가 꺼내 쓴다     | 실행 상태의 변화만으로는 사용자가 멈춘 경우와 시계가 끝난 경우를 구별할 수 없다 |
| `AudioContext`를 모듈 안에서 하나만 만든다          | 알림마다 새로 만들면 닫히지 않은 장치가 쌓이고 브라우저가 개수를 제한한다       |
| 정지된 장치는 `resume()`으로 깨운다                 | 자동 재생 정책 때문에 장치가 `suspended`로 시작할 수 있다                       |
| 상수와 작은 함수(`wakeUp`, `scheduleBeep`)로 나눈다 | 숫자 880, 0.15, 0.3이 의미 있는 이름을 갖고 함수가 한 가지만 한다               |
| 테스트마다 `vi.resetModules()`로 모듈을 새로 읽는다 | 모듈 안의 공유 장치가 테스트 사이에 새지 않는다                                 |

## Issues Encountered

### 1. 알림마다 `AudioContext`를 새로 만들고 닫지 않음

**문제**:

`beep()`를 부를 때마다 `new AudioContext()`를 만들고 닫지 않았다.
여러 번 울리면 장치가 쌓인다.

**원인**:

장치를 만드는 위치가 함수 안이었다.

**해결**:

재사용과 재개 테스트를 먼저 쓰고(RED, 두 건 실패) 모듈 변수에 하나만 두는 구현으로 바꿨다.

**결과**:

테스트 4건이 통과한다.

### 2. 실행 중에 일시정지하거나 초기화하면 종료 알림이 울림

**문제**:

실행 중에 일시정지나 초기화를 해도 `finished` 이벤트가 나가
멈췄는데 알림음이 울렸다.

**원인**:

`publish`가 "이전에 실행 중이었고 지금은 아니다"만 보고 종료로 판단했다.
이 조건은 사용자가 멈춘 경우와 시계가 끝난 경우에 모두 참이다.

**해결**:

스펙 FR-2를 테스트(`TestPublishDoesNotEmitFinishedWhenPaused`)로 옮겨 RED를 확인했다.
`Timer`가 시계가 끝에 도달한 경우에만 `expired`를 기록하고
`takeExpired()`로 한 번만 꺼내게 바꿨다.
일시정지, 초기화, 시간 설정은 만료가 아니다.

**결과**:

`go test -race` 통과, `internal/timer` 커버리지 100%.

## Learnings

### 상태의 변화만으로는 원인을 알 수 없다 (2026-12-17)

"실행 중 → 멈춤"은 사용자가 멈춘 것인지 시계가 끝난 것인지 알려 주지 않는다.
원인이 중요하면 원인을 아는 쪽이 기록해야 한다.
