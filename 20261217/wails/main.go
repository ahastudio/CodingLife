package main

import (
	"embed"
	"log"
	"time"

	"github.com/wailsapp/wails/v2"
	"github.com/wailsapp/wails/v2/pkg/options"
	"github.com/wailsapp/wails/v2/pkg/options/assetserver"
	"github.com/wailsapp/wails/v2/pkg/runtime"
)

//go:embed all:frontend/dist
var assets embed.FS

const tickInterval = 50 * time.Millisecond

func runApp(run func(*options.App) error) error {
	app := newApp(time.Now, runtime.EventsEmit, tickInterval)
	return run(&options.App{
		Title:            "타임타이머",
		Width:            360,
		Height:           520,
		AssetServer:      &assetserver.Options{Assets: assets},
		BackgroundColour: &options.RGBA{R: 30, G: 41, B: 59, A: 1},
		OnStartup:        app.startup,
		Bind:             []any{app},
	})
}

func main() {
	if err := runApp(wails.Run); err != nil {
		log.Fatal(err)
	}
}
