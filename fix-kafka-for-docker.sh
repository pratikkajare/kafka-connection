#!/bin/bash

# Script to configure Kafka to work with Docker containers

echo "🔧 Configuring Kafka for Docker access..."
echo ""

KAFKA_CONFIG="/usr/local/Cellar/kafka/4.1.1/libexec/config/server.properties"

if [ ! -f "$KAFKA_CONFIG" ]; then
    echo "❌ Kafka config file not found at: $KAFKA_CONFIG"
    echo "   Please update the path in this script"
    exit 1
fi

# Get Mac's IP address
HOST_IP=$(ifconfig | grep "inet " | grep -v 127.0.0.1 | awk '{print $2}' | head -1)

if [ -z "$HOST_IP" ]; then
    echo "❌ Could not determine your Mac's IP address"
    exit 1
fi

echo "📝 Your Mac's IP: $HOST_IP"
echo ""
echo "⚠️  This will modify your Kafka configuration"
echo "   Backup will be saved as: ${KAFKA_CONFIG}.backup"
echo ""

read -p "Continue? (y/n): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Cancelled"
    exit 1
fi

# Backup config
cp "$KAFKA_CONFIG" "${KAFKA_CONFIG}.backup"
echo "✅ Backup created"

# Update advertised.listeners to include both localhost and IP
# This allows both local services and Docker containers to connect
CURRENT_LINE=$(grep "^advertised.listeners=" "$KAFKA_CONFIG")
if [[ "$CURRENT_LINE" == *"${HOST_IP}"* ]]; then
    echo "✅ Kafka already configured with IP address"
else
    # Replace the PLAINTEXT listener with IP, keep CONTROLLER as is
    sed -i '' "s|advertised.listeners=PLAINTEXT://localhost:9092,CONTROLLER://localhost:9093|advertised.listeners=PLAINTEXT://${HOST_IP}:9092,CONTROLLER://localhost:9093|g" "$KAFKA_CONFIG"
    # Also handle case where CONTROLLER might be on separate line or different format
    sed -i '' "s|PLAINTEXT://localhost:9092|PLAINTEXT://${HOST_IP}:9092|g" "$KAFKA_CONFIG"
    echo "✅ Updated advertised.listeners to use IP: ${HOST_IP}:9092"
fi

echo "✅ Updated advertised.listeners to: PLAINTEXT://${HOST_IP}:9092"
echo ""
echo "🔄 Restarting Kafka..."
brew services restart kafka

echo ""
echo "⏳ Waiting for Kafka to start..."
sleep 5

echo ""
echo "✅ Done! Now try starting Kafdrop again:"
echo "   ./start-kafka-ui.sh"
echo ""
echo "📝 Note: Your NestJS services should still use localhost:9092"
echo "   Only Docker containers need to use the IP address"
