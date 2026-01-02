package domain

var (
	Categories = []string{
		"fashion",
		"politics",
		"economy",
		"science",
		"technology",
		"sport",
		"entertainment",
	}
)

type FeedGeneratorResponse struct {
	Articles []Article `json:"articles"`
}

type Article struct {
	ID       string   `json:"id" bson:"_id"`
	Title    string   `json:"title" bson:"title"`
	Summary  string   `json:"summary" bson:"summary"`
	VideoURL string   `json:"video_url" bson:"video_url"`
	Content  string   `json:"content" bson:"content"`
	Category Category `json:"-" bson:"category"`
	IsLiked  bool     `json:"is_liked" bson:"is_liked"`
}

type Category struct {
	Fashion       float32 `json:"fashion"`
	Politics      float32 `json:"politics"`
	Economy       float32 `json:"economy"`
	Science       float32 `json:"science"`
	Technology    float32 `json:"technology"`
	Sport         float32 `json:"sport"`
	Entertainment float32 `json:"entertainment"`
}

func (c *Category) Increment(name string) {
	switch name {
	case "fashion":
		c.Fashion++
	case "politics":
		c.Politics++
	case "economy":
		c.Economy++
	case "science":
		c.Science++
	case "technology":
		c.Technology++
	case "sport":
		c.Sport++
	case "entertainment":
		c.Entertainment++
	default:
		// можно залогировать неизвестную категорию
	}
}
