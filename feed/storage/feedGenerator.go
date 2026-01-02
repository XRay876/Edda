package storage

import (
	"context"
	"feed/internal/config"
	"feed/internal/domain"
	"log"

	"go.mongodb.org/mongo-driver/bson"
	"go.mongodb.org/mongo-driver/mongo"
	"go.mongodb.org/mongo-driver/mongo/options"
)

type FeedGeneratorDB interface {
	GetRandomArticles(ctx context.Context, userID string) ([]domain.Article, error)
}

type MongoDBFeedGenerator struct {
	collection *mongo.Collection
}

func NewMongoDBFeedGenerator(config *config.FeedGeneratorDBConfig) (FeedGeneratorDB, error) {
	client := options.Client().ApplyURI(config.URI)
	cl, err := mongo.Connect(context.TODO(), client)
	if err != nil {
		return nil, err
	}

	collection := cl.Database(config.DBName).Collection(config.Collection)

	return &MongoDBFeedGenerator{collection: collection}, nil
}

func (m *MongoDBFeedGenerator) GetRandomArticles(ctx context.Context, userID string) ([]domain.Article, error) {
	var articles []domain.Article
	//get all articles from collection
	cursor, err := m.collection.Find(ctx, bson.M{})
	if err != nil {
		return nil, err
	}
	err = cursor.All(ctx, &articles)
	if err != nil {
		return nil, err
	}
	log.Println(articles)
	return articles, nil
}
