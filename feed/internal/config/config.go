package config

import (
	"log"

	"github.com/spf13/viper"
)

type ServerConfig struct {
	Port        string `mapstructure:"port"        yaml:"port"`
	Environment string `mapstructure:"environment" yaml:"environment"`
}

type UserDBConfig struct {
	URI        string `mapstructure:"uri"        yaml:"uri"`
	DBName     string `mapstructure:"db_name"    yaml:"db_name"`
	Collection string `mapstructure:"collection" yaml:"collection"`
}

type FeedGeneratorDBConfig struct {
	URI        string `mapstructure:"uri"        yaml:"uri"`
	DBName     string `mapstructure:"db_name"    yaml:"db_name"`
	Collection string `mapstructure:"collection" yaml:"collection"`
}

type KafkaConfig struct {
	Brokers []string `mapstructure:"brokers" yaml:"brokers"`
	Topic   string   `mapstructure:"topic"   yaml:"topic"`
}

type JWTConfig struct {
	Secret string `mapstructure:"secret" yaml:"secret"`
}

type Config struct {
	ServerConfig          ServerConfig          `mapstructure:"server"  yaml:"server"`
	UserDBConfig          UserDBConfig          `mapstructure:"user_db" yaml:"user_db"`
	JWTConfig             JWTConfig             `mapstructure:"jwt"     yaml:"jwt"`
	KafkaConfig           KafkaConfig           `mapstructure:"kafka"   yaml:"kafka"`
	FeedGeneratorDBConfig FeedGeneratorDBConfig `mapstructure:"feed_generator_db" yaml:"feed_generator_db"`
}

func NewConfig() (*Config, error) {
	v := viper.New()

	// --- 1) Где искать файл ---
	v.SetConfigName("config")
	v.SetConfigType("yaml")
	v.AddConfigPath(".")
	v.AddConfigPath("./configs")

	// --- 2) Дефолты (обратите внимание на []string!) ---
	v.SetDefault("server.port", "8080")
	v.SetDefault("server.environment", "development")

	v.SetDefault("user_db.uri", "mongodb://mongo:27017")
	v.SetDefault("user_db.db_name", "your_dp")
	v.SetDefault("user_db.collection", "users")

	v.SetDefault("kafka.brokers", []string{"kafka:9092"})
	v.SetDefault("kafka.topic", "your_topic")

	v.SetDefault("feed_generator_db.uri", "mongodb://mongo:27017")
	v.SetDefault("feed_generator_db.db_name", "articles_db")
	v.SetDefault("feed_generator_db.collection", "articles")

	// --- 3) ENV ---
	v.SetEnvPrefix("APP") // APP_SERVER_PORT, APP_USER_DB_URI и т.д.
	v.AutomaticEnv()
	// (опционально :) уточняем бинды)
	v.BindEnv("server.port")
	v.BindEnv("server.environment")
	v.BindEnv("user_db.uri")
	v.BindEnv("user_db.db_name")
	v.BindEnv("user_db.collection")
	v.BindEnv("kafka.brokers")
	v.BindEnv("kafka.topic")
	v.BindEnv("jwt.secret")

	// --- 4) Читаем файл, но не падаем, если файла нет ---
	if err := v.ReadInConfig(); err != nil {
		if _, ok := err.(viper.ConfigFileNotFoundError); !ok {
			return nil, err
		}
	}

	// --- 5) Распаковываем в struct ---
	var cfg Config
	if err := v.Unmarshal(&cfg); err != nil {
		return nil, err
	} else {
		log.Printf("Using config file: %s\n", v.ConfigFileUsed())
	}

	return &cfg, nil
}

// MustLoadConfig — фейлит приложение, если что-то пошло не так.
// Чтобы ты точно знал: без конфига никуда.
func MustLoadConfig() *Config {
	log.Println("Loading config")
	cfg, err := NewConfig()
	if err != nil {
		log.Fatalf("Не смог загрузить конфиг: %v", err)
	}
	return cfg
}
