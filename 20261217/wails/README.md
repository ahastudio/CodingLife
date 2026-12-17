# 타임타이머

Wails로 만든 간단한 타임타이머 데스크탑 앱.

- 타이머 로직: Go (`internal/timer`)
- UI: React + TypeScript + Tailwind

## 시작하기

```bash
go mod download
npm --prefix frontend install
wails dev
```

## 검사

```bash
make check
```

oxfmt, oxlint, `tsc`, Vitest(커버리지 100%),
`gofmt`, `go vet`, `staticcheck`, `go test -race`를 모두 실행한다.

## 빌드

```bash
make app
open build/bin/TimeTimer.app
```

앱 이름은 `TimeTimer.app`, 실행 파일과 모듈 이름은 `timetimer`다.
`make app`은 최신 macOS에서 Go 1.22로 빌드할 때 나는 `missing LC_UUID` 오류를 피하는 옵션을 쓴다.
