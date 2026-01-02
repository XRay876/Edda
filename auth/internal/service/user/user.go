package service

import (
	"auth/models"
	"auth/storage"
	"context"
	"fmt"
	"log"
	"os"
	"time"

	"go.mongodb.org/mongo-driver/bson"
	"go.mongodb.org/mongo-driver/bson/primitive"
	"go.mongodb.org/mongo-driver/mongo"
)

var (
	user_collection = os.Getenv("USER_COLLECTION")
)

type UsersDB interface {
	Create(user *models.User) error
	FindByID(id string) (*models.User, error)
	FindByEmail(email string) (*models.User, error)
	FindByUsername(username string) (*models.User, error)
	Update(user *models.User) error
	Delete(id string) error
}

type UserMongo struct {
	db *mongo.Collection
}

func NewUserMongo(db *storage.Connection) UsersDB {
	return &UserMongo{db: db.GetCollection(user_collection)}
}

func (u *UserMongo) Create(user *models.User) error {
	var existing models.User
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()

	err := u.db.FindOne(ctx, bson.M{"email": user.Email}).Decode(&existing)
	if err == nil {
		log.Println("User already exists with email: ", user.Email)
		return fmt.Errorf("user with email %s already exists", user.Email)
	}
	if err != mongo.ErrNoDocuments {
		log.Println("Error checking user existence: ", err.Error())
		return err
	}

	err = u.db.FindOne(ctx, bson.M{"username": user.Username}).Decode(&existing)
	if err == nil {
		log.Println("User already exists with username: ", user.Username)
		return fmt.Errorf("user with username %s already exists", user.Username)
	}
	if err != mongo.ErrNoDocuments {
		log.Println("Error checking user existence: ", err.Error())
		return err
	}
	_, err = u.db.InsertOne(context.Background(), user)
	if err != nil {
		log.Println("User cannot be created ", err.Error())
		return err
	}
	return nil

}

func (u *UserMongo) FindByID(id string) (*models.User, error) {
	var user models.User
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()

	// Преобразуем string в primitive.ObjectID
	objID, err := primitive.ObjectIDFromHex(id)
	if err != nil {
		log.Printf("Invalid ID format: %v", err)
		return nil, fmt.Errorf("invalid id format: %v", err)
	}

	err = u.db.FindOne(ctx, bson.M{
		"_id": objID, // Используем "_id" вместо "id"
	}).Decode(&user)
	if err != nil {
		log.Printf("User cannot be found by id %s: %v", id, err)
		return nil, err
	}

	return &user, nil
}
func (u *UserMongo) FindByEmail(email string) (*models.User, error) {
	var user models.User // Инициализируем как структуру, а не указатель
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()

	err := u.db.FindOne(ctx, bson.M{
		"email": email,
	}).Decode(&user) // Передаем указатель на user
	if err != nil {
		if err == mongo.ErrNoDocuments {

			return nil, fmt.Errorf("user not found")

		}
		log.Println("Error finding user by email:", err.Error())
		return nil, err
	}

	return &user, nil
}

func (u *UserMongo) FindByUsername(username string) (*models.User, error) {
	var user models.User
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()

	err := u.db.FindOne(ctx, bson.M{
		"username": username,
	}).Decode(&user)
	if err != nil {
		if err == mongo.ErrNoDocuments {
			return nil, fmt.Errorf("user not found")
		}
		log.Println("Error finding user by username:", err.Error())
		return nil, err
	}

	return &user, nil
}

func (u *UserMongo) Update(user *models.User) error {
	filter := bson.M{"_id": user.ID}
	update := bson.M{
		"$set": bson.M{
			"email":         user.Email,
			"username":      user.Username,
			"password_hash": user.HashedPassword,
			"registered_at": user.CreatedAt,
		},
	}

	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()

	result, err := u.db.UpdateOne(ctx, filter, update)
	if err != nil {
		log.Printf("Error updating user with ID %s: %v", user.ID.Hex(), err)
		return err
	}

	if result.MatchedCount == 0 {
		return fmt.Errorf("no user found with ID %s", user.ID.Hex())
	}

	return nil
}

func (u *UserMongo) Delete(id string) error {
	filter := bson.M{"_id": id}
	context, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()

	_, err := u.db.DeleteOne(context, filter)
	if err != nil {
		log.Println("Error deleting user ", err.Error())
		return err
	}
	return nil

}
