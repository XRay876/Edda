from newspaper import build
from dotenv import load_dotenv
from pymongo import MongoClient
from kafka import KafkaProducer
import json
import os
import uuid
import time

# Load environment variables from .env file
load_dotenv()

# MongoDB setup
mongo_uri = os.getenv("MONGO_URI", "mongodb://localhost:27017")
mongo_client = MongoClient(mongo_uri)
db = mongo_client["articles_db"]
articles_collection = db["articles"]

# Kafka setup
kafka_bootstrap_servers = os.getenv("KAFKA_BOOTSTRAP_SERVERS", "kafka:9092")
producer = KafkaProducer(
    bootstrap_servers=kafka_bootstrap_servers,
    value_serializer=lambda v: json.dumps(v).encode('utf-8')
)

def parse_articles_from_source(source_url, max_articles=5):
    print(f"\n=== Parsing source: {source_url} ===")
    paper = build(source_url, memoize_articles=False)

    if not paper.articles:
        print("No articles found or the site might be blocking the scraper.")
        return

    for i, article in enumerate(paper.articles[:max_articles]):
        try:
            article.download()
            article.parse()
            
            # Generate unique article ID
            article_id = str(uuid.uuid4())
            
            # Prepare article data for MongoDB
            article_data = {
                "_id": article_id,
                "source_url": source_url,
                "title": article.title,
                "authors": article.authors,
                "publish_date": str(article.publish_date) if article.publish_date else None,
                "text": article.text,
                "url": article.url,
                "scrape_date": str(__import__('datetime').datetime.now())
            }
            
            # Save to MongoDB
            articles_collection.insert_one(article_data)
            print(f"\n--- Article {i+1} saved to MongoDB with ID: {article_id} ---")
            print("Title:      ", article.title)
            print("Authors:    ", article.authors)
            print("Publish Date:", article.publish_date)
            print("Text (first 200 chars):")
            print(article.text[:200] + "...")
            
            # Send message to Kafka
            kafka_message = {
                "topic": "nexoqore.parser.new_article",
                "article_id": article_id
            }
            producer.send("nexoqore.parser.new_article", kafka_message)
            print(f"Sent to Kafka topic 'nexoqore.parser.new_article' with article_id: {article_id}")
            
        except Exception as e:
            print(f"Failed to parse an article: {e}")

if __name__ == "__main__":
    # List of websites to parse
    sources = [
        "https://www.vogue.com",
        "https://thesymbol.ru",
        "https://habr.com",
        "https://4lapy.ru/"
    ]
    while True:
        try:
            for source in sources:
                parse_articles_from_source(source)
        except KeyboardInterrupt:
            break
        except Exception as e:
            print(f"Error: {e}")
           
        time.sleep(os.getenv("PARSER_INTERVAL", 10))

    mongo_client.close()
    producer.flush()
    producer.close()