#!/bin/bash

# Alternative Kafka UI using AKHQ (sometimes works better with Homebrew Kafka)

echo "🚀 Starting Kafka UI (AKHQ - Alternative)..."
echo ""

# Check if Kafka is running
if ! lsof -i :9092 > /dev/null 2>&1; then
    echo "❌ Kafka is not running on port 9092"
    echo "   Start it with: brew services start kafka"
    exit 1
fi

echo "✅ Kafka is running"
echo ""

# Get host IP
HOST_IP=$(ifconfig | grep "inet " | grep -v 127.0.0.1 | awk '{print $2}' | head -1)

if [ -z "$HOST_IP" ]; then
    KAFKA_BROKER="host.docker.internal:9092"
else
    KAFKA_BROKER="$HOST_IP:9092"
fi

echo "Starting AKHQ container..."
echo "   Connecting to Kafka at: $KAFKA_BROKER"
echo ""

# Stop and remove existing container if any
docker stop akhq 2>/dev/null
docker rm akhq 2>/dev/null

# Start AKHQ
docker run -d \
  --name akhq \
  --add-host=host.docker.internal:host-gateway \
  -p 8080:8080 \
  -e AKHQ_CONFIGURATION='{
    akhq:
      connections:
        docker-kafka:
          properties:
            bootstrap.servers: "'$KAFKA_BROKER'"
  }' \
  tchiotludo/akhq:latest

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ AKHQ started successfully!"
    echo ""
    echo "🌐 Open your browser and go to:"
    echo "   http://localhost:8080"
    echo ""
    echo "📋 Features:"
    echo "   - View all Kafka topics"
    echo "   - Browse messages in topics"
    echo "   - View consumer groups"
    echo "   - Monitor Kafka cluster"
    echo ""
    echo "🛑 To stop AKHQ:"
    echo "   docker stop akhq && docker rm akhq"
else
    echo ""
    echo "❌ Failed to start AKHQ"
    echo "   Make sure Docker is running"
fi
