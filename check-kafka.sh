#!/bin/bash

echo "🔍 Checking Kafka Status..."
echo ""

# Check if Kafka is running
if lsof -i :9092 > /dev/null 2>&1; then
    echo "✅ Kafka is running on port 9092"
else
    echo "❌ Kafka is NOT running on port 9092"
    echo "   Start it with: brew services start kafka"
    exit 1
fi

echo ""
echo "📋 Testing Kafka connection..."
kafka-topics --bootstrap-server localhost:9092 --list 2>&1

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ Kafka connection successful!"
    echo ""
    echo "📝 Available topics:"
    kafka-topics --bootstrap-server localhost:9092 --list
else
    echo ""
    echo "❌ Failed to connect to Kafka"
    echo "   Make sure Kafka is fully started (wait a few seconds)"
fi
