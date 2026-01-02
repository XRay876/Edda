package models

import (
	"time"

	"go.mongodb.org/mongo-driver/bson/primitive"
)

type User struct {
	ID    primitive.ObjectID `bson:"_id,omitempty" json:"id"`
	Email string             `json:"email" bson:"email"`

	Username       string    `json:"username" bson:"username"`
	HashedPassword string    `json:"-" bson:"password_hash"`
	CreatedAt      time.Time `json:"registeredAt" bson:"registered_at"`
}
