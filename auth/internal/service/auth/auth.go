package service

import (
	ref "auth/internal/service/jwt"
	kaf "auth/internal/service/kafka"
	service "auth/internal/service/user"
	"auth/models"
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"log"
	"net/http"
	"net/url"
	"os"
	"strings"
	"time"

	"github.com/golang-jwt/jwt"
	"github.com/google/uuid"
	"github.com/gorilla/mux"
	"go.mongodb.org/mongo-driver/bson/primitive"
	"golang.org/x/crypto/bcrypt"
	"golang.org/x/oauth2"
	"golang.org/x/oauth2/google"
)

var (
	jwtSecret    = os.Getenv("JWT_SECRET")
	oauthConfigs = map[string]*oauth2.Config{}

	yandexEndpoint = oauth2.Endpoint{
		AuthURL:  "https://oauth.yandex.com/authorize",
		TokenURL: "https://oauth.yandex.com/token",
	}
	appleEndpoint = oauth2.Endpoint{
		AuthURL:  "https://appleid.apple.com/auth/authorize",
		TokenURL: "https://appleid.apple.com/auth/token",
	}

	mobileCallbackScheme = os.Getenv("MOBILE_CALLBACK_SCHEME")
)

type AuthService struct {
	UserService service.UsersDB

	RefreshService ref.RefreshDB
	KafkaService   *kaf.KafkaProducer
}

func NewAuthService(uService service.UsersDB, refService ref.RefreshDB, kfService *kaf.KafkaProducer) *AuthService {

	oauthConfigs["google"] = &oauth2.Config{
		ClientID:     os.Getenv("GOOGLE_CLIENT_ID"),
		ClientSecret: os.Getenv("GOOGLE_CLIENT_SECRET"),
		RedirectURL:  os.Getenv("GOOGLE_REDIRECT_URL"), // Например, "http://localhost:8080/auth/google/callback"
		Scopes:       []string{"https://www.googleapis.com/auth/userinfo.email"},
		Endpoint:     google.Endpoint,
	}
	oauthConfigs["yandex"] = &oauth2.Config{
		ClientID:     os.Getenv("YANDEX_CLIENT_ID"),
		ClientSecret: os.Getenv("YANDEX_CLIENT_SECRET"),
		RedirectURL:  os.Getenv("YANDEX_REDIRECT_URL"),
		Scopes:       []string{"login:email"},
		Endpoint:     yandexEndpoint,
	}
	oauthConfigs["apple"] = &oauth2.Config{
		ClientID:     os.Getenv("APPLE_CLIENT_ID"),
		ClientSecret: os.Getenv("APPLE_CLIENT_SECRET"), // В production необходимо генерировать JWT для Apple
		RedirectURL:  os.Getenv("APPLE_REDIRECT_URL"),
		Scopes:       []string{"email", "name"},
		Endpoint:     appleEndpoint,
	}
	return &AuthService{
		UserService:    uService,
		RefreshService: refService,
		KafkaService:   kfService,
	}
}

func (a *AuthService) generateAccessToken(user *models.User) (string, error) {
	claims := jwt.MapClaims{
		"user_id": user.ID.Hex(),
		"email":   user.Email,
		"exp":     time.Now().Add(15 * time.Minute).Unix(),
		"service": "nexoqore.auth",
	}
	token := jwt.NewWithClaims(jwt.SigningMethodHS256, claims)
	return token.SignedString([]byte(jwtSecret))
}

func (a *AuthService) generateRefreshToken(user *models.User) (string, error) {
	claims := jwt.MapClaims{
		"user_id": user.ID.Hex(),
		"email":   user.Email,
		"exp":     time.Now().Add(7 * 24 * time.Hour).Unix(),
		"service": "nexoqore.auth",
	}
	tokenObj := jwt.NewWithClaims(jwt.SigningMethodHS256, claims)
	tokenString, err := tokenObj.SignedString([]byte(jwtSecret))
	if err != nil {
		return "", err
	}
	record := models.RefreshTokenRecord{
		Token:     tokenString,
		UserID:    user.ID,
		ExpiresAt: time.Now().Add(7 * 24 * time.Hour),
	}

	err = a.RefreshService.Create(&record)
	if err != nil {
		return "", err
	}

	return tokenString, nil
}

