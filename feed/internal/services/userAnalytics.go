package services

import (
	"context"
	"feed/internal/domain"
	"feed/storage"
)

type UserAnalyticsService interface {
	UploadAnalytics(ctx context.Context, userID string, analytics *domain.RecieveAnalytics) error
}

type UserAnalyticsServiceImpl struct {
	db storage.UserAnalyticsDB
}

func NewUserAnalyticsService(db storage.UserAnalyticsDB) UserAnalyticsService {
	return &UserAnalyticsServiceImpl{db: db}
}

func (s *UserAnalyticsServiceImpl) UploadAnalytics(ctx context.Context, userID string, analytics *domain.RecieveAnalytics) error {
	userAnalytics, err := s.db.GetUserAnalytics(ctx, userID)
	if err != nil {
		return err
	}

	for _ = range analytics.SavedArticles {
		for _, catName := range domain.Categories {
			userAnalytics.Categories.Increment(catName)
		}
	}

	return s.db.UpdateUserAnalytics(ctx, userID, userAnalytics)
}
