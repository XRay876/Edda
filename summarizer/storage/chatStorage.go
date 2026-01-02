package storage

import (
	"context"
	"summarizer/internal/config"
	"summarizer/internal/domain"
	"time"

	"go.mongodb.org/mongo-driver/bson"
	"go.mongodb.org/mongo-driver/mongo"
	"go.mongodb.org/mongo-driver/mongo/options"
)

type ChatStorage interface {
	GetOrCreateUserChat(ctx context.Context, userID string, articleID string) (*domain.Chat, error)
	AddMessage(ctx context.Context, chatID string, message *domain.Message) error
	DeleteChat(ctx context.Context, id string) error
}

type MongoDBChat struct {
	client *mongo.Client

	mongoCFG *config.DBConfig
}

func NewMongoDBChat(mongoCFG *config.DBConfig) (ChatStorage, error) {
	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()

	client, err := mongo.Connect(ctx, options.Client().ApplyURI(mongoCFG.URI))
	if err != nil {
		return nil, err
	}

	return &MongoDBChat{client: client, mongoCFG: mongoCFG}, nil
}

func (m *MongoDBChat) GetOrCreateUserChat(ctx context.Context, userID string, articleID string) (*domain.Chat, error) {
	collection := m.client.Database(m.mongoCFG.ChatDatabase).Collection(m.mongoCFG.ChatCollection)

	var chat domain.Chat
	err := collection.FindOne(ctx, bson.M{"ownerID": userID, "articleID": articleID}).Decode(&chat)
	if err != nil {
		return nil, err
	}

	return &chat, nil
}

func (m *MongoDBChat) AddMessage(ctx context.Context, chatID string, message *domain.Message) error {
	collection := m.client.Database(m.mongoCFG.ChatDatabase).Collection(m.mongoCFG.ChatCollection)

	_, err := collection.UpdateOne(ctx, bson.M{"_id": chatID}, bson.M{"$push": bson.M{"messages": message}})
	if err != nil {
		return err
	}

	return nil
}

func (m *MongoDBChat) DeleteChat(ctx context.Context, id string) error {
	collection := m.client.Database(m.mongoCFG.ChatDatabase).Collection(m.mongoCFG.ChatCollection)

	_, err := collection.DeleteOne(ctx, bson.M{"_id": id})
	if err != nil {
		return err
	}

	return nil
}
