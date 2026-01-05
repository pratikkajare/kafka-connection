#!/bin/bash

# Fixed version that properly configures Kafdrop for Homebrew Kafka

echo "🚀 Starting Kafka UI (Kafdrop) - Fixed Version..."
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
    echo "❌ Could not determine your Mac's IP address"
    echo "   Trying with host.docker.internal..."
    KAFKA_BROKER="host.docker.internal:9092"
else
    KAFKA_BROKER="$HOST_IP:9092"
    echo "📝 Using Kafka broker: $KAFKA_BROKER"
    echo ""
    echo "⚠️  IMPORTANT: Make sure Kafka's advertised.listeners includes this IP"
    echo "   Run: ./fix-kafka-for-docker.sh to configure Kafka properly"
    echo ""
fi

# Stop existing container
docker stop kafdrop 2>/dev/null
docker rm kafdrop 2>/dev/null

echo "Starting Kafdrop..."
echo ""

# Start Kafdrop with network mode that allows host access
docker run -d \
  --name kafdrop \
  --network host \
  -p 9000:9000 \
  -e KAFKA_BROKER_CONNECT="$KAFKA_BROKER" \
  -e SERVER_SERVLET_CONTEXTPATH="/" \
  obsidiandynamics/kafdrop:latest

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ Kafdrop started!"
    echo ""
    echo "⏳ Waiting for Kafdrop to initialize (10 seconds)..."
    sleep 10

    echo ""
    echo "🌐 Open your browser:"
    echo "   http://localhost:9000"
    echo ""
    echo "📋 Check logs if there are issues:"
    echo "   docker logs kafdrop"
    echo ""
    echo "🛑 To stop:"
    echo "   docker stop kafdrop && docker rm kafdrop"
else
    echo ""
    echo "❌ Failed to start Kafdrop"
fi
