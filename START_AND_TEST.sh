#!/bin/bash

# Complete script to start everything and test Kafka communication

echo "🚀 Starting Kafka Microservices Test"
echo "===================================="
echo ""

# Check Kafka
echo "1️⃣  Checking Kafka..."
if lsof -i :9092 > /dev/null 2>&1; then
    echo "   ✅ Kafka is running"
else
    echo "   ❌ Kafka is not running"
    echo "   Starting Kafka..."
    brew services start kafka
    sleep 5
    echo "   ✅ Kafka started"
fi
echo ""

# Check if services are running
echo "2️⃣  Checking services..."
ORDER_RUNNING=false
PAYMENT_RUNNING=false

if curl -s http://localhost:3001/orders > /dev/null 2>&1; then
    ORDER_RUNNING=true
    echo "   ✅ Order Service is running on port 3001"
else
    echo "   ⚠️  Order Service is NOT running on port 3001"
    echo "      Start it with: cd order-service && npm run start:dev"
fi

# Payment service doesn't have HTTP endpoint, check if process exists
if pgrep -f "payment-service" > /dev/null; then
    PAYMENT_RUNNING=true
    echo "   ✅ Payment Service appears to be running"
else
    echo "   ⚠️  Payment Service is NOT running"
    echo "      Start it with: cd payment-service && npm run start:dev"
fi
echo ""

# If services aren't running, provide instructions
if [ "$ORDER_RUNNING" = false ] || [ "$PAYMENT_RUNNING" = false ]; then
    echo "📋 To start the services, open separate terminals:"
    echo ""
    echo "   Terminal 1 - Payment Service:"
    echo "   cd payment-service && npm run start:dev"
    echo ""
    echo "   Terminal 2 - Order Service:"
    echo "   cd order-service && npm run start:dev"
    echo ""
    echo "   Then run this script again: ./START_AND_TEST.sh"
    exit 1
fi

# Create an order
echo "3️⃣  Creating an order to trigger Kafka communication..."
echo ""

RESPONSE=$(curl -s -X POST http://localhost:3001/orders \
  -H "Content-Type: application/json" \
  -d '{
    "userId": "user123",
    "amount": 99.99,
    "items": ["item1", "item2", "item3"]
  }')

# Pretty print if jq is available
if command -v jq &> /dev/null; then
    echo "$RESPONSE" | jq '.'
else
    echo "$RESPONSE"
fi

echo ""

# Extract order ID
ORDER_ID=$(echo "$RESPONSE" | grep -o '"id":"[^"]*' | cut -d'"' -f4 2>/dev/null)

if [ ! -z "$ORDER_ID" ]; then
    echo "✅ Order created successfully: $ORDER_ID"
    echo ""
    echo "📊 What's happening now:"
    echo "   ┌─────────────────────────────────────────┐"
    echo "   │ 1. Order Service → Kafka (order.created) │"
    echo "   │ 2. Payment Service ← Kafka (consumes)    │"
    echo "   │ 3. Payment Service → Kafka (payment.processed) │"
    echo "   │ 4. Order Service ← Kafka (updates status)│"
    echo "   └─────────────────────────────────────────┘"
    echo ""
    echo "👀 Check the logs in your service terminals!"
    echo ""
    echo "🌐 View messages in Kafdrop:"
    echo "   http://localhost:9000"
    echo ""
    echo "📋 View order details:"
    echo "   curl http://localhost:3001/orders/$ORDER_ID"
else
    echo "⚠️  Order created, but couldn't extract ID"
    echo "   Check the response above"
fi
