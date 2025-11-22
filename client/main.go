package main

import (
	"embed"
	"log"

	"github.com/wailsapp/wails/v2"
	"github.com/wailsapp/wails/v2/pkg/options"
	"github.com/wailsapp/wails/v2/pkg/options/assetserver"
	"github.com/wailsapp/wails/v2/pkg/options/windows"

	"github.com/knight-xhttp/client/internal/core"
)

//go:embed all:frontend/dist
var assets embed.FS

func main() {
	// Create application instance
	app := NewApp()
	xrayCore := core.NewXrayCore()

	// Create application with options
	err := wails.Run(&options.App{
		Title:  "Knight-XHTTP VPN",
		Width:  1024,
		Height: 768,
		MinWidth: 800,
		MinHeight: 600,
		AssetServer: &assetserver.Options{
			Assets: assets,
		},
		BackgroundColour: &options.RGBA{R: 27, G: 38, B: 54, A: 1},
		OnStartup:        app.startup,
		OnShutdown:       app.shutdown,
		Bind: []interface{}{
			app,
			xrayCore,
		},
		// Windows specific options
		Windows: &windows.Options{
			WebviewIsTransparent: false,
			WindowIsTranslucent:  false,
			DisableWindowIcon:    false,
			// Native window decorations (not browser-like)
			Theme: windows.SystemDefault,
		},
		// Enable frameless window for modern look (optional)
		Frameless: false,

		// Start centered on screen
		StartHidden: false,

		// Hide from taskbar when minimized (for system tray)
		HideWindowOnClose: false,

		// Enable fullscreen capability
		Fullscreen: false,

	})

	if err != nil {
		log.Fatal(err)
	}
}
