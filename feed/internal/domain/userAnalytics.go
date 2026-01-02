package domain

type UserAnalytics struct {
	ID string `bson:"_id"`

	Categories Category `bson:"categories"`
}

type RecieveAnalytics struct {
	ID string `bson:"_id" json:"id"`

	SavedArticles    []string `bson:"saved_articles" json:"saved_articles"`
	ArticleTimeSpend []string `bson:"article_time_spend" json:"article_time_spend"`
}
