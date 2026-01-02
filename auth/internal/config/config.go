package config

import (
	"log"

	"github.com/joho/godotenv"
)

func MustLoadConfig() {
	if err := godotenv.Load(); err != nil {
		log.Fatal("Не удалось загрузить .env файл, используем переменные окружения")
	}

}
