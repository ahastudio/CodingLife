# Advent of Code 2026 - Day 11: Sprawling Warehouse

<https://adventofcode.com/2026/day/11>

## 문제 분석

### 입력

- 한 줄에 명령 하나다(178줄).
  `acc = acc + X`, `acc = X - acc` 두 가지이고, 뒤에 `if acc < Y` 또는
  `if acc > Y` 조건이 붙을 수 있다.
- 예시(`example.txt`)는 페이지 원문을 받지 못해 직접 만든 4줄짜리
  프로그램이다. 아이템 2026의 결과 36은 손으로 계산했다.
  공식 예시(12줄, 결과 3545)는 확인하지 못했다.

### Part 1

누산기가 아이템 번호 2026에서 시작해 명령을 위에서 아래로 실행한다.
조건이 참일 때만 명령을 실행하고, 끝난 뒤의 값이 위치 ID다.

### Part 2

위치 ID를 받아 아이템 번호를 돌려주는 프로그램이다.
위치 ID는 음수도 가능한 정수이고, 아이템 2026이 나오는 위치 ID의 개수를
구한다. 페이지의 예시는 40개이나 원문 프로그램을 받지 못해 확인하지
못했다. 직접 만든 예시는 2개이고, 브루트포스로 확인했다.

### 접근

- `parse`가 정규식으로 명령을 `[종류, 피연산자, 적용 구간(Range)]`로 바꾼다.
- Part 2: 명령은 모두 기울기 ±1인 일대일 함수라서 거꾸로 실행한다.
  값의 집합을 반열린 구간 `[시작, 끝)`의 경계를 정렬해 이어 붙인
  평평한 배열로 들고(`inputs_for`), 명령마다 역상을 구한다(`pull_back`).
  조건 구간의 상(`transform`)으로 자른(`clip`) 부분만 역함수로 옮기고,
  나머지는 그대로 두며, 맞닿은 경계는 이음매에서만 합친다(`join`, `glue`).
  마지막에 구간 길이를 더한다(`covered`).
- `run_program`이 `reduce`로 명령을 차례로 적용하고,
  `step`과 `apply`가 명령 하나를 처리한다.

### 효율

`ruby solve.rb input.txt`는 Part 1은 약 0.04초이고, Part 2까지 합쳐 약 0.1초다.
구간이 최대 약 13만 개(경계 약 27만 개)라 명령마다 전체를 훑으면 비싸다.
기록한 시도는 다음과 같다.

- 구간을 합치지 않음: 조각이 폭발해 2분 넘게 끝나지 않았다.
- 쌍 배열로 합치기 + 정렬: 약 0.8초.
- 이미 정렬되어 있음을 이용해 정렬 제거: 약 0.4초.
- 평평한 경계 배열, 이진 탐색 자르기, 이음매만 합치기: 약 0.1초.
  Part 2 계산 자체는 약 0.045초이고, 나머지는 Ruby 시작 시간(약 0.04초)이다.

## 풀이

Ruby, 바깥에서 안으로 TDD:

1. `acceptance_test.rb`: CLI 출력.
2. `solve_test.rb`:
   `part1`, `part2`, `covered`, `parse`, `instruction`, `region_from`,
   `run_program`, `step`, `apply`, `inputs_for`, `pull_back`, `before`,
   `after`, `move_back`, `transform`, `inverse`, `clip`,
   `count_through`, `count_below`, `join`, `glue`.

```sh
ruby acceptance_test.rb
ruby solve_test.rb
ruby solve.rb input.txt
```

`input.txt`는 Ashal의 계정에서 받은 것이며 계정마다 다르다.
