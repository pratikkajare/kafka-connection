#!/bin/bash

# Test script to create an order and see the Kafka communication

echo "Creating an order..."
echo ""

curl -X POST http://localhost:3001/orders \
  -H "Content-Type: application/json" \
  -d '{
    "userId": "user123",
    "amount": 99.99,
    "items": ["item1", "item2", "item3"]
  }' | jq '.'

echo ""
echo "Order created! Check the logs in both services to see the Kafka communication."
