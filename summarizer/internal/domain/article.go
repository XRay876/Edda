package domain

type ArticleCategory struct {
	Fashion       float32 `json:"fashion"`
	Politics      float32 `json:"politics"`
	Economy       float32 `json:"economy"`
	Science       float32 `json:"science"`
	Technology    float32 `json:"technology"`
	Sport         float32 `json:"sport"`
	Entertainment float32 `json:"entertainment"`
}

type Article struct {
	ID       string          `bson:"_id"`
	Text     string          `bson:"text"`
	Category ArticleCategory `bson:"category"`
	Summary  string          `bson:"summary"`
}