func (a *AuthService) registerUser(user *models.User) error {
	if err := a.UserService.Create(user); err != nil {
		log.Println("Ошибка создания пользователя ", err.Error())
		return err
	}

	return nil
}

func (a *AuthService) tokenGeneration(user *models.User) (*models.TokenResponse, error) {
	accessToken, err := a.generateAccessToken(user)
	if err != nil {
		log.Println("Error token generating: ", err)
		return nil, err
	}
	refreshToken, err := a.generateRefreshToken(user)
	if err != nil {
		log.Println("Error token generating: ", err)
		return nil, err
	}

	resp := models.TokenResponse{
		AccessToken:  accessToken,
		RefreshToken: refreshToken,
	}
	return &resp, nil
}

func (a *AuthService) RegisterHandler(w http.ResponseWriter, r *http.Request) {
	op := "nexqore.auth.register"

	var creds models.Credentials
	if err := json.NewDecoder(r.Body).Decode(&creds); err != nil {
		a.KafkaService.SendMessage(op, "register failed: bad request")
		http.Error(w, "Bad request", http.StatusBadRequest)
		return
	}
	if _, err := a.UserService.FindByEmail(creds.Email); err == nil {
		a.KafkaService.SendMessage(op, "register failed: email exists")
		http.Error(w, "User with this email exists", http.StatusConflict)
		return
	}

	if _, err := a.UserService.FindByUsername(creds.Username); err == nil {
		a.KafkaService.SendMessage(op, "register failed: username exists")
		http.Error(w, "User with this username exists", http.StatusConflict)
		return
	}

	if creds.Email == "" || creds.Username == "" || creds.Password == "" {
		a.KafkaService.SendMessage(op, "register failed: bad request")
		http.Error(w, "Bad request", http.StatusBadRequest)
		return
	}

	hashedPassword, err := bcrypt.GenerateFromPassword([]byte(creds.Password), bcrypt.DefaultCost)
	if err != nil {
		a.KafkaService.SendMessage(op, "register failed: error hashing password")
		http.Error(w, "Error hashing password", http.StatusInternalServerError)
		return
	}

	newUser := models.User{
		ID:             primitive.NewObjectID(),
		Email:          creds.Email,
		Username:       creds.Username,
		HashedPassword: string(hashedPassword),
		CreatedAt:      time.Now(),
	}

	if err := a.registerUser(&newUser); err != nil {
		a.KafkaService.SendMessage(op, "register failed: user cannot be created")
		http.Error(w, "register failed: user cannot be created", http.StatusInternalServerError)
		return
	}

	// resp, err := a.tokenGeneration(&newUser)
	// if err != nil {
	// 	a.KafkaService.SendMessage(op, "error generating token")
	// 	http.Error(w, "Error generating tokens", http.StatusInternalServerError)
	// 	return
	// }

	if err := a.KafkaService.SendMessage(op, "User created:"+newUser.ID.Hex()); err != nil {
		log.Printf("Kafka error: %v", err)
	}
	// w.Header().Set("Content-Type", "application/json")
	// json.NewEncoder(w).Encode(resp)
	json.NewEncoder(w).Encode(newUser)
}

