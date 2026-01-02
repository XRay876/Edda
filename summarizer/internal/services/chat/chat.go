package chat

import (
	"bytes"
	"context"
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"strings"
	"summarizer/internal/config"
	"summarizer/internal/domain"
	"summarizer/storage"
	"time"

	"go.mongodb.org/mongo-driver/bson/primitive"
)

type Chat struct {
	db             storage.ChatStorage
	articleStorage storage.SummaryStorage

	yandexConfig *config.YandexConfig
}

func NewChat(db storage.ChatStorage, articleStorage storage.SummaryStorage, yandexConfig *config.YandexConfig) *Chat {
	return &Chat{db: db, articleStorage: articleStorage, yandexConfig: yandexConfig}
}

func (c *Chat) GetOrCreateUserChat(userID string, articleID string) (*domain.Chat, error) {
	ctx := context.Background()

	chat, err := c.db.GetOrCreateUserChat(ctx, userID, articleID)
	if err != nil {
		return nil, err
	}

	return chat, nil
}

func (c *Chat) SendMessage(userID string, articleID string, message string) (*domain.ResponseGPTForQuestion, error) {
	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()

	chat, err := c.db.GetOrCreateUserChat(ctx, userID, articleID)
	if err != nil {
		return nil, err
	}

	newMessage := domain.Message{
		ID:      primitive.NewObjectID().Hex(),
		Content: message,
	}

	article, err := c.articleStorage.GetArticle(articleID)
	if err != nil {
		return nil, err
	}

	err = c.db.AddMessage(ctx, chat.ID, &newMessage)
	if err != nil {
		return nil, err
	}

	response, err := c.sendGPTMessage(message, article.Text)
	if err != nil {
		return nil, err
	}

	return &response, nil
}

func (c *Chat) sendGPTMessage(text string, articleText string) (domain.ResponseGPTForQuestion, error) {
	url := "https://llm.api.cloud.yandex.net/foundationModels/v1/completion"
	body := domain.RequestBody{
		ModelURI: fmt.Sprintf("gpt://%s/yandexgpt-lite", c.yandexConfig.FolderID),
		CompletionOptions: domain.CompletionOptions{
			Stream:      false,
			Temperature: 0.2,
			MaxTokens:   2000,
		},
		Messages: []domain.YandexMessage{
			{
				Role: "system",
				Text: "Ты - профессиональный журналист, который пишет статьи для популярного журнала. Тебе нужно прочитать текст и отвечать на вопросы пользователя. " +
					"\nТы должен выдавать ответы ТОЛЬКО в json формате следующего вида: {answer: string}." +
					"\nТекст статьи: " + articleText,
			},

			{
				Role: "user",
				Text: text,
			},
		},
	}
	jsonData, err := json.Marshal(body)
	if err != nil {
		return domain.ResponseGPTForQuestion{}, fmt.Errorf("ошибка сериализации запроса: %w", err)
	}

	// Создаем HTTP-запрос
	req, err := http.NewRequest("POST", url, bytes.NewBuffer(jsonData))
	if err != nil {
		return domain.ResponseGPTForQuestion{}, fmt.Errorf("ошибка создания запроса: %w", err)
	}

	// Устанавливаем заголовки
	req.Header.Set("Content-Type", "application/json")
	req.Header.Set("Authorization", "Bearer "+c.yandexConfig.APIKey)
	req.Header.Set("x-folder-id", c.yandexConfig.FolderID)

	// Выполняем запрос
	client := http.DefaultClient

	response, err := client.Do(req)
	if err != nil {
		return domain.ResponseGPTForQuestion{}, fmt.Errorf("ошибка выполнения запроса: %w", err)
	}
	defer response.Body.Close()

	// Проверяем статус ответа
	if response.StatusCode != http.StatusOK {
		bodyBytes, _ := io.ReadAll(response.Body)
		return domain.ResponseGPTForQuestion{}, fmt.Errorf("неуспешный статус ответа: %d, тело: %s", response.StatusCode, string(bodyBytes))
	}

	// Читаем тело ответа
	bodyBytes, err := io.ReadAll(response.Body)
	if err != nil {
		return domain.ResponseGPTForQuestion{}, fmt.Errorf("ошибка чтения ответа: %w", err)
	}

	// Декодируем ответ API
	var apiResp domain.ApiResponse
	if err := json.Unmarshal(bodyBytes, &apiResp); err != nil {
		return domain.ResponseGPTForQuestion{}, fmt.Errorf("ошибка декодирования ответа API: %w", err)
	}

	// Проверяем, что есть альтернативы
	if len(apiResp.Result.Alternatives) == 0 {
		return domain.ResponseGPTForQuestion{}, fmt.Errorf("нет альтернатив в ответе API")
	}

	// Извлекаем текст ответа GPT
	gptText := apiResp.Result.Alternatives[0].Message.Text
	if gptText == "" {
		return domain.ResponseGPTForQuestion{}, fmt.Errorf("пустой текст в ответе GPT")
	}

	// Декодируем текст ответа GPT в ResponseGPT

	fmt.Println(gptText)
	gptText = strings.ReplaceAll(gptText, "```", "")
	var responseBody domain.ResponseGPTForQuestion
	if err := json.Unmarshal([]byte(gptText), &responseBody); err != nil {
		return domain.ResponseGPTForQuestion{}, fmt.Errorf("ошибка декодирования ответа GPT: %w", err)
	}

	// Проверяем, что саммари не пустое
	if responseBody.Answer == "" {
		return domain.ResponseGPTForQuestion{}, fmt.Errorf("пустое саммари в ответе")
	}

	return responseBody, nil

}
