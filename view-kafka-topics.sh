#!/bin/bash

# Simple script to view Kafka topics and messages using CLI tools

echo "📋 Kafka Topics and Messages Viewer"
echo "===================================="
echo ""

# Check if Kafka is running
if ! lsof -i :9092 > /dev/null 2>&1; then
    echo "❌ Kafka is not running on port 9092"
    echo "   Start it with: brew services start kafka"
    exit 1
fi

echo "✅ Kafka is running"
echo ""

# List all topics
echo "📚 Available Topics:"
echo "-------------------"
kafka-topics --bootstrap-server localhost:9092 --list
echo ""

# Show menu
echo "What would you like to do?"
echo "1) View messages in 'order.created' topic"
echo "2) View messages in 'payment.processed' topic"
echo "3) View all consumer groups"
echo "4) View topic details"
echo "5) Exit"
echo ""
read -p "Enter choice [1-5]: " choice

case $choice in
    1)
        echo ""
        echo "📥 Viewing messages in 'order.created' topic (Press Ctrl+C to stop):"
        echo "-------------------------------------------------------------------"
        kafka-console-consumer \
            --bootstrap-server localhost:9092 \
            --topic order.created \
            --from-beginning \
            --property print.timestamp=true \
            --property print.key=true
        ;;
    2)
        echo ""
        echo "📥 Viewing messages in 'payment.processed' topic (Press Ctrl+C to stop):"
        echo "-----------------------------------------------------------------------"
        kafka-console-consumer \
            --bootstrap-server localhost:9092 \
            --topic payment.processed \
            --from-beginning \
            --property print.timestamp=true \
            --property print.key=true
        ;;
    3)
        echo ""
        echo "👥 Consumer Groups:"
        echo "------------------"
        kafka-consumer-groups --bootstrap-server localhost:9092 --list
        echo ""
        read -p "Enter consumer group name to see details (or press Enter to skip): " group
        if [ ! -z "$group" ]; then
            echo ""
            kafka-consumer-groups \
                --bootstrap-server localhost:9092 \
                --group "$group" \
                --describe
        fi
        ;;
    4)
        echo ""
        read -p "Enter topic name: " topic
        if [ ! -z "$topic" ]; then
            echo ""
            echo "📊 Topic Details for '$topic':"
            echo "------------------------------"
            kafka-topics \
                --bootstrap-server localhost:9092 \
                --topic "$topic" \
                --describe
        fi
        ;;
    5)
        echo "Goodbye!"
        exit 0
        ;;
    *)
        echo "Invalid choice"
        exit 1
        ;;
esac