func (a *AuthService) LoginHandler(w http.ResponseWriter, r *http.Request) {
	op := "nexqore.auth.login"

	var creds models.Credentials

	if err := json.NewDecoder(r.Body).Decode(&creds); err != nil {
		a.KafkaService.SendMessage(op, "Bad request")
		http.Error(w, "Bad request", http.StatusBadRequest)
		return
	}

	if creds.Email == "" && creds.Username == "" || creds.Password == "" {
		a.KafkaService.SendMessage(op, "Bad request")
		http.Error(w, "Bad request", http.StatusBadRequest)
		return
	}

	var user *models.User
	var err error

	if creds.Email != "" {
		user, err = a.UserService.FindByEmail(creds.Email)
		if err != nil {
			a.KafkaService.SendMessage(op, "User not found")
			http.Error(w, "User not found", http.StatusNotFound)
			return
		}
	} else {
		user, err = a.UserService.FindByUsername(creds.Username)
		if err != nil {
			a.KafkaService.SendMessage(op, "User not found")
			http.Error(w, "User not found", http.StatusNotFound)
			return
		}
	}

	if err := bcrypt.CompareHashAndPassword([]byte(user.HashedPassword), []byte(creds.Password)); err != nil {
		http.Error(w, "Wrong login or password", http.StatusUnauthorized)
		return
	}
	resp, err := a.tokenGeneration(user)
	if err != nil {
		a.KafkaService.SendMessage(op, "error generating token")
		http.Error(w, "Error generating tokens", http.StatusInternalServerError)
		return
	}
	a.KafkaService.SendMessage(op, "User logged in")
	json.NewEncoder(w).Encode(resp)
}

func (a *AuthService) OauthRedirectHandler(w http.ResponseWriter, r *http.Request) {
	op := "nexqore.auth.oauth.redirect"

	vars := mux.Vars(r)
	provider := vars["provider"]
	config, ok := oauthConfigs[provider]
	if !ok {
		a.KafkaService.SendMessage(op, "wrong provider")
		http.Error(w, "Wrong provider", http.StatusBadRequest)
		return
	}

	// state := "state-token"
	// url := config.AuthCodeURL(state, oauth2.AccessTypeOffline)
	// http.Redirect(w, r, url, http.StatusTemporaryRedirect)
	// a.KafkaService.SendMessage(op, "oauth redirect successful")
	flow := r.URL.Query().Get("flow")
	if flow != "app" {
		flow = "web"
	}

	state := fmt.Sprintf("%s:%s", flow, uuid.New().String())

	authURL := config.AuthCodeURL(state, oauth2.AccessTypeOffline)
	http.Redirect(w, r, authURL, http.StatusTemporaryRedirect)
	a.KafkaService.SendMessage(op, "oauth redirect successful")
}

// func (a *AuthService) OauthCallbackHandler(w http.ResponseWriter, r *http.Request) {
// 	op := "nexqore.auth.oauth.callback"

// 	vars := mux.Vars(r)
// 	provider := vars["provider"]
// 	config, ok := oauthConfigs[provider]
// 	if !ok {
// 		a.KafkaService.SendMessage(op, "wrong provider")
// 		http.Error(w, "Wrong provider", http.StatusBadRequest)
// 		return
// 	}
// 	code := r.URL.Query().Get("code")
// 	if code == "" {
// 		a.KafkaService.SendMessage(op, "no auth code")
// 		http.Error(w, "No auth code", http.StatusBadRequest)
// 		return
// 	}

// 	// Обмен кода на токен
// 	token, err := config.Exchange(context.Background(), code)
// 	if err != nil {
// 		a.KafkaService.SendMessage(op, "Error code exchange")
// 		http.Error(w, fmt.Sprintf("Error code exchange: %v", err), http.StatusInternalServerError)
// 		return
// 	}

// 	// Получаем email пользователя через API провайдера
// 	email, err := a.fetchUserEmail(provider, token)
// 	if err != nil {
// 		a.KafkaService.SendMessage(op, "Error fetching user email")
// 		http.Error(w, fmt.Sprintf("Error fetching email: %v", err), http.StatusInternalServerError)
// 		return
// 	}

