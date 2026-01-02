package services

import (
	"context"
	"feed/internal/domain"
	"feed/storage"
	"feed/utils/randomizer"
)

type FeedGeneratorService interface {
	GenerateFeed(ctx context.Context, userID string) (*domain.FeedGeneratorResponse, error)
}

type FeedGeneratorServiceImpl struct {
	db storage.FeedGeneratorDB
}

func NewFeedGeneratorService(db storage.FeedGeneratorDB) FeedGeneratorService {
	return &FeedGeneratorServiceImpl{db: db}
}

func (s *FeedGeneratorServiceImpl) GenerateFeed(ctx context.Context, userID string) (*domain.FeedGeneratorResponse, error) {
	articles, err := s.db.GetRandomArticles(ctx, userID)
	if err != nil {
		return nil, err
	}

	randomizer := randomizer.NewRandomizer()
	articles, err = randomizer.GetRandomArticles(ctx, articles)
	if err != nil {
		return nil, err
	}

	return &domain.FeedGeneratorResponse{
		Articles: articles,
	}, nil
}
