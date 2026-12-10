# Advent of Code 2026 - Day 10: Icy Expanse

<https://adventofcode.com/2026/day/10>

## 문제 분석

### 입력

- 빈 줄로 나뉜 영역(미로) 5개다.
  `#`은 크리스탈(벽), `.`은 길, `@`는 로봇, `S`는 대피소다.
  영역마다 로봇 수와 대피소 수가 같다(2~12대, 모두 합쳐 26대).
- 모든 영역은 서로 떨어진 구획으로 나뉘고, 구획마다 로봇과 대피소가 정확히
  하나씩 있다(입력으로 확인했다).
  그래서 로봇끼리 길을 막는 일이 없다.
- 예시(`example.txt`)는 Part 2 설명에 나온 첫 번째 영역이다.
  Part 1 값 28과 Part 2 값 21을 테스트로 확인했다.
  페이지를 에이전트가 읽어 전달한 내용이라 나머지 두 영역은 받지 못했다.

### Part 1

명령 하나는 로봇 한 대를 상하좌우로 한 칸 옮긴다.
로봇은 벽에 들어갈 수 없고, 한 칸에 두 대가 있을 수 없다.
영역마다 모든 로봇이 서로 다른 대피소에 들어가는 최소 명령 수를 구하고,
영역별 값을 모두 곱한다.

### Part 2

명령 하나를 영역의 모든 로봇에게 한꺼번에 보낸다.
로봇은 갈 수 있으면 움직이고, 벽이면 제자리에 있다.
대피소에 있는 로봇도 명령을 따르므로 나갈 수 있다.
영역마다 모든 로봇이 동시에 대피소에 있게 되는 최소 명령 수를 구하고,
영역별 값을 모두 곱한다.

### 접근

- Part 1:
  로봇마다 너비 우선 탐색(`explorer`, Part 2와 같은 함수)으로 대피소까지의
  거리를 구하고, 로봇과 대피소를
  일대일로 짝짓는 최소 비용 합을 비트마스크 DP로 구한다
  (`cost_matrix`, `cheapest_assignment`).
  로봇 4대 이하인 영역 3개는 로봇 위치 집합 전체를 탐색하는 브루트포스로도
  계산했고 값이 같았다(60, 156, 764).
- Part 2, 모델:
  구획마다 로봇은 칸을 상태로 하는 결정적 오토마톤이다.
  영역의 상태는 로봇 위치의 배열이고, 명령 네 개가 상태를 바꾼다(`forward`).
  이웃을 거꾸로 따라가는 `pair_backward`는 같은 이동표의 역상을 곱집합으로
  펼친다.
- Part 2, 휴리스틱:
  로봇 두 대씩 짝을 지어, 그 둘만 대피소에 보내는 정확한 거리를 대피소에서
  거꾸로 퍼지는 탐색으로 미리 구한다(`pair_tables`).
  상태의 하한은 모든 짝의 거리 중 최대값이다(`heuristic`).
  각 짝의 거리는 전체 거리의 하한이고 일관적이라, 최대값도 그렇다.
- Part 2, 탐색(로봇 3대 이상, `guided`):
  하한에서 시작해 한도를 1씩 올리며, `깊이 + 하한 <= 한도`인 상태만 남기는
  너비 우선 탐색을 한다(`search`, `explorer`).
  처음으로 모든 로봇이 대피소에 있는 상태를 찾은 한도가 답이다.
  너비 우선이라 그 깊이가 곧 한도다.
- Part 2, 탐색(로봇 2대 이하, `converge`):
  짝 표가 곧 전체 상태 공간이라 휴리스틱이 소용없다.
  처음 상태에서 앞으로, 대피소 상태에서 뒤로 한 층씩 번갈아 퍼뜨리다가 두
  쪽이 만나는 깊이를 답으로 한다(`meeting`, `best_join`, `joined`).

### 효율

- 측정 방법:
  같은 컴퓨터에서 `ruby solve.rb input.txt`를 돌려 CPU 시간을 쟀다.
- 결과(Part 2):
  처음 구현(로봇 위치를 비트마스크로 둔 너비 우선 탐색, 한도 없음)은
  12대짜리 영역에서 100초 안에 끝나지 않았다.
  짝 휴리스틱을 넣자 영역 0~3은 영역마다 약 0.4초 이내로 끝났다
  (하한과 실제 값 차이는 2 이내: 27→29, 42→44, 80→82).
- 로봇 2대(영역 4, 구획마다 1151칸):
  짝 표가 약 130만 상태 전체라 휴리스틱 방식은 약 11초가 걸렸다.
  양방향 탐색으로 바꾸자 4~7초, 두 로봇의 위치를 정수 하나로 묶는 `pack`을
  더하자 약 4초가 되었다(컴퓨터 부하에 따라 흔들린다).
  짝 표와 양방향 탐색은 위치가 정수 두 개뿐이라 배열 대신 이 정수를 상태로
  쓴다(`pair_forward`, `pair_backward`).
  영역별 CPU 시간은 영역 0~3이 0.1~0.5초이고 영역 4가 대부분이다.
  전체 `ruby solve.rb input.txt`는 약 5초(user)다.
- Part 1은 0.2초 이내다.

## 풀이 (Ruby)

### TDD 순서

1. 인수 테스트: `ruby solve.rb example.txt`의 출력 `28`과 `21`.
2. Part 1 단위 테스트를 바깥쪽부터: `part1`, `regions`,
   `fewest_instructions`, `cost_matrix`, `cheapest_assignment`,
   `extend_assignment`, `pairings`, `distances_to`, `reach_from`,
   `open_neighbors`, `find`.
3. Part 2 단위 테스트를 바깥쪽부터: `part2`, `fewest_broadcasts`,
   `converge`, `meeting`, `best_join`, `joined`, `guided`, `search`,
   `heuristic`, `farthest`, `pair_distance`, `pair_tables`,
   `distances_from`, `paired`, `homes`, `indices`, `index`, `span`, `pack`,
   `explorer`, `grow`, `claimer`, `forward`, `pair_forward`, `pair_moves`,
   `pair_backward`, `pair_origins`, `preimages`, `move_tables`, `steps`,
   `landings`, `open_cells`.

### 실행

```sh
ruby acceptance_test.rb
ruby solve_test.rb
ruby solve.rb input.txt
```

## 참고

- `input.txt`는 Ashal의 계정에서 받은 입력이며, 계정마다 다르다.
- Part 2는 구획마다 로봇이 하나뿐이라는 입력의 성질에 기댄다.
  로봇이 같은 구획에 여럿 있는 입력이면 서로 길을 막는 경우를 따로 다뤄야
  한다.
