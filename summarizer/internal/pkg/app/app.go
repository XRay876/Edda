package app

import (
	"log"
	"summarizer/internal/config"
	delivery "summarizer/internal/delivery/http/v1"
	"summarizer/internal/kafka"
	"summarizer/internal/services/chat"
	"summarizer/internal/services/summaryGenerator"
	"summarizer/storage"

	"github.com/IBM/sarama"
)

type App struct{}

func NewApp() *App {
	return &App{}
}

func (a *App) Run() error {

	cfg := config.NewConfig()

	db, err := storage.NewSummaryStorage(&cfg.DBConfig)
	if err != nil {
		return err
	}

	kafkaConsumer, err := kafka.NewKafkaConsumer(cfg.KafkaConfig.Brokers)
	if err != nil {
		return err
	}

	kafkaProducer, err := kafka.NewKafkaProducer(cfg.KafkaConfig.Brokers)
	if err != nil {
		return err
	}

	summaryGenerator, err := summaryGenerator.NewSummaryGenerator(&cfg.YandexConfig, db, kafkaProducer)
	if err != nil {
		return err
	}

	chatDB, err := storage.NewMongoDBChat(&cfg.DBConfig)
	if err != nil {
		return err
	}

	chatService := chat.NewChat(chatDB, db, &cfg.YandexConfig)

	server := delivery.NewServer(chatService, &cfg.ServerConfig, kafkaProducer)
	server.InitServer()
	log.Println("Starting Kafka consumer for topic:", cfg.KafkaConfig.Topic)
	kafkaConsumer.Consume(cfg.KafkaConfig.Topic, func(message *sarama.ConsumerMessage) {
		log.Println("Received message:", string(message.Value))
		summaryGenerator.GenerateSummary(string(message.Value))
	})

	return nil
}
