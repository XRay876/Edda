package service

import (
	"log"
	"os"

	"github.com/IBM/sarama"
)

type KafkaProducer struct {
	producer sarama.SyncProducer
}

func initKafkaProducer() (sarama.SyncProducer, error) {
	config := sarama.NewConfig()
	config.Producer.Return.Successes = true
	brokers := []string{os.Getenv("KAFKA_BROKER")}
	producer, err := sarama.NewSyncProducer(brokers, config)
	if err != nil {
		return nil, err
	}
	return producer, nil
}

func NewKafkaProducer() (*KafkaProducer, error) {
	if producer, err := initKafkaProducer(); err != nil {
		return nil, err
	} else {
		return &KafkaProducer{producer: producer}, nil
	}

}

func (p *KafkaProducer) SendMessage(op, message string) error {
	msg := &sarama.ProducerMessage{
		Topic: op, // Используем op как топик, а не фиксированный "user-registered"
		Value: sarama.StringEncoder(op + ";" + message),
	}
	partition, offset, err := p.producer.SendMessage(msg)
	if err != nil {
		log.Printf("Ошибка отправки в Kafka, топик %s: %v", op, err)
		return err
	}
	log.Printf("Сообщение отправлено в топик %s, partition %d, offset %d", op, partition, offset)
	return nil
}
