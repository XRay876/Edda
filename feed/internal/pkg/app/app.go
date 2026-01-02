package app

import (
	"feed/internal/config"
	delivery "feed/internal/delivery/http/v1"
	"feed/internal/services"
	"feed/pkg/kafka"
	"feed/storage"
	"log"
)

type App struct{}

func New() *App {
	return &App{}
}

func (a *App) Run() error {
	cfg := config.MustLoadConfig()
	log.Println(cfg)
	userAnalyticsDB, err := storage.NewMongoDBUserAnalytics(&cfg.UserDBConfig)
	if err != nil {
		return err
	}
	feedGeneratorDB, err := storage.NewMongoDBFeedGenerator(&cfg.FeedGeneratorDBConfig)
	if err != nil {
		return err
	}

	kafkaProducer, err := kafka.NewKafkaProducer(cfg.KafkaConfig.Brokers)
	if err != nil {
		return err
	}

	userAnalyticsService := services.NewUserAnalyticsService(userAnalyticsDB)
	feedGeneratorService := services.NewFeedGeneratorService(feedGeneratorDB)

	server := delivery.NewServer(cfg, userAnalyticsService, feedGeneratorService, kafkaProducer)
	if err := server.Run(); err != nil {
		return err
	}

	return nil
}
