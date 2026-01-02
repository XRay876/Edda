package storage

import (
	"context"
	"feed/internal/config"
	"feed/internal/domain"
	"time"

	"go.mongodb.org/mongo-driver/bson"
	"go.mongodb.org/mongo-driver/mongo"
	"go.mongodb.org/mongo-driver/mongo/options"
)

type UserAnalyticsDB interface {
	CreateUserAnalytics(ctx context.Context, userID string) error
	GetUserAnalytics(ctx context.Context, userID string) (*domain.UserAnalytics, error)
	UpdateUserAnalytics(ctx context.Context, userID string, analytics *domain.UserAnalytics) error
	DeleteUserAnalytics(ctx context.Context, userID string) error
}

type MongoDBUserAnalytics struct {
	collection *mongo.Collection
	mongoCFG   *config.UserDBConfig
}

func NewMongoDBUserAnalytics(mongoCFG *config.UserDBConfig) (UserAnalyticsDB, error) {
	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()

	client, err := mongo.Connect(ctx, options.Client().ApplyURI(mongoCFG.URI))
	if err != nil {
		return nil, err
	}

	db := client.Database(mongoCFG.DBName)
	collection := db.Collection(mongoCFG.Collection)

	return &MongoDBUserAnalytics{	
		collection: collection,
		mongoCFG:   mongoCFG,
	}, nil
}

func (m *MongoDBUserAnalytics) CreateUserAnalytics(ctx context.Context, userID string) error {
	_, err := m.collection.InsertOne(ctx, domain.UserAnalytics{
		ID: userID,
		Categories: domain.Category{
			Fashion:       0,
			Politics:      0,
			Economy:       0,
			Science:       0,
			Technology:    0,
			Sport:         0,
			Entertainment: 0,
		},
	})
	if err != nil {
		return err
	}
	return nil
}

func (m *MongoDBUserAnalytics) GetUserAnalytics(ctx context.Context, userID string) (*domain.UserAnalytics, error) {
	var userAnalytics domain.UserAnalytics
	err := m.collection.FindOne(ctx, bson.M{"_id": userID}).Decode(&userAnalytics)
	if err != nil {
		return nil, err
	}
	return &userAnalytics, nil
}

func (m *MongoDBUserAnalytics) UpdateUserAnalytics(ctx context.Context, userID string, analytics *domain.UserAnalytics) error {
	_, err := m.collection.UpdateOne(ctx, bson.M{"_id": userID}, bson.M{"$set": analytics})
	if err != nil {
		return err
	}
	return nil
}

func (m *MongoDBUserAnalytics) DeleteUserAnalytics(ctx context.Context, userID string) error {
	_, err := m.collection.DeleteOne(ctx, bson.M{"_id": userID})
	if err != nil {
		return err
	}
	return nil
}
