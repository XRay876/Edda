package delivery

import (
	"context"
	"feed/internal/config"
	"feed/internal/domain"
	"feed/pkg/kafka"
	"log"
	"net/http"
	"time"

	"feed/internal/services"

	"github.com/gin-contrib/cors"
	"github.com/gin-gonic/gin"
)

type Server struct {
	cfg *config.Config

	userAnalyticsService services.UserAnalyticsService
	feedGeneratorService services.FeedGeneratorService
	KafkaService         *kafka.KafkaProducer
}

func NewServer(cfg *config.Config, userAnalyticsService services.UserAnalyticsService, feedGeneratorService services.FeedGeneratorService, kafkaService *kafka.KafkaProducer) *Server {
	return &Server{
		cfg:                  cfg,
		userAnalyticsService: userAnalyticsService,
		feedGeneratorService: feedGeneratorService,
		KafkaService:         kafkaService,
	}
}

func (s *Server) Run() error {
	router := gin.Default()

	router.Use(cors.New(cors.Config{
		AllowOrigins:     []string{"*"},
		AllowMethods:     []string{"GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"},
		AllowHeaders:     []string{"Authorization", "Content-Type"},
		ExposeHeaders:    []string{"Content-Length"},
		AllowCredentials: false,
		MaxAge:           12 * time.Hour,
	}))

	router.OPTIONS("/*path", func(c *gin.Context) {
		c.Header("Access-Control-Allow-Origin", "*")
		c.Header("Access-Control-Allow-Methods", "GET,POST,PUT,PATCH,DELETE,OPTIONS")
		c.Header("Access-Control-Allow-Headers", "Authorization,Content-Type")
		c.Status(http.StatusNoContent)
	})

	api := router.Group("/api/v1")
	api.Use(s.JWTAuthMiddleware())
	api.GET("/generate-feed", s.GenerateFeed)
	api.POST("/generate-feed", s.GenerateFeedWithAnalytics)

	return router.Run(":" + s.cfg.ServerConfig.Port)
}

func (s *Server) GenerateFeed(c *gin.Context) {
	op := "edda.feed.GenerateFeed"

	log.Println("Generating feed")
	userID, ok := c.Get("user_id")
	if !ok {
		s.KafkaService.SendMessage(op, "User ID not found in context")
		c.JSON(http.StatusUnauthorized, gin.H{"error": "User ID not found in context"})
		return
	}

	userIDStr, ok := userID.(string)
	if !ok {
		s.KafkaService.SendMessage(op, "User ID is not a string")
		c.JSON(http.StatusUnauthorized, gin.H{"error": "User ID is not a string"})
		return
	}

	feed, err := s.feedGeneratorService.GenerateFeed(context.Background(), userIDStr)
	if err != nil {
		s.KafkaService.SendMessage(op, "Error generating feed")
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Error generating feed"})
		return
	}

	c.JSON(http.StatusOK, feed)

}

func (s *Server) GenerateFeedWithAnalytics(c *gin.Context) {
	op := "edda.feed.GenerateFeedWithAnalytics"

	userID, ok := c.Get("user_id")
	if !ok {
		s.KafkaService.SendMessage(op, "User ID not found in context")
		c.JSON(http.StatusUnauthorized, gin.H{"error": "User ID not found in context"})
		return
	}

	userIDStr, ok := userID.(string)
	if !ok {
		s.KafkaService.SendMessage(op, "User ID is not a string")
		c.JSON(http.StatusUnauthorized, gin.H{"error": "User ID is not a string"})
		return
	}

	// parse body to recieveAnalytics
	var recieveAnalytics domain.RecieveAnalytics
	if err := c.ShouldBindJSON(&recieveAnalytics); err != nil {
		s.KafkaService.SendMessage(op, "Error binding JSON")
		c.JSON(http.StatusBadRequest, gin.H{"error": "Error binding JSON"})
		return
	}

	err := s.userAnalyticsService.UploadAnalytics(context.Background(), userIDStr, &recieveAnalytics)
	if err != nil {
		s.KafkaService.SendMessage(op, "Error updating user analytics")
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Error updating user analytics"})
	}

	// generate feed

	feed, err := s.feedGeneratorService.GenerateFeed(context.Background(), userIDStr)
	if err != nil {
		s.KafkaService.SendMessage(op, "Error generating feed")
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Error generating feed"})
		return
	}

	c.JSON(http.StatusOK, feed)
}
