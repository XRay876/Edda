package service

import (
	"auth/models"
	"auth/storage"
	"context"
	"os"
	"time"

	"go.mongodb.org/mongo-driver/bson"
	"go.mongodb.org/mongo-driver/mongo"
)

var (
	refresh_collection = os.Getenv("MONGODB_REFRESH_COLLECTION")
)

type RefreshDB interface {
	Create(*models.RefreshTokenRecord) error
	Find(token string) (*models.RefreshTokenRecord, error)
	Delete(token string) error
}

type RefreshMongo struct {
	db *mongo.Collection
}

func NewRefreshMongo(db *storage.Connection) RefreshDB {
	return &RefreshMongo{db: db.GetCollection(refresh_collection)}
}

func (r *RefreshMongo) Create(record *models.RefreshTokenRecord) error {
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()
	_, err := r.db.InsertOne(ctx, record)
	return err
}

func (r *RefreshMongo) Find(token string) (*models.RefreshTokenRecord, error) {
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()
	filter := bson.M{"token": token}
	var result *models.RefreshTokenRecord
	if err := r.db.FindOne(ctx, filter).Decode(&result); err != nil {
		return nil, err
	}

	return result, nil
}

func (r *RefreshMongo) Delete(token string) error {
	filter := bson.M{"token": token}
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()
	_, err := r.db.DeleteOne(ctx, filter)
	return err
}
