package main

import (
	"context"
	"errors"
	"reflect"
	"testing"
	"time"

	"github.com/wailsapp/wails/v2/pkg/options"

	"timetimer/internal/timer"
)

type event struct {
	ctx  context.Context
	name string
	data []any
}

func newTestApp(events chan<- event) *App {
	now := time.Now
	emit := func(ctx context.Context, name string, data ...any) {
		events <- event{ctx, name, data}
	}
	return newApp(now, emit, time.Millisecond)
}

func TestAppDelegatesToTimer(t *testing.T) {
	app := newTestApp(make(chan event, 1))

	app.Set(90)
	if got := app.State(); got != (timer.TimerState{Remaining: 90}) {
		t.Fatalf("after Set: %+v", got)
	}

	app.Start()
	if !app.State().Running {
		t.Fatal("expected running after Start")
	}

	app.Pause()
	if app.State().Running {
		t.Fatal("expected paused after Pause")
	}

	app.Reset()
	if got := app.State().Remaining; got != 0 {
		t.Fatalf("remaining after Reset = %v", got)
	}
}

func TestAppStartupEmitsTicksWithRuntimeContext(t *testing.T) {
	events := make(chan event, 100)
	app := newTestApp(events)
	type key struct{}
	ctx, cancel := context.WithCancel(context.WithValue(context.Background(), key{}, "v"))
	defer cancel()

	app.startup(ctx)

	select {
	case got := <-events:
		if got.name != "tick" || got.ctx.Value(key{}) != "v" {
			t.Fatalf("unexpected event: %+v", got)
		}
	case <-time.After(2 * time.Second):
		t.Fatal("no tick emitted")
	}
}

func TestBindsAppAsMainApp(t *testing.T) {
	var got *options.App
	run := func(opts *options.App) error {
		got = opts
		return nil
	}

	if err := runApp(run); err != nil {
		t.Fatal(err)
	}

	if got.Title != "타임타이머" || got.Width != 360 || got.Height != 520 {
		t.Fatalf("window options: %q %dx%d", got.Title, got.Width, got.Height)
	}
	if got.AssetServer == nil || got.AssetServer.Assets == nil {
		t.Fatal("assets are not served")
	}
	if len(got.Bind) != 1 {
		t.Fatalf("bind = %v", got.Bind)
	}
	if typ := reflect.TypeOf(got.Bind[0]); typ != reflect.TypeOf(&App{}) {
		t.Fatalf("bound type = %v", typ)
	}
}

func TestStartupHookRunsTheTimer(t *testing.T) {
	var got *options.App
	_ = runApp(func(opts *options.App) error {
		got = opts
		return nil
	})
	ctx, cancel := context.WithCancel(context.Background())
	cancel()

	got.OnStartup(ctx)
}

func TestRunAppPropagatesError(t *testing.T) {
	want := errors.New("boom")

	err := runApp(func(*options.App) error { return want })

	if !errors.Is(err, want) {
		t.Fatalf("err = %v", err)
	}
}

func TestBoundMethodsMatchFrontend(t *testing.T) {
	typ := reflect.TypeOf(&App{})
	for _, name := range []string{"State", "Set", "Start", "Pause", "Reset"} {
		if _, ok := typ.MethodByName(name); !ok {
			t.Errorf("App.%s is not exported", name)
		}
	}
	for _, name := range []string{"Startup", "Run"} {
		if _, ok := typ.MethodByName(name); ok {
			t.Errorf("App.%s must not be exposed to the frontend", name)
		}
	}
}
