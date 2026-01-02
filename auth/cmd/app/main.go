package main

import (
	"auth/internal/pkg/app"
	"log"
)

func main() {
	app := app.NewApp()
	if err := app.Run(); err != nil {
		log.Fatalf("Ошибка запуска приложения: %v", err)
	}
}
