#!/bin/bash

# Script to trigger an order and see Kafka communication

echo "🛒 Creating an Order to Trigger Kafka Communication"
echo "=================================================="
echo ""

# Check if Order Service is running
if ! curl -s http://localhost:3001/orders > /dev/null 2>&1; then
    echo "❌ Order Service is not running on port 3001"
    echo ""
    echo "Please start it first:"
    echo "   cd order-service && npm run start:dev"
    exit 1
fi

echo "✅ Order Service is running"
echo ""

# Create an order
echo "📝 Creating order..."
echo ""

RESPONSE=$(curl -s -X POST http://localhost:3001/orders \
  -H "Content-Type: application/json" \
  -d '{
    "userId": "user123",
    "amount": 99.99,
    "items": ["item1", "item2", "item3"]
  }')

echo "$RESPONSE" | jq '.' 2>/dev/null || echo "$RESPONSE"
echo ""

# Extract order ID if possible
ORDER_ID=$(echo "$RESPONSE" | grep -o '"id":"[^"]*' | cut -d'"' -f4)

if [ ! -z "$ORDER_ID" ]; then
    echo "✅ Order created: $ORDER_ID"
    echo ""
    echo "📊 What happens next:"
    echo "   1. Order Service publishes 'order.created' event to Kafka"
    echo "   2. Payment Service consumes the event"
    echo "   3. Payment Service processes payment"
    echo "   4. Payment Service publishes 'payment.processed' event"
    echo "   5. Order Service updates order status"
    echo ""
    echo "👀 Check the logs in:"
    echo "   - Order Service terminal (should see: Published order.created)"
    echo "   - Payment Service terminal (should see: Received order.created)"
    echo ""
    echo "🌐 View messages in Kafdrop:"
    echo "   http://localhost:9000"
    echo "   Look for topics: order.created and payment.processed"
    echo ""
    echo "📋 View order details:"
    echo "   curl http://localhost:3001/orders/$ORDER_ID"
else
    echo "⚠️  Could not extract order ID, but order was created"
fi
