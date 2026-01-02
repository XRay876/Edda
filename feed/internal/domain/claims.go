package domain

import (
	"github.com/golang-jwt/jwt"
)

type Claims struct {
	UserID      string `json:"user_id"`
	ServiceName string `json:"service"`
	jwt.StandardClaims
}