// 	// Проверяем, существует ли пользователь
// 	existingUser, err := a.UserService.FindByEmail(email)
// 	if err == nil {
// 		// Пользователь существует — выполняем авторизацию
// 		resp, err := a.tokenGeneration(existingUser)
// 		if err != nil {
// 			a.KafkaService.SendMessage(op, "error generating token")
// 			http.Error(w, "Error generating tokens", http.StatusInternalServerError)
// 			return
// 		}
// 		json.NewEncoder(w).Encode(resp)
// 		a.KafkaService.SendMessage(op, "User logged in through oauth")
// 		return
// 	}

// 	// Пользователь не существует — регистрируем нового
// 	newUser := models.User{
// 		ID:             primitive.NewObjectID(),
// 		Email:          email,
// 		HashedPassword: "", // Для OAuth-пользователей пароль не нужен
// 		CreatedAt:      time.Now(),
// 	}

// 	if err := a.registerUser(&newUser); err != nil {
// 		a.KafkaService.SendMessage(op, "error registering user")
// 		http.Error(w, "Error registering", http.StatusInternalServerError)
// 		return
// 	}

// 	resp, err := a.tokenGeneration(&newUser)
// 	if err != nil {
// 		a.KafkaService.SendMessage(op, "error generating token")
// 		http.Error(w, "Error generating tokens", http.StatusInternalServerError)
// 		return
// 	}

// 	json.NewEncoder(w).Encode(resp)
// 	a.KafkaService.SendMessage(op, "New user registered and logged in through oauth")
// }

func (a *AuthService) OauthCallbackHandler(w http.ResponseWriter, r *http.Request) {
	op := "nexqore.auth.oauth.callback"

	provider := mux.Vars(r)["provider"]
	config, ok := oauthConfigs[provider]
	if !ok {
		a.KafkaService.SendMessage(op, "wrong provider")
		http.Error(w, "Wrong provider", http.StatusBadRequest)
		return
	}

	code := r.URL.Query().Get("code")
	state := r.URL.Query().Get("state") // web:xxxx | app:xxxx
	if code == "" || state == "" {
		a.KafkaService.SendMessage(op, "missing code/state")
		http.Error(w, "Bad request", http.StatusBadRequest)
		return
	}

	// flow = "web"  |  "app"
	flow := strings.SplitN(state, ":", 2)[0]

	// ---------- 1. code -> provider-access-token ----------
	token, err := config.Exchange(context.Background(), code)
	if err != nil {
		a.KafkaService.SendMessage(op, "code exchange error")
		http.Error(w, fmt.Sprintf("Error code exchange: %v", err), http.StatusInternalServerError)
		return
	}

	// ---------- 2. вытаскиваем email ----------
	email, err := a.fetchUserEmail(provider, token)
	if err != nil {
		a.KafkaService.SendMessage(op, "error fetching email")
		http.Error(w, fmt.Sprintf("Error fetching email: %v", err), http.StatusInternalServerError)
		return
	}

	// ---------- 3. ищем / создаём пользователя ----------
	user, findErr := a.UserService.FindByEmail(email)
	if findErr != nil { // не нашли — регистрируем
		user = &models.User{
			ID:        primitive.NewObjectID(),
			Email:     email,
			CreatedAt: time.Now(),
		}
		if err := a.registerUser(user); err != nil {
			a.KafkaService.SendMessage(op, "error registering user")
			http.Error(w, "Error registering", http.StatusInternalServerError)
			return
		}
	}

	// ---------- 4. свои JWT ----------
	tokens, err := a.tokenGeneration(user)
	if err != nil {
		a.KafkaService.SendMessage(op, "error generating tokens")
		http.Error(w, "Error generating tokens", http.StatusInternalServerError)
		return
	}

	// ---------- 5. отдаём результат ----------
	if flow == "app" {
		// Мобильная схема → перехватывается FlutterWebAuth
		redirectURL := fmt.Sprintf("%s://callback?accessToken=%s&refreshToken=%s",
			mobileCallbackScheme,
			url.QueryEscape(tokens.AccessToken),
			url.QueryEscape(tokens.RefreshToken),
		)
		http.Redirect(w, r, redirectURL, http.StatusTemporaryRedirect)
	} else {
		// Web / Postman — обычный JSON
		w.Header().Set("Content-Type", "application/json")
		json.NewEncoder(w).Encode(tokens)
	}

	a.KafkaService.SendMessage(op, fmt.Sprintf("oauth finished (%s)", flow))
}

