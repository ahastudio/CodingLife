# Advent of Code 2026 - Day 8: Word Pass

<https://adventofcode.com/2026/day/8>

## 문제 분석

### 입력

- 씨앗 문자열(`Seed`), 비밀번호 시작 위치(`Password start`), 비밀번호
  길이(`Password length`)가 한 줄씩 주어진다.
- 내 입력은 씨앗 8글자, 시작 위치 1506, 길이 16이다.

### Part 1

씨앗 문자열 뒤에 글자를 단계별로 덧붙인다.
`N`단계에서는 현재 문자열의 `N`번째 글자부터 `N`글자를 뒤집어 끝에 붙인다.
문자열에서 시작 위치(1부터 센다)부터 길이만큼이 비밀번호다.

예시: 씨앗 `abcde`, 시작 위치 60, 길이 8이면 비밀번호는 `dceacbed`다.
1단계는 `a`, 2단계는 `cb`, 3단계는 `edc`를 붙인다.

### Part 2

시작 위치에 `100000000000000`(10^14)을 더한다.
예시는 시작 위치가 `100000000000060`이 되고 비밀번호는 `edebcaac`다.

### 접근

10^14 길이의 문자열은 만들 수 없으므로, 문자열을 만들지 않고 `p`번째 글자가
어디서 왔는지 거꾸로 따라간다.

- `N`단계 뒤 길이는 `씨앗 길이 + N(N+1)/2`다.
  `p`번째 글자를 쓴 단계는 제곱근으로 바로 구한다(`step_number`).
- `N`단계에서 붙은 블록의 `j`번째 글자는 이전 문자열의 `2N - j`번째 글자의
  복사본이다(`source_position`).
- 원본 위치는 항상 앞쪽이고 크게 줄어든다.
  10^14가 약 3 × 10^7, 8 × 10^3, 10^2 순으로 줄어 몇 번 만에 씨앗 안에
  닿는다(`letter_at`).
- 비밀번호는 시작 위치부터 길이만큼 글자를 하나씩 구해 잇는다(`password`).
  Part 1은 시작 위치 그대로, Part 2는 `START_OFFSET`을 더해 같은 함수를
  쓴다(`part1`, `part2`).

### 효율

글자 하나를 구하는 데 걸리는 단계는 몇 번뿐이라 문자열의 길이와 상관없다.
프로그램 전체 실행은 0.05초 안이다.
Part 1의 값은 문자열을 실제로 키우는 처음 방식(약 55단계)의 결과와
같았다.

## 풀이 (Ruby)

Outside-in TDD로 바깥 경계부터 안쪽으로 진행한다.
각 단계에서 테스트를 먼저 쓰고 실패(red)를 확인한 뒤 구현한다.

1. 인수 테스트(`acceptance_test.rb`):
   `ruby solve.rb example.txt`가 Part 1 `dceacbed`, Part 2 `edebcaac`를 한 줄씩
   출력한다.
2. 단위 테스트(`solve_test.rb`), 바깥쪽부터:
   `part1`은 예시의 `dceacbed`, `part2`는 `edebcaac`, `password`는 시작
   위치부터 글자 모으기를 다룬다.
3. 단위 테스트(`solve_test.rb`), 안쪽:
   `letter_at`은 한 위치의 글자 찾기, `source_position`은 복사 원본 위치,
   `step_number`는 그 글자를 쓴 단계, `parse`는 입력 읽기를 다룬다.

설계 원칙: 주석 없이 이름으로 의도를 드러내고, 메서드 본문은 3줄 이하로
유지하며, 인자를 바꾸지 않는 순수 함수로 구성했다.
메서드는 호출하는 쪽을 먼저, 호출되는 쪽을 뒤에 둔다(스텝다운 규칙).
구현은 `solve.rb` 한 파일이다.

```sh
ruby acceptance_test.rb   # 인수 테스트
ruby solve_test.rb        # 단위 테스트
ruby solve.rb example.txt # 예시 입력 → dceacbed, edebcaac
ruby solve.rb input.txt   # 본인 퍼즐 입력 (Part 1, Part 2 순서로 출력)
```

`input.txt`는 아샬의 계정에서 받은 퍼즐 입력이다.
퍼즐 입력은 계정마다 다르므로 다른 계정에서는 본인 입력으로 바꿔 사용한다.
