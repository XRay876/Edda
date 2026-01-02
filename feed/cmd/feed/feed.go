package main

import (
	"log"

	"feed/internal/pkg/app"
)

func main() {
	app := app.New()
	if err := app.Run(); err != nil {
		log.Fatalf("Failed to run app: %v", err)
	}
}
