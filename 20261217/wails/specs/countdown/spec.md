# Feature Specification: 카운트다운

<!--
제품 요구사항을 정의하는 문서입니다.
PRD(Product Requirements Document) 수준으로 작성하며, 기술적인 세부사항은
포함하지 않습니다.
-->

## Overview

정해 둔 시간을 시작하고 멈추고 되돌리며,
남은 시간을 부채꼴과 `mm:ss`로 보여 주는 기능이다.

## User Scenarios & Testing (mandatory)

### User Story 1: 시작하고 일시정지하기

- As: 타이머 사용자는
- I: 정해 둔 시간을 시작하고 중간에 멈출 수 있다
- So: 작업 흐름에 맞춰 시간을 재기 위해

#### Acceptance Scenarios

Scenario 1: **시작하면 줄어든다**

- Given: 15분이 설정되어 있을 때
- When: 시작 버튼을 누르면
- Then: 남은 시간이 줄어들고 버튼이 일시정지로 바뀐다

Scenario 2: **일시정지하면 멈춘다**

- Given: 60초 중 20초가 흘러 40초가 남은 실행 중일 때
- When: 일시정지 버튼을 누르면
- Then: 40초가 유지되고 실행 상태가 아니다

Scenario 3: **시간이 없으면 시작되지 않는다**

- Given: 남은 시간이 0일 때
- When: 시작 버튼을 누르면
- Then: 실행 상태가 되지 않는다

### User Story 2: 초기화하기

- As: 타이머 사용자는
- I: 타이머를 처음 상태로 되돌릴 수 있다
- So: 새로 시간을 정하기 위해

#### Acceptance Scenarios

Scenario 1: **초기화하면 0이 된다**

- Given: 남은 시간이 있을 때
- When: 초기화 버튼을 누르면
- Then: 남은 시간이 0이 되고 멈춘다

### User Story 3: 남은 시간 보기

- As: 타이머 사용자는
- I: 남은 시간을 한눈에 볼 수 있다
- So: 얼마나 남았는지 판단하기 위해

#### Acceptance Scenarios

Scenario 1: **초는 올림으로 보여 준다**

- Given: 남은 시간이 899.2초일 때
- When: 화면을 보면
- Then: `15:00`이 보인다

Scenario 2: **끝나면 0에서 멈춘다**

- Given: 실행 중일 때
- When: 남은 시간이 0이 되면
- Then: 실행 상태가 해제되고 남은 시간은 0이다

Scenario 3: **멈춰 있으면 갱신하지 않는다**

- Given: 타이머가 멈춰 있고 상태가 바뀌지 않을 때
- When: 갱신 주기가 지나도
- Then: 화면 갱신 이벤트를 다시 보내지 않는다

## Functional Requirements (mandatory)

- FR-1: MUST 남은 시간이 있을 때만 시작한다
- FR-2: MUST 이미 실행 중이면 다시 시작해도 시각을 바꾸지 않는다
- FR-3: MUST 일시정지하면 그 시점의 남은 시간을 유지한다
- FR-4: MUST 초기화하면 남은 시간을 0으로 하고 멈춘다
- FR-5: MUST 남은 시간이 0이 되면 실행 상태를 해제한다
- FR-6: MUST 실행 중인 동안 남은 시간이 줄어든다
- FR-7: MUST 남은 시간을 부채꼴로 보여 준다
- FR-8: MUST 남은 시간을 `mm:ss`(초는 올림)로 보여 준다
- FR-9: MUST 실행 중이면 버튼을 일시정지로, 아니면 시작으로 보여 준다
- FR-10: MUST 상태가 바뀔 때만 화면 갱신 이벤트를 보낸다

## Constraints (mandatory)

- CON-1: MUST 남은 시간은 시스템 시계를 기준으로 계산한다
- CON-2: MUST 타이머 로직은 Go 백엔드가 가진다
- CON-3: MUST 프런트엔드는 `window.go.main.App`으로 백엔드를 호출한다
- CON-4: MUST 화면 갱신 주기는 50ms다
- CON-5: MUST 여러 고루틴이 접근해도 안전하다(`go test -race` 통과)

## Success Criteria (mandatory)

- SC-1: Go `internal/timer` 커버리지가 100%다
- SC-2: `go test -race`가 통과한다
- SC-3: 프런트엔드 인수 테스트가 시작, 일시정지, 초기화를 확인한다
- SC-4: 멈춰 있을 때 `tick` 이벤트가 추가로 나가지 않는다
