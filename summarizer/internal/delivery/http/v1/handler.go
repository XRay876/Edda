package delivery

import (
	"bytes"
	"encoding/json"
	"net/http"
	"strings"
	"summarizer/internal/config"
	"summarizer/internal/domain"
	"summarizer/internal/kafka"
	"summarizer/internal/services/chat"

	"github.com/gin-gonic/gin"
)

type Server struct {
	serverConfig *config.ServerConfig
	chatService  *chat.Chat
	KafkaService *kafka.KafkaProducer
}

func NewServer(chatService *chat.Chat, serverConfig *config.ServerConfig, kafkaService *kafka.KafkaProducer) *Server {
	return &Server{chatService: chatService, serverConfig: serverConfig, KafkaService: kafkaService}
}

func (s *Server) InitServer() {
	router := gin.Default()

	protected := router.Group("/api/v1", s.authMiddleware())

	protected.GET("/:postID", s.GetOrCreateUserChat)
	protected.POST("/:postID", s.SendChatMessage)

	router.Run(s.serverConfig.Port)
}

func (s *Server) SendChatMessage(c *gin.Context) {
	op := "edda.chat.SendChatMessage"

	postID := c.Param("postID")
	userID, _ := c.Get("user_id")
	userIDStr := userID.(string)
	message := c.PostForm("message")

	chat, err := s.chatService.SendMessage(userIDStr, postID, message)
	if err != nil {
		s.KafkaService.SendMessage(op, "Error sending message")
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Error sending message"})
		return
	}

	c.JSON(http.StatusOK, chat)
}

func (s *Server) GetOrCreateUserChat(c *gin.Context) {
	op := "edda.chat.GetOrCreateUserChat"

	userID, _ := c.Get("user_id")
	userIDStr := userID.(string)
	articleID := c.Param("articleID")

	chat, err := s.chatService.GetOrCreateUserChat(userIDStr, articleID)
	if err != nil {
		s.KafkaService.SendMessage(op, "Error getting or creating user chat")
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Error getting or creating user chat"})
		return
	}

	c.JSON(http.StatusOK, chat)
}

func (s *Server) authMiddleware() gin.HandlerFunc {
	return func(c *gin.Context) {
		op := "edda.chat.authMiddleware"

		token := c.GetHeader("Authorization")
		if token == "" {
			s.KafkaService.SendMessage(op, "Unauthorized")
			c.JSON(http.StatusUnauthorized, gin.H{"error": "Unauthorized"})
			c.Abort()
			return
		}
		parts := strings.Split(token, " ")
		if len(parts) != 2 || parts[0] != "Bearer" {
			s.KafkaService.SendMessage(op, "Invalid token format")
			c.JSON(http.StatusUnauthorized, gin.H{"error": "Invalid token format"})
			c.Abort()
			return
		}
		reqBody, _ := json.Marshal(map[string]string{"token": parts[1]})

		resp, err := http.Post(domain.ValidationURL+"/validate", "application/json", bytes.NewBuffer(reqBody))
		if err != nil {
			s.KafkaService.SendMessage(op, "Validation service unavailable")
			c.JSON(http.StatusInternalServerError, gin.H{"error": "Validation service unavailable"})
			c.Abort()
			return
		}
		defer resp.Body.Close()

		var validationResp domain.ValidationResponse
		if err := json.NewDecoder(resp.Body).Decode(&validationResp); err != nil {
			s.KafkaService.SendMessage(op, "Invalid validation response")
			c.JSON(http.StatusInternalServerError, gin.H{"error": "Invalid validation response"})
			c.Abort()
			return
		}

		if !validationResp.Valid {
			s.KafkaService.SendMessage(op, "Unauthorized")
			c.JSON(http.StatusUnauthorized, gin.H{"error": validationResp.Error})
			c.Abort()
			return
		}
		if validationResp.Service != domain.AuthServiceName {
			s.KafkaService.SendMessage(op, "Invalid service")
			c.JSON(http.StatusUnauthorized, gin.H{"error": "Invalid service"})
			c.Abort()
			return
		}
		s.KafkaService.SendMessage(op, "token validated successfully")
		c.Set("user_id", validationResp.UserID)
		c.Next()
	}
}