func (a *AuthService) fetchUserEmail(provider string, token *oauth2.Token) (string, error) {
	client := oauth2.NewClient(context.Background(), oauth2.StaticTokenSource(token))
	var userInfoURL string

	switch provider {
	case "google":
		userInfoURL = "https://www.googleapis.com/oauth2/v3/userinfo"
	case "yandex":
		userInfoURL = "https://login.yandex.ru/info?format=json"
	case "apple":
		if email, ok := token.Extra("email").(string); ok && email != "" {
			return email, nil
		}
		return "", errors.New("email not found in token")
	default:
		return "", errors.New("unsupported provider")
	}

	resp, err := client.Get(userInfoURL)
	if err != nil {
		return "", err
	}
	defer resp.Body.Close()
	body, err := io.ReadAll(resp.Body)
	if err != nil {
		return "", err
	}

	var data map[string]interface{}
	if err := json.Unmarshal(body, &data); err != nil {
		return "", err
	}
	emailRaw, exists := data["email"]
	if !exists {
		return "", errors.New("email not found in user info")
	}
	email, ok := emailRaw.(string)
	if !ok {
		return "", errors.New("invalid email format")
	}
	return email, nil
}
func (a *AuthService) ValidateHandler(w http.ResponseWriter, r *http.Request) {
	op := "nexqore.auth.validate"

	var creds struct {
		Token string `json:"token"`
	}

	if err := json.NewDecoder(r.Body).Decode(&creds); err != nil {
		a.KafkaService.SendMessage(op, "Bad request")
		http.Error(w, "Bad request", http.StatusBadRequest)
		return
	}
	tokenStr := creds.Token

	if tokenStr == "" {
		a.KafkaService.SendMessage(op, "No token")
		http.Error(w, "No token", http.StatusUnauthorized)
		return
	}
	if strings.HasPrefix(tokenStr, "Bearer ") {
		tokenStr = tokenStr[7:]
	}
	token, err := jwt.Parse(tokenStr, func(token *jwt.Token) (interface{}, error) {
		if _, ok := token.Method.(*jwt.SigningMethodHMAC); !ok {
			return nil, errors.New("wrong signing method")
		}
		return []byte(jwtSecret), nil
	})
	if err != nil || !token.Valid {
		log.Println("Error parsing token", err)
		a.KafkaService.SendMessage(op, "Bad token")
		http.Error(w, "Bad token", http.StatusUnauthorized)
		return
	}

	claims, ok := token.Claims.(jwt.MapClaims)
	if !ok {
		a.KafkaService.SendMessage(op, "Invalid token claims")
		http.Error(w, "Invalid token claims", http.StatusUnauthorized)
		return
	}

	userID, userIDOk := claims["user_id"].(string)
	serviceName, serviceOk := claims["service"].(string)

	if !userIDOk || !serviceOk {
		a.KafkaService.SendMessage(op, "Missing required claims in token")
		http.Error(w, "Missing required claims in token", http.StatusUnauthorized)
		return
	}

	if exp, ok := claims["exp"].(float64); ok {
		if time.Now().Unix() > int64(exp) {
			a.KafkaService.SendMessage(op, "Token expired")
			http.Error(w, "Token expired", http.StatusUnauthorized)
			return
		}
	}

	response := map[string]interface{}{
		"service_name": serviceName,
		"user_id":      userID,
		"valid":        true,
	}

	w.Header().Set("Content-Type", "application/json")
	if err := json.NewEncoder(w).Encode(response); err != nil {
		a.KafkaService.SendMessage(op, "Failed to encode response")
		http.Error(w, "Internal server error", http.StatusInternalServerError)
		return
	}

	a.KafkaService.SendMessage(op, "Token validated successfully")
}

