package app

import (
	"auth/internal/config"
	service "auth/internal/service/auth"
	ref "auth/internal/service/jwt"
	kf "auth/internal/service/kafka"
	usr "auth/internal/service/user"
	"auth/storage"
	"fmt"
	"log"
	"net/http"
	"os"
	"time"

	"github.com/gorilla/mux"
	"github.com/rs/cors"
)

var (
	db_uri = os.Getenv("MONGO_URI")
)

type App struct {
}

func NewApp() *App {
	return &App{}
}

func (a *App) Run() error {

	config.MustLoadConfig()

	requiredEnvVars := []string{
		"MONGO_URI", "MONGO_DB_NAME", "JWT_SECRET", "KAFKA_BROKER",
		"USER_COLLECTION", "MONGODB_REFRESH_COLLECTION",
		"GOOGLE_CLIENT_ID", "GOOGLE_CLIENT_SECRET", "GOOGLE_REDIRECT_URL",
		"YANDEX_CLIENT_ID", "YANDEX_CLIENT_SECRET", "YANDEX_REDIRECT_URL",
		"APPLE_CLIENT_ID", "APPLE_CLIENT_SECRET", "APPLE_REDIRECT_URL",
		"MOBILE_CALLBACK_SCHEME",
	}
	for _, env := range requiredEnvVars {
		fmt.Println(env, os.Getenv(env))
		if os.Getenv(env) == "" {
			return fmt.Errorf("переменная окружения %s не установлена", env)
		}
	}

	mongo, err := storage.NewConnection(db_uri)
	if err != nil {
		return fmt.Errorf("error connecting to MongoDB: %w", err)
	}
	kafka, err := kf.NewKafkaProducer()
	if err != nil {
		return fmt.Errorf("error creating Kafka producer: %w", err)
	}

	usersDB := usr.NewUserMongo(mongo)
	refreshDB := ref.NewRefreshMongo(mongo)

	authService := service.NewAuthService(
		usersDB, refreshDB, kafka,
	)
	r := mux.NewRouter()

	// Сервисные эндпоинты
	r.HandleFunc("/register", authService.RegisterHandler).Methods("POST")
	r.HandleFunc("/login", authService.LoginHandler).Methods("POST")

	// OAuth endpoints: редирект и callback
	r.HandleFunc("/auth/{provider}", authService.OauthRedirectHandler).Methods("GET")
	r.HandleFunc("/auth/{provider}/callback", authService.OauthCallbackHandler).Methods("GET")

	// Остальные эндпоинты
	r.HandleFunc("/validate", authService.ValidateHandler).Methods("POST")
	r.HandleFunc("/logout", authService.LogoutHandler).Methods("POST")
	r.HandleFunc("/refresh", authService.RefreshHandler).Methods("POST")

	r.HandleFunc("/forgot-password", authService.ForgotPasswordHandler).Methods("POST")
	r.HandleFunc("/reset-password", authService.ResetPasswordHandler).Methods("POST")
	r.HandleFunc("/change-password", authService.ChangePasswordHandler).Methods("POST")
	// Включаем CORS для поддержки запросов с фронтенда
	c := cors.New(cors.Options{
		AllowedOrigins: []string{"*"},
		AllowedMethods: []string{"GET", "POST", "PUT", "DELETE", "OPTIONS"},
		AllowedHeaders: []string{"Authorization", "Content-Type"},
	})
	handler := c.Handler(r)

	srv := &http.Server{
		Handler:      handler,
		Addr:         "0.0.0.0:8080",
		WriteTimeout: 15 * time.Second,
		ReadTimeout:  15 * time.Second,
	}
	fmt.Println("Сервер запущен на порту 8080")
	log.Fatal(srv.ListenAndServe())

	return nil
}
