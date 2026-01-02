package delivery

import (
	"feed/internal/domain"
	"log"
	"net/http"
	"strings"
	"time"

	"github.com/gin-gonic/gin"
	"github.com/golang-jwt/jwt"
)

func (s *Server) JWTAuthMiddleware() gin.HandlerFunc {
	return func(c *gin.Context) {
		if c.Request.Method == "OPTIONS" {
			c.Next()
			return
		}

		authHeader := c.GetHeader("Authorization")
		if authHeader == "" {
			c.AbortWithStatusJSON(http.StatusUnauthorized, gin.H{"error": "нет заголовка Authorization"})
			return
		}

		parts := strings.Fields(authHeader)
		if len(parts) != 2 || strings.ToLower(parts[0]) != "bearer" {
			c.AbortWithStatusJSON(http.StatusUnauthorized, gin.H{"error": "некорректный формат Authorization"})
			return
		}

		tokenStr := parts[1]
		claims := &domain.Claims{}

		token, err := jwt.ParseWithClaims(tokenStr, claims, func(t *jwt.Token) (interface{}, error) {
			if _, ok := t.Method.(*jwt.SigningMethodHMAC); !ok {
				return nil, jwt.ErrSignatureInvalid
			}
			return []byte(s.cfg.JWTConfig.Secret), nil
		})
		if err != nil {
			log.Printf("JWT parse error: %v", err)
			c.AbortWithStatusJSON(http.StatusUnauthorized, gin.H{"error": "не удалось распарсить токен"})
			return
		}
		if !token.Valid {
			c.AbortWithStatusJSON(http.StatusUnauthorized, gin.H{"error": "токен не валиден"})
			return
		}

		// Дополнительная проверка exp (хотя StandardClaims.Valid() уже заебись работает)
		if claims.ExpiresAt != 0 && time.Now().Unix() > claims.ExpiresAt {
			c.AbortWithStatusJSON(http.StatusUnauthorized, gin.H{"error": "токен просрочен"})
			return
		}

		// Всё чисто — клеймы в контекст для хендлеров
		c.Set("user_id", claims.UserID)
		c.Set("service", claims.ServiceName)
		c.Next()
	}
}
