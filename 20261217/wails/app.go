package main

import (
	"context"
	"time"

	"timetimer/internal/timer"
)

type emitFunc func(ctx context.Context, name string, data ...any)

// App is the type bound to the frontend as `window.go.main.App`.
// Only its exported methods are visible to JavaScript.
type App struct {
	service *timer.Service
	ctx     context.Context
}

func newApp(now func() time.Time, emit emitFunc, interval time.Duration) *App {
	app := &App{}
	app.service = timer.NewService(now, func(name string, data ...any) {
		emit(app.ctx, name, data...)
	}, interval)
	return app
}

func (a *App) startup(ctx context.Context) {
	a.ctx = ctx
	go a.service.Run(ctx)
}

func (a *App) State() timer.TimerState { return a.service.State() }

func (a *App) Set(seconds float64) { a.service.Set(seconds) }

func (a *App) Start() { a.service.Start() }

func (a *App) Pause() { a.service.Pause() }

func (a *App) Reset() { a.service.Reset() }