func (a *AuthService) LogoutHandler(w http.ResponseWriter, r *http.Request) {
	op := "nexqore.auth.logout"

	var req struct {
		RefreshToken string `json:"refreshToken"`
	}
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil || req.RefreshToken == "" {
		a.KafkaService.SendMessage(op, "Bad request")
		http.Error(w, "Bad request", http.StatusBadRequest)
		return
	}

	if err := a.RefreshService.Delete(req.RefreshToken); err != nil {
		a.KafkaService.SendMessage(op, "Error deleting refresh token")
		http.Error(w, "Error removing refresh token", http.StatusInternalServerError)
		return
	}
	json.NewEncoder(w).Encode(map[string]string{"status": "logged out"})
	a.KafkaService.SendMessage(op, "User logged out")
}

func (a *AuthService) RefreshHandler(w http.ResponseWriter, r *http.Request) {
	op := "nexqore.auth.refresh"

	var req struct {
		RefreshToken string `json:"refreshToken" bson:"refreshToken"`
	}
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil || req.RefreshToken == "" {

		a.KafkaService.SendMessage(op, "Bad request")
		http.Error(w, "Bad request", http.StatusBadRequest)
		return
	}

	record, err := a.RefreshService.Find(req.RefreshToken)
	if err != nil {
		a.KafkaService.SendMessage(op, "Refresh token not found")
		http.Error(w, "Not valide token", http.StatusUnauthorized)
		return
	}

	if time.Now().After(record.ExpiresAt) {
		// Удаляем просроченный токен
		a.KafkaService.SendMessage(op, "Refresh token expired")
		a.RefreshService.Delete(req.RefreshToken)
		http.Error(w, "Refresh-token expired", http.StatusUnauthorized)
		return
	}

	token, err := jwt.Parse(req.RefreshToken, func(token *jwt.Token) (interface{}, error) {
		if _, ok := token.Method.(*jwt.SigningMethodHMAC); !ok {
			return nil, errors.New("недопустимый метод подписи")
		}
		return []byte(jwtSecret), nil
	})
	if err != nil || !token.Valid {
		a.KafkaService.SendMessage(op, "Wrong refresh-token")
		http.Error(w, "Wrong refresh-token", http.StatusUnauthorized)
		return
	}

	claims, ok := token.Claims.(jwt.MapClaims)
	if !ok {
		a.KafkaService.SendMessage(op, "Wrong claims")
		http.Error(w, "Wrong claims", http.StatusUnauthorized)
		return
	}
	userIDStr, ok := claims["user_id"].(string)
	if !ok {
		a.KafkaService.SendMessage(op, "Wrong format user_id")
		http.Error(w, "Wrong format user_id", http.StatusUnauthorized)
		return
	}
	userID, err := primitive.ObjectIDFromHex(userIDStr)
	if err != nil {
		a.KafkaService.SendMessage(op, "Wrong user_id format")
		http.Error(w, "Wrong user_id", http.StatusUnauthorized)
		return
	}

	// Формируем нового access-токен
	user := models.User{
		ID:    userID,
		Email: claims["email"].(string),
	}
	accessToken, err := a.generateAccessToken(&user)
	if err != nil {
		a.KafkaService.SendMessage(op, "Error generating access-token")
		http.Error(w, "Error generating token", http.StatusInternalServerError)
		return
	}
	resp := models.TokenResponse{
		AccessToken:  accessToken,
		RefreshToken: req.RefreshToken, // При необходимости можно обновлять refresh-токен
	}
	json.NewEncoder(w).Encode(resp)
	a.KafkaService.SendMessage(op, "Refresh token refreshed")
}

