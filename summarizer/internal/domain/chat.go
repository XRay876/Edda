package domain

type Message struct {
	ID      string `bson:"_id"`
	Content string `bson:"content"`
}

type Chat struct {
	ID       string    `bson:"_id"`
	Messages []Message `bson:"messages"`
	OwnerID  string    `bson:"ownerID"`
	Article  string    `bson:"articleID"`
}
