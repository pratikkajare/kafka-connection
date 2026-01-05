# Quick Test Guide - Trigger Kafka Communication

## 🎯 Fastest Way to Test

### 1. Start All Services

**Open 3 terminals:**

**Terminal 1 - Payment Service:**
```bash
cd payment-service
npm run start:dev
```

**Terminal 2 - Order Service:**
```bash
cd order-service
npm run start:dev
```

**Terminal 3 - Run Test:**
```bash
cd /Users/pratik/Documents/pratik/kafka
./START_AND_TEST.sh
```

Or manually create an order:
```bash
curl -X POST http://localhost:3001/orders \
  -H "Content-Type: application/json" \
  -d '{
    "userId": "user123",
    "amount": 99.99,
    "items": ["item1", "item2"]
  }'
```

## 📊 What to Watch

### Order Service Terminal:
```
📤 Order Service: Published order.created event for order order-1234567890
📥 Order Service: Received payment.processed event
✅ Order Service: Updated order order-1234567890 status to PAID
```

### Payment Service Terminal:
```
📥 Payment Service: Received order.created event
💳 Payment Service: Processing payment for order order-1234567890
📤 Payment Service: Published payment.processed event - Status: SUCCESS
```

### Kafdrop UI (http://localhost:9000):
1. Click `order.created` topic → See order event
2. Click `payment.processed` topic → See payment result

## 🔄 Multiple Tests

Create several orders quickly:
```bash
for i in {1..5}; do
  curl -X POST http://localhost:3001/orders \
    -H "Content-Type: application/json" \
    -d "{
      \"userId\": \"user$i\",
      \"amount\": $((i * 10)).99,
      \"items\": [\"item$i\"]
    }"
  sleep 0.5
done
```

## ✅ Verify It Worked

1. **Check topics have messages:**
   ```bash
   kafka-console-consumer \
     --bootstrap-server localhost:9092 \
     --topic order.created \
     --from-beginning \
     --max-messages 5
   ```

2. **View in Kafdrop:**
   - http://localhost:9000
   - Click on topics to see messages

3. **Check order status:**
   ```bash
   # Replace ORDER_ID with actual ID from response
   curl http://localhost:3001/orders/ORDER_ID
   ```

## 🎉 Success Indicators

✅ Order Service logs show "Published order.created"
✅ Payment Service logs show "Received order.created"
✅ Payment Service logs show "Published payment.processed"
✅ Order Service logs show "Updated order status to PAID"
✅ Messages visible in Kafdrop UI
✅ Order status updated to PAID