func (a *AuthService) ForgotPasswordHandler(w http.ResponseWriter, r *http.Request) {
	op := "nexqore.auth.forgot-password"

	var req struct {
		Email string `json:"email"`
	}
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		a.KafkaService.SendMessage(op, "Bad request")
		http.Error(w, "Bad request", http.StatusBadRequest)
		return
	}

	user, err := a.UserService.FindByEmail(req.Email)
	if err != nil {
		a.KafkaService.SendMessage(op, "User not found")
		http.Error(w, "User not found", http.StatusNotFound)
		return
	}

	// Генерируем JWT-токен для сброса пароля
	claims := jwt.MapClaims{
		"user_id": user.ID.Hex(),
		"exp":     time.Now().Add(1 * time.Hour).Unix(),
		"service": "email",
	}
	token := jwt.NewWithClaims(jwt.SigningMethodHS256, claims)
	tokenString, err := token.SignedString([]byte(jwtSecret))
	if err != nil {
		a.KafkaService.SendMessage(op, "Error generating token")
		http.Error(w, "Internal server error", http.StatusInternalServerError)
		return
	}

	// Формируем данные для Kafka
	emailData := struct {
		Email string `json:"email"`
		Token string `json:"token"`
	}{
		Email: req.Email,
		Token: tokenString,
	}
	emailDataJSON, err := json.Marshal(emailData)
	if err != nil {
		a.KafkaService.SendMessage(op, "Error marshaling email data")
		http.Error(w, "Internal server error", http.StatusInternalServerError)
		return
	}

	// Отправляем в Kafka
	emailTopic := "nexqore.auth.email-notifications"
	if err := a.KafkaService.SendMessage(emailTopic, string(emailDataJSON)); err != nil {
		a.KafkaService.SendMessage(op, fmt.Sprintf("Error sending to Kafka: %v", err))
		http.Error(w, "Internal server error", http.StatusInternalServerError)
		return
	}

	a.KafkaService.SendMessage(op, "Reset password request sent to Kafka")
	json.NewEncoder(w).Encode(map[string]string{"message": "Reset password email requested"})
}

func (a *AuthService) ResetPasswordHandler(w http.ResponseWriter, r *http.Request) {
	op := "nexqore.auth.reset-password"

	var req struct {
		Token       string `json:"token"`
		NewPassword string `json:"new_password"`
	}
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		a.KafkaService.SendMessage(op, "Bad request")
		http.Error(w, "Bad request", http.StatusBadRequest)
		return
	}

	// Проверяем JWT-токен
	token, err := jwt.Parse(req.Token, func(token *jwt.Token) (interface{}, error) {
		if _, ok := token.Method.(*jwt.SigningMethodHMAC); !ok {
			return nil, fmt.Errorf("unexpected signing method")
		}
		return []byte(jwtSecret), nil
	})
	if err != nil || !token.Valid {
		a.KafkaService.SendMessage(op, "Invalid or expired token")
		http.Error(w, "Invalid or expired token", http.StatusBadRequest)
		return
	}

	claims, ok := token.Claims.(jwt.MapClaims)
	if !ok {
		a.KafkaService.SendMessage(op, "Invalid token claims")
		http.Error(w, "Invalid token", http.StatusBadRequest)
		return
	}

	userIDStr, ok := claims["user_id"].(string)
	if !ok {
		a.KafkaService.SendMessage(op, "Invalid user_id in token")
		http.Error(w, "Invalid token", http.StatusBadRequest)
		return
	}
	service, ok := claims["service"].(string)
	if !ok || service != "email" {
		a.KafkaService.SendMessage(op, "Invalid service in token")
		http.Error(w, "Invalid token", http.StatusBadRequest)
		return
	}

	userID, err := primitive.ObjectIDFromHex(userIDStr)
	if err != nil {
		a.KafkaService.SendMessage(op, "Invalid user_id format")
		http.Error(w, "Invalid token", http.StatusBadRequest)
		return
	}

	// Находим пользователя
	user, err := a.UserService.FindByID(userID.Hex())
	if err != nil {
		a.KafkaService.SendMessage(op, "User not found")
		http.Error(w, "User not found", http.StatusNotFound)
		return
	}

	// Хешируем новый пароль
	hashedPassword, err := bcrypt.GenerateFromPassword([]byte(req.NewPassword), bcrypt.DefaultCost)
	if err != nil {
		a.KafkaService.SendMessage(op, "Error hashing password")
		http.Error(w, "Internal server error", http.StatusInternalServerError)
		return
	}

	// Обновляем пароль пользователя
	user.HashedPassword = string(hashedPassword)
	if err := a.UserService.Update(user); err != nil {
		a.KafkaService.SendMessage(op, "Error updating password")
		http.Error(w, "Internal server error", http.StatusInternalServerError)
		return
	}

	a.KafkaService.SendMessage(op, "Password reset successful")
	json.NewEncoder(w).Encode(map[string]string{"message": "Password reset successful"})
}

