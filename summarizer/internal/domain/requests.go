package domain

type KafkaMessage struct {
	ArticleID string `json:"article_id"`
}

type ResponseGPT struct {
	Summary  string          `json:"summary"`
	Category ArticleCategory `json:"category"`
}

type ResponseGPTForQuestion struct {
	Answer string `json:"answer"`
}

type ApiResponse struct {
	Result struct {
		Alternatives []struct {
			Message struct {
				Role string `json:"role"`
				Text string `json:"text"`
			} `json:"message"`
			Status string `json:"status"`
		} `json:"alternatives"`
		Usage struct {
			CompletionTokens string `json:"completionTokens"`
			ModelVersion     string `json:"modelVersion"`
		} `json:"usage"`
	} `json:"result"`
}

type ValidationResponse struct {
	Valid   bool   `json:"valid"`
	UserID  string `json:"user_id"`
	Service string `json:"service_name"`
	Error   string `json:"error,omitempty"`
}
