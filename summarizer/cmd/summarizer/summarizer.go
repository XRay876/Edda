package main

import (
	"log"
	"summarizer/internal/pkg/app"
)

func main() {
	app := app.NewApp()
	if err := app.Run(); err != nil {
		log.Fatalf("Error starting application: %v", err)
	}
}
