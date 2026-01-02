package kafka

import (
	"github.com/IBM/sarama"
)

type KafkaConsumer struct {
	consumer sarama.Consumer
}




func NewKafkaConsumer(brokers []string) (*KafkaConsumer, error) {
	consumer, err := sarama.NewConsumer(brokers, nil)
	if err != nil {
		return nil, err
	}
	return &KafkaConsumer{consumer: consumer}, nil
}

func (c *KafkaConsumer) Consume(topic string, handler func(message *sarama.ConsumerMessage)) error {
	partitionConsumer, err := c.consumer.ConsumePartition(topic, 0, sarama.OffsetNewest)
	if err != nil {
		return err
	}

	for message := range partitionConsumer.Messages() {
		handler(message)
	}

	return nil
}