func (a *AuthService) ChangePasswordHandler(w http.ResponseWriter, r *http.Request) {
	op := "nexqore.auth.change-password"

	// 1. извлекаем access-токен из заголовка Authorization
	auth := r.Header.Get("Authorization")
	if !strings.HasPrefix(auth, "Bearer ") {
		a.KafkaService.SendMessage(op, "no bearer token")
		http.Error(w, "Unauthorized", http.StatusUnauthorized)
		return
	}
	tokenStr := strings.TrimPrefix(auth, "Bearer ")

	// 2. валидируем токен и достаём user_id
	token, err := jwt.Parse(tokenStr, func(t *jwt.Token) (interface{}, error) {
		if _, ok := t.Method.(*jwt.SigningMethodHMAC); !ok {
			return nil, fmt.Errorf("unexpected signing method")
		}
		return []byte(jwtSecret), nil
	})
	if err != nil || !token.Valid {
		a.KafkaService.SendMessage(op, "bad token")
		http.Error(w, "Unauthorized", http.StatusUnauthorized)
		return
	}
	claims, ok := token.Claims.(jwt.MapClaims)
	if !ok {
		http.Error(w, "Unauthorized", http.StatusUnauthorized)
		return
	}
	userIDStr, _ := claims["user_id"].(string)

	// 3. читаем тело запроса
	var body struct {
		CurrentPassword string `json:"current_password"`
		NewPassword     string `json:"new_password"`
	}
	if err := json.NewDecoder(r.Body).Decode(&body); err != nil ||
		body.CurrentPassword == "" || body.NewPassword == "" {
		http.Error(w, "Bad request", http.StatusBadRequest)
		return
	}

	// 4. получаем пользователя
	user, err := a.UserService.FindByID(userIDStr)
	if err != nil {
		http.Error(w, "User not found", http.StatusNotFound)
		return
	}

	// 5. сверяем старый пароль
	if bcrypt.CompareHashAndPassword([]byte(user.HashedPassword),
		[]byte(body.CurrentPassword)) != nil {
		http.Error(w, "Wrong password", http.StatusUnauthorized)
		return
	}

	// 6. хешируем новый пароль и сохраняем
	hash, _ := bcrypt.GenerateFromPassword([]byte(body.NewPassword), bcrypt.DefaultCost)
	user.HashedPassword = string(hash)
	if err := a.UserService.Update(user); err != nil {
		http.Error(w, "Failed to update password", http.StatusInternalServerError)
		return
	}

	a.KafkaService.SendMessage(op, "password changed")
	json.NewEncoder(w).Encode(map[string]string{"status": "ok"})
}
