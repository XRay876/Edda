package storage

import (
	"context"
	"os"

	"go.mongodb.org/mongo-driver/mongo"
	"go.mongodb.org/mongo-driver/mongo/options"
)

type Connection struct {
	Client      *mongo.Client
	DBName      string
	Collections map[string]*mongo.Collection
}

func NewConnection(uri string) (*Connection, error) {
	clientOptions := options.Client().ApplyURI(uri)
	client, err := mongo.Connect(context.Background(), clientOptions)
	if err != nil {
		return nil, err
	}
	if err = client.Ping(context.Background(), nil); err != nil {
		return nil, err
	}
	return &Connection{Client: client,
		DBName:      os.Getenv("MONGO_DB_NAME"),
		Collections: make(map[string]*mongo.Collection)}, nil
}

func (c *Connection) GetCollection(name string) *mongo.Collection {
	collection := c.Client.Database(c.DBName).Collection(name)
	c.Collections[name] = collection
	return collection
}
