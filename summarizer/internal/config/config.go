package config

import (
	"log"
	"os"
	"strings"

	"github.com/joho/godotenv"
)

type YandexConfig struct {
	APIKey   string `yaml:"api_key"`
	FolderID string `yaml:"folder_id"`
}

type ServerConfig struct {
	Port        string `yaml:"port" default:"8088"`
	Environment string `yaml:"environment" default:"dev"`
}

type KafkaConfig struct {
	Brokers []string `yaml:"brokers"`
	Topic   string   `yaml:"topic"`
}

type DBConfig struct {
	URI               string `yaml:"uri"`
	ChatDatabase      string `yaml:"chat_database"`
	ChatCollection    string `yaml:"chat_collection"`
	ArticleDatabase   string `yaml:"article_database"`
	ArticleCollection string `yaml:"article_collection"`
}

type Config struct {
	ServerConfig ServerConfig `yaml:"server"`
	YandexConfig YandexConfig `yaml:"yandex"`
	DBConfig     DBConfig     `yaml:"db"`
	KafkaConfig  KafkaConfig  `yaml:"kafka"`
}

func NewConfig() *Config {
	cfg := &Config{}
	MustLoadConfig()

	cfg.YandexConfig.APIKey = os.Getenv("YANDEX_API_KEY")
	cfg.YandexConfig.FolderID = os.Getenv("YANDEX_FOLDER_ID")

	cfg.KafkaConfig.Brokers = strings.Split(os.Getenv("KAFKA_BROKERS"), ",")
	cfg.KafkaConfig.Topic = os.Getenv("KAFKA_TOPIC")

	cfg.ServerConfig.Environment = os.Getenv("ENVIRONMENT")
	cfg.ServerConfig.Port = os.Getenv("SERVER_PORT")

	cfg.DBConfig.URI = os.Getenv("DB_URI")
	cfg.DBConfig.ChatDatabase = os.Getenv("CHAT_DATABASE")
	cfg.DBConfig.ChatCollection = os.Getenv("CHAT_COLLECTION")
	cfg.DBConfig.ArticleDatabase = os.Getenv("ARTICLE_DATABASE")
	cfg.DBConfig.ArticleCollection = os.Getenv("ARTICLE_COLLECTION")

	return cfg
}

func MustLoadConfig() {
	if err := godotenv.Load(); err != nil {
		log.Fatal("Не удалось загрузить .env файл, используем переменные окружения")
	}

}
