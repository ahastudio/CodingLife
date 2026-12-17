GO_PACKAGES = . ./internal/...
GO_TEST_FLAGS = -race -ldflags "-linkmode=external"

.PHONY: app check check-go check-frontend

app:
	wails build -skipbindings -ldflags "-linkmode=external"
	rm -rf build/bin/TimeTimer.app
	mv build/bin/timetimer.app build/bin/TimeTimer.app

check: check-frontend check-go

check-frontend:
	npm --prefix frontend run format:check
	npm --prefix frontend run lint
	npm --prefix frontend run typecheck
	npm --prefix frontend run coverage
	npm --prefix frontend run build

check-go:
	test -z "$$(gofmt -l .)"
	go vet -ldflags "-linkmode=external" $(GO_PACKAGES)
	staticcheck $(GO_PACKAGES)
	go test $(GO_TEST_FLAGS) -cover $(GO_PACKAGES)
