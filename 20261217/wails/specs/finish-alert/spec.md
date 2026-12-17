# Feature Specification: 종료 알림

<!--
제품 요구사항을 정의하는 문서입니다.
PRD(Product Requirements Document) 수준으로 작성하며, 기술적인 세부사항은
포함하지 않습니다.
-->

## Overview

실행 중이던 타이머가 끝나면 삑 소리를 세 번 내어 알려 주는 기능이다.

## User Scenarios & Testing (mandatory)

### User Story 1: 끝나면 소리로 알림 받기

- As: 타이머 사용자는
- I: 시간이 끝나면 소리로 알림을 받을 수 있다
- So: 화면을 보고 있지 않아도 끝난 것을 알기 위해

#### Acceptance Scenarios

Scenario 1: **끝나면 소리가 난다**

- Given: 타이머가 실행 중일 때
- When: 남은 시간이 0이 되면
- Then: 삑 소리가 세 번 난다

Scenario 2: **한 번만 알린다**

- Given: 실행 중이던 타이머가 끝났을 때
- When: 끝난 뒤 갱신 주기가 계속 지나도
- Then: 알림은 한 번만 간다

Scenario 3: **멈춘 경우에는 울리지 않는다**

- Given: 타이머가 실행 중일 때
- When: 일시정지나 초기화를 하면
- Then: 소리가 나지 않는다

### User Story 2: 반복해서 알림 받기

- As: 타이머 사용자는
- I: 여러 번 타이머를 돌려도 매번 알림을 받을 수 있다
- So: 알림이 한 번 나온 뒤에도 믿고 쓰기 위해

#### Acceptance Scenarios

Scenario 1: **여러 번 울린다**

- Given: 이전에 알림이 울렸을 때
- When: 다시 시작해 끝나면
- Then: 새 소리 장치를 만들지 않고 같은 장치로 다시 울린다

Scenario 2: **소리 장치가 정지되어 있다**

- Given: 소리 장치가 정지(`suspended`) 상태일 때
- When: 알림이 울려야 하면
- Then: 장치를 재개한 뒤 소리를 낸다

Scenario 3: **소리 장치가 이미 실행 중이다**

- Given: 소리 장치가 실행 중일 때
- When: 알림이 울려야 하면
- Then: 재개하지 않고 바로 소리를 낸다

### User Story 3: 화면을 닫을 때 정리하기

- As: 앱은
- I: 화면이 사라질 때 이벤트 구독을 해제한다
- So: 사라진 화면이 알림에 반응하지 않게 하기 위해

#### Acceptance Scenarios

Scenario 1: **구독을 해제한다**

- Given: 화면이 떠 있을 때
- When: 화면이 사라지면
- Then: 갱신 이벤트와 종료 이벤트의 구독이 모두 해제된다

## Functional Requirements (mandatory)

- FR-1: MUST 실행 중이던 타이머가 0이 되면 종료 이벤트를 한 번 보낸다
- FR-2: MUST 일시정지, 초기화, 시간 설정으로 멈춘 경우 종료 이벤트를 보내지 않는다
- FR-3: MUST 종료 이벤트를 받으면 880Hz 삑 소리를 세 번 낸다
- FR-4: MUST 삑 소리는 0, 0.3, 0.6초에 시작해 0.15초 동안 낸다
- FR-5: MUST 소리 장치를 하나만 만들어 재사용한다
- FR-6: MUST 소리 장치가 정지 상태이면 재개한 뒤 소리를 낸다
- FR-7: MUST 화면이 사라질 때 이벤트 구독을 해제한다
- FR-8: MUST 종료 이벤트는 마지막 갱신 이벤트보다 먼저 보낸다

## Constraints (mandatory)

- CON-1: MUST 종료 판단은 Go 백엔드가 한다
- CON-2: MUST 소리는 프런트엔드가 낸다(Web Audio)
- CON-3: MUST 종료 이벤트 이름은 `finished`다
- CON-4: MUST 소리 장치를 알림마다 새로 만들지 않는다

## Success Criteria (mandatory)

- SC-1: 종료 이벤트가 한 번만 나가는 테스트가 통과한다
- SC-2: `beep` 테스트(세 번 예약, 장치 재사용, `suspended`일 때 재개)가 통과한다
- SC-3: 인수 테스트에서 끝나면 소리 세 번이 예약된다
- SC-4: 프런트엔드 커버리지가 100%다
