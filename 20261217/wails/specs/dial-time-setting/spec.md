# Feature Specification: 다이얼 시간 설정

<!--
제품 요구사항을 정의하는 문서입니다.
PRD(Product Requirements Document) 수준으로 작성하며, 기술적인 세부사항은
포함하지 않습니다.
-->

## Overview

사용자가 다이얼에서 0분부터 60분까지 1분 단위로 시간을 정하는 기능이다.
마우스, 키보드, 스크린 리더로 조작할 수 있다.

## User Scenarios & Testing (mandatory)

### User Story 1: 마우스로 시간 정하기

- As: 타이머 사용자는
- I: 다이얼을 눌러 시간을 정할 수 있다
- So: 숫자를 입력하지 않고 빠르게 원하는 시간을 맞추기 위해

#### Acceptance Scenarios

Scenario 1: **다이얼을 누른다**

- Given: 다이얼이 0분일 때
- When: 3시, 6시, 9시 방향을 차례로 누르면
- Then: 15분, 30분, 45분이 차례로 설정된다

Scenario 2: **12시 방향에서 큰 값이었다**

- Given: 남은 시간이 59분일 때
- When: 12시 방향을 누르면
- Then: 60분이 설정된다

Scenario 3: **12시 방향에서 작은 값이었다**

- Given: 남은 시간이 1분일 때
- When: 12시 방향을 누르면
- Then: 0분이 설정된다

Scenario 4: **드래그한다**

- Given: 다이얼을 누른 상태일 때
- When: 포인터를 움직이면
- Then: 움직임을 따라 시간이 바뀐다

Scenario 5: **누르지 않고 움직인다**

- Given: 다이얼을 누르지 않았을 때
- When: 포인터를 움직이면
- Then: 시간이 바뀌지 않는다

### User Story 2: 키보드로 시간 정하기

- As: 키보드 사용자는
- I: 방향키로 시간을 정할 수 있다
- So: 마우스 없이도 타이머를 쓰기 위해

#### Acceptance Scenarios

Scenario 1: **방향키로 1분씩 바꾼다**

- Given: 다이얼에 포커스가 있고 10분일 때
- When: 오른쪽이나 위쪽 방향키를 누르면
- Then: 11분이 된다

Scenario 2: **줄인다**

- Given: 다이얼에 포커스가 있고 10분일 때
- When: 왼쪽이나 아래쪽 방향키를 누르면
- Then: 9분이 된다

Scenario 3: **처음과 끝으로 간다**

- Given: 다이얼에 포커스가 있을 때
- When: Home이나 End를 누르면
- Then: 각각 0분이나 60분이 된다

Scenario 4: **범위를 넘지 않는다**

- Given: 0분일 때
- When: 왼쪽 방향키를 누르면
- Then: 0분으로 유지된다

### User Story 3: 스크린 리더로 시간 정하기

- As: 스크린 리더 사용자는
- I: 다이얼의 현재 분을 들을 수 있다
- So: 화면을 보지 않고도 설정을 확인하기 위해

#### Acceptance Scenarios

Scenario 1: **현재 값을 알린다**

- Given: 90초가 설정되어 있을 때
- When: 다이얼에 포커스를 두면
- Then: "타이머 시간" 슬라이더로 0에서 60 사이의 2분이라고 읽힌다

## Functional Requirements (mandatory)

- FR-1: MUST 다이얼을 누른 방향의 분(0~60)을 초로 바꿔 설정한다
- FR-2: MUST 12시 방향은 이전 값이 30분보다 크면 60분, 아니면 0분으로 한다
- FR-3: MUST 드래그하는 동안에만 포인터 이동을 반영한다
- FR-4: MUST 방향키는 1분씩, Home은 0분, End는 60분으로 바꾼다
- FR-5: MUST 다이얼을 `slider` 역할과 현재 분으로 알린다
- FR-6: MUST 시간을 정하면 실행 중인 타이머를 멈춘다
- FR-7: MUST 설정한 값을 화면에 즉시 반영한다
- FR-8: SHOULD 시간 설정 중 다이얼의 눈금을 다시 그리지 않는다

## Constraints (mandatory)

- CON-1: MUST 설정 범위는 0초 이상 3600초 이하다
- CON-2: MUST 범위를 벗어난 값은 가장 가까운 끝으로 맞춘다
- CON-3: MUST 숫자가 아닌 값(NaN)은 0초로 처리한다
- CON-4: MUST 무한대는 범위의 끝으로 맞춘다
- CON-5: MUST 설정 로직은 Go 백엔드가 가진다

## Success Criteria (mandatory)

- SC-1: 다이얼 테스트가 모두 통과한다
- SC-2: 프런트엔드 커버리지가 100%다
- SC-3: Go `Set` 경계값 테스트(NaN, 양과 음의 무한대, 범위 밖)가 통과한다
