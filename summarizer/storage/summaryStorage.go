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

type SummaryStorage interface {
	GetArticle(id string) (*domain.Article, error)
	SetSummary(id string, summary string, category domain.ArticleCategory) error
}

type MongoDB struct {
	client *mongo.Client

	mongoCFG *config.DBConfig
}

func NewSummaryStorage(mongoCFG *config.DBConfig) (SummaryStorage, error) {
	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()

	client, err := mongo.Connect(ctx, options.Client().ApplyURI(mongoCFG.URI))
	if err != nil {
		return nil, err
	}

	return &MongoDB{client: client, mongoCFG: mongoCFG}, nil
}

func (m *MongoDB) GetArticle(id string) (*domain.Article, error) {
	collection := m.client.Database(m.mongoCFG.ArticleDatabase).Collection(m.mongoCFG.ArticleCollection)

	var article domain.Article
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()

	err := collection.FindOne(ctx, bson.M{"_id": id}).Decode(&article)
	if err != nil {
		return nil, err
	}

	return &article, nil
}

func (m *MongoDB) SetSummary(id string, summary string, category domain.ArticleCategory) error {
	collection := m.client.Database(m.mongoCFG.ArticleDatabase).Collection(m.mongoCFG.ArticleCollection)

	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()

	update := bson.M{"$set": bson.M{
		"summary":  summary,
		"category": category,
	}}
	_, err := collection.UpdateOne(ctx, bson.M{"_id": id}, update)
	if err != nil {
		return err
	}

	return nil
}
