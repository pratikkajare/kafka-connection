#!/bin/bash

# Script to start Kafka UI (Kafdrop) for Homebrew Kafka

echo "🚀 Starting Kafka UI (Kafdrop)..."
echo ""

# Check if Kafka is running
if ! lsof -i :9092 > /dev/null 2>&1; then
    echo "❌ Kafka is not running on port 9092"
    echo "   Start it with: brew services start kafka"
    exit 1
fi

echo "✅ Kafka is running"
echo ""
echo "Starting Kafdrop Docker container..."
echo "   This will connect to your Homebrew Kafka instance"
echo ""

# Get host IP for Docker to connect to Mac's Kafka
HOST_IP=$(ifconfig | grep "inet " | grep -v 127.0.0.1 | awk '{print $2}' | head -1)

if [ -z "$HOST_IP" ]; then
    # Fallback to host.docker.internal
    KAFKA_BROKER="host.docker.internal:9092"
    echo "   Using host.docker.internal:9092"
else
    KAFKA_BROKER="$HOST_IP:9092"
    echo "   Using $KAFKA_BROKER"
fi

# Start Kafdrop container that connects to host Kafka
docker run -d \
  --name kafdrop \
  --add-host=host.docker.internal:host-gateway \
  -p 9000:9000 \
  -e KAFKA_BROKER_CONNECT="$KAFKA_BROKER" \
  -e SERVER_SERVLET_CONTEXTPATH="/" \
  obsidiandynamics/kafdrop:latest

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ Kafka UI started successfully!"
    echo ""
    echo "🌐 Open your browser and go to:"
    echo "   http://localhost:9000"
    echo ""
    echo "📋 You can:"
    echo "   - View all Kafka topics"
    echo "   - Browse messages in topics"
    echo "   - View consumer groups"
    echo "   - Monitor Kafka cluster"
    echo ""
    echo "🛑 To stop Kafdrop:"
    echo "   docker stop kafdrop && docker rm kafdrop"
else
    echo ""
    echo "❌ Failed to start Kafdrop"
    echo "   Make sure Docker is running"
fi
