import requests
import time
import os
from confluent_kafka import Consumer, KafkaException
from pymongo import MongoClient
import json
from dotenv import load_dotenv

# Load environment variables from .env file
load_dotenv()

def generate_video_from_summary(summary, article_id, output_filename=None):
    """
    Generates a video using Runway ML Gen-4 Turbo model from an article summary.
    
    Args:
        summary (str): Article summary to generate the video.
        article_id (str): Article ID for naming the output file.
        output_filename (str, optional): Name of the file to save the video.
    
    Returns:
        bool: True if video was successfully generated and saved, False otherwise.
    """
    # Default output filename if not provided
    if output_filename is None:
        output_filename = f"video_article_{article_id}.mp4"
    
    # Get Runway API key from environment
    API_KEY = os.getenv("RUNWAY_API_KEY")
    if not API_KEY:
        print("Error: RUNWAY_API_KEY not set in .env file")
        return False
    
    API_URL = "https://api.runwayml.com/v1/generations"
    
    # Headers for authentication
    headers = {
        "Authorization": f"Bearer {API_KEY}",
        "Content-Type": "application/json"
    }
    
    # Form the prompt
    prompt = f"Сгенерируй видеосопровождение к этой статье, длительность 1 секунда, ее краткое содержание: {summary}"
    
    # Payload for the API request
    payload = {
        "model": "gen4-turbo",  # Specify Gen-4 Turbo model
        "prompt": prompt,       # Text prompt for video generation
        "duration": 1,          # Duration set to 1 second
        "aspect_ratio": "16:9", # Example aspect ratio
        "output_format": "mp4"  # Output format
    }
    
    try:
        # Step 1: Send request to generate video
        response = requests.post(API_URL, json=payload, headers=headers)
        response.raise_for_status()  # Raise exception for bad status codes
        task_data = response.json()
        
        # Get task ID to track progress
        task_id = task_data.get("id")
        if not task_id:
            print(f"Error: No task ID returned from API for article {article_id}")
            return False
        
        # Step 2: Poll for task status
        status_url = f"https://api.runwayml.com/v1/generations/{task_id}"
        while True:
            status_response = requests.get(status_url, headers=headers)
            status_response.raise_for_status()
            status_data = status_response.json()
            
            status = status_data.get("status")
            if status == "completed":
                video_url = status_data.get("output", {}).get("url")
                if not video_url:
                    print(f"Error: No video URL in response for article {article_id}")
                    return False
                break
            elif status in ["failed", "error"]:
                print(f"Error: Task failed with status {status} for article {article_id}")
                return False
            else:
                print(f"Task in progress for article {article_id}, waiting...")
                time.sleep(5)  # Wait 5 seconds before checking again
        
        # Step 3: Download the video
        video_response = requests.get(video_url)
        video_response.raise_for_status()
        
        # Save the video locally
        with open(output_filename, "wb") as f:
            f.write(video_response.content)
        
        print(f"Video for article {article_id} successfully saved as {output_filename}")
        return True
    
    except requests.exceptions.RequestException as e:
        print(f"Error during API request for article {article_id}: {e}")
        return False
    except Exception as e:
        print(f"Unexpected error for article {article_id}: {e}")
        return False

def main():
    # Get Kafka and MongoDB configurations from environment
    kafka_bootstrap_servers = os.getenv("KAFKA_BOOTSTRAP_SERVERS")
    mongodb_uri = os.getenv("MONGODB_URI")
    
    if not kafka_bootstrap_servers or not mongodb_uri:
        print("Error: KAFKA_BOOTSTRAP_SERVERS or MONGODB_URI not set in .env file")
        return
    
    # Kafka configuration
    kafka_conf = {
        'bootstrap.servers': kafka_bootstrap_servers,
        'group.id': 'video_generator_group',
        'auto.offset.reset': 'earliest'
    }
    
    # MongoDB configuration
    try:
        mongo_client = MongoClient(mongodb_uri)
        db = mongo_client['articles_db']
        collection = db['articles']
    except Exception as e:
        print(f"Error connecting to MongoDB: {e}")
        return
    
    # Kafka consumer
    try:
        consumer = Consumer(kafka_conf)
        consumer.subscribe(['edda.summarizer.SummaryGenerator'])
    except Exception as e:
        print(f"Error setting up Kafka consumer: {e}")
        mongo_client.close()
        return
    
    print("Starting Kafka consumer...")
    
    try:
        while True:
            msg = consumer.poll(timeout=1.0)
            if msg is None:
                continue
            if msg.error():
                raise KafkaException(msg.error())
            
            # Parse Kafka message (assuming it contains article_id)
            try:
                message = json.loads(msg.value().decode('utf-8'))
                article_id = message.get('article_id')
                if not article_id:
                    print("Error: No article_id in Kafka message")
                    continue
                
                # Fetch article summary from MongoDB
                article = collection.find_one({'_id': article_id})
                if not article or 'summary' not in article:
                    print(f"Error: Article {article_id} not found or has no summary")
                    continue
                
                summary = article['summary']
                print(f"Processing article {article_id} with summary: {summary}")
                
                # Generate video
                generate_video_from_summary(summary, article_id)
                
            except json.JSONDecodeError as e:
                print(f"Error decoding Kafka message: {e}")
            except Exception as e:
                print(f"Error processing message: {e}")
    
    except KeyboardInterrupt:
        print("Shutting down consumer...")
    finally:
        consumer.close()
        mongo_client.close()

if __name__ == "__main__":
    main()