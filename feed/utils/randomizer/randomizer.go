package randomizer

import (
	"context"
	"feed/internal/domain"

	"math/rand"
)

type Randomizer interface {
	GetRandomArticles(ctx context.Context, articles []domain.Article) ([]domain.Article, error)
}

type RandomizerImpl struct {
}

func NewRandomizer() Randomizer {
	return &RandomizerImpl{}
}

func (r *RandomizerImpl) GetRandomArticles(ctx context.Context, articles []domain.Article) ([]domain.Article, error) {
	rand.Shuffle(len(articles), func(i, j int) {
		articles[i], articles[j] = articles[j], articles[i]
	})
	var result []domain.Article
	result = append(result, articles[:10]...)
	return result, nil
}
