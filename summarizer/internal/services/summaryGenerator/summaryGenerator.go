package summaryGenerator

import (
	"bytes"
	"encoding/json"
	"fmt"
	"io"
	"log"
	"net/http"
	"strings"
	"summarizer/internal/config"
	"summarizer/internal/domain"
	"summarizer/internal/kafka"
	"summarizer/storage"
)

type SummaryGenerator struct {
	yandexConfig *config.YandexConfig
	KafkaService *kafka.KafkaProducer
	db           storage.SummaryStorage
}

func NewSummaryGenerator(yandexConfig *config.YandexConfig, db storage.SummaryStorage, kafkaService *kafka.KafkaProducer) (*SummaryGenerator, error) {
	return &SummaryGenerator{
		yandexConfig: yandexConfig,
		db:           db,
		KafkaService: kafkaService,
	}, nil
}

func (s *SummaryGenerator) GenerateSummary(text string) error {
	op := "edda.summarizer.SummaryGenerator"

	log.Println(op, ";Generating summary for text:", text)
	var message domain.KafkaMessage
	err := json.Unmarshal([]byte(text), &message)
	if err != nil {
		return err
	}

	article, err := s.db.GetArticle(message.ArticleID)
	if err != nil {
		s.KafkaService.SendMessage(op, "Error getting article")
		return err
	}

	summary, category, err := s.sendGPTMessage(article.Text)
	if err != nil {
		s.KafkaService.SendMessage(op, "Error sending GPT message")
		return err
	}

	err = s.db.SetSummary(article.ID, summary, category)
	if err != nil {
		s.KafkaService.SendMessage(op, "Error setting summary")
		return err
	}

	s.KafkaService.SendMessage(op, message.ArticleID)
	return nil
}

func (s *SummaryGenerator) sendGPTMessage(text string) (string, domain.ArticleCategory, error) {

	url := "https://llm.api.cloud.yandex.net/foundationModels/v1/completion"
	body := domain.RequestBody{
		ModelURI: fmt.Sprintf("gpt://%s/yandexgpt-lite", s.yandexConfig.FolderID),
		CompletionOptions: domain.CompletionOptions{
			Stream:      false,
			Temperature: 0.2,
			MaxTokens:   2000,
		},
		Messages: []domain.YandexMessage{
			{
				Role: "system",
				Text: "Ты - профессиональный журналист, который пишет статьи для популярного журнала. Тебе нужно прочитать текст и написать саммари - громкое описание в два предложения, а затем определить категорию статьи. " +
					"Тебе даны категории, необходимо дать им веса в процентах - <important>от 0 до 1, максимум 2 символа после запятой, сумма всех категорий должна быть равна 1</important> " +
					"Категории: Fashion, Politics, Economy, Science, Technology, Sport, Entertainment. " +
					"Ты должен выдавать ответы ТОЛЬКО в json формате следующего вида: {summary: string, category: {Fashion: float32, Politics: float32, Economy: float32, Science: float32, Technology: float32, Sport: float32, Entertainment: float32}}",
			},

			{
				Role: "user",
				Text: text,
			},
		},
	}
	jsonData, err := json.Marshal(body)
	if err != nil {
		return "", domain.ArticleCategory{}, fmt.Errorf("ошибка сериализации запроса: %w", err)
	}

	// Создаем HTTP-запрос
	req, err := http.NewRequest("POST", url, bytes.NewBuffer(jsonData))
	if err != nil {
		return "", domain.ArticleCategory{}, fmt.Errorf("ошибка создания запроса: %w", err)
	}

	// Устанавливаем заголовки
	req.Header.Set("Content-Type", "application/json")
	req.Header.Set("Authorization", "Bearer "+s.yandexConfig.APIKey)
	req.Header.Set("x-folder-id", s.yandexConfig.FolderID)

	// Выполняем запрос
	client := http.DefaultClient

	response, err := client.Do(req)
	if err != nil {
		return "", domain.ArticleCategory{}, fmt.Errorf("ошибка выполнения запроса: %w", err)
	}
	defer response.Body.Close()

	// Проверяем статус ответа
	if response.StatusCode != http.StatusOK {
		bodyBytes, _ := io.ReadAll(response.Body)
		return "", domain.ArticleCategory{}, fmt.Errorf("неуспешный статус ответа: %d, тело: %s", response.StatusCode, string(bodyBytes))
	}

	// Читаем тело ответа
	bodyBytes, err := io.ReadAll(response.Body)
	if err != nil {
		return "", domain.ArticleCategory{}, fmt.Errorf("ошибка чтения ответа: %w", err)
	}

	// Декодируем ответ API
	var apiResp domain.ApiResponse
	if err := json.Unmarshal(bodyBytes, &apiResp); err != nil {
		return "", domain.ArticleCategory{}, fmt.Errorf("ошибка декодирования ответа API: %w", err)
	}

	// Проверяем, что есть альтернативы
	if len(apiResp.Result.Alternatives) == 0 {
		return "", domain.ArticleCategory{}, fmt.Errorf("нет альтернатив в ответе API")
	}

	// Извлекаем текст ответа GPT
	gptText := apiResp.Result.Alternatives[0].Message.Text
	if gptText == "" {
		return "", domain.ArticleCategory{}, fmt.Errorf("пустой текст в ответе GPT")
	}

	// Декодируем текст ответа GPT в ResponseGPT

	fmt.Println(gptText)
	gptText = strings.ReplaceAll(gptText, "```", "")
	var responseBody domain.ResponseGPT
	if err := json.Unmarshal([]byte(gptText), &responseBody); err != nil {
		return "", domain.ArticleCategory{}, fmt.Errorf("ошибка декодирования ответа GPT: %w", err)
	}

	// Проверяем, что саммари не пустое
	if responseBody.Summary == "" {
		return "", domain.ArticleCategory{}, fmt.Errorf("пустое саммари в ответе")
	}

	return responseBody.Summary, responseBody.Category, nil

}
