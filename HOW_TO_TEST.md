# How to Test and Trigger Kafka Communication

## Quick Start

### Step 1: Make sure all services are running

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

**Terminal 3 - Kafka UI (optional):**
```bash
./start-kafka-ui.sh
# Then open http://localhost:9000
```

### Step 2: Trigger an Order

**Option A: Use the script (easiest)**
```bash
./trigger-order.sh
```

**Option B: Use curl directly**
```bash
curl -X POST http://localhost:3001/orders \
  -H "Content-Type: application/json" \
  -d '{
    "userId": "user123",
    "amount": 99.99,
    "items": ["item1", "item2"]
  }'
```

**Option C: Use the test script**
```bash
./test-order.sh
```

## What You'll See

### In Order Service Terminal:
```
📤 Order Service: Published order.created event for order order-1234567890
📥 Order Service: Received payment.processed event
✅ Order Service: Updated order order-1234567890 status to PAID
```

### In Payment Service Terminal:
```
📥 Payment Service: Received order.created event { orderId: 'order-1234567890', ... }
💳 Payment Service: Processing payment for order order-1234567890
📤 Payment Service: Published payment.processed event - Status: SUCCESS
```

### In Kafdrop UI (http://localhost:9000):
1. Click on `order.created` topic
2. You'll see the order event message
3. Click on `payment.processed` topic
4. You'll see the payment result message

## Test Different Scenarios

### 1. Create Multiple Orders
```bash
# Create 3 orders quickly
for i in {1..3}; do
  curl -X POST http://localhost:3001/orders \
    -H "Content-Type: application/json" \
    -d "{
      \"userId\": \"user$i\",
      \"amount\": $((i * 10)).99,
      \"items\": [\"item$i\"]
    }"
  echo ""
  sleep 1
done
```

### 2. View Order Details
```bash
# Get order ID from the response, then:
curl http://localhost:3001/orders/order-1234567890
```

### 3. View Messages in Kafka Topics

**Using command line:**
```bash
# View order.created messages
kafka-console-consumer \
  --bootstrap-server localhost:9092 \
  --topic order.created \
  --from-beginning

# View payment.processed messages
kafka-console-consumer \
  --bootstrap-server localhost:9092 \
  --topic payment.processed \
  --from-beginning
```

**Using Kafdrop UI:**
- Go to http://localhost:9000
- Click on a topic name
- Click "View Messages"
- See all messages with timestamps

## Verify Everything is Working

### Check Services are Running:
```bash
# Order Service
curl http://localhost:3001/orders

# Check if services are listening
lsof -i :3001  # Order Service
```

### Check Kafka Topics:
```bash
kafka-topics --bootstrap-server localhost:9092 --list
```

Should see:
- `order.created`
- `payment.processed`
- `__consumer_offsets` (internal Kafka topic)

### Check Consumer Groups:
```bash
kafka-consumer-groups --bootstrap-server localhost:9092 --list
```

Should see:
- `order-service-consumer`
- `payment-service-consumer`

## Troubleshooting

### Order Service not responding?
- Check if it's running: `lsof -i :3001`
- Check logs for errors
- Make sure Kafka is running: `brew services list | grep kafka`

### No messages in Kafka?
- Check Payment Service is running
- Check Payment Service logs for errors
- Verify Kafka connection in both services

### Can't see messages in Kafdrop?
- Make sure Kafdrop is running: `docker ps | grep kafdrop`
- Check Kafdrop logs: `docker logs kafdrop`
- Refresh the browser page

## Next Steps

Once you see messages flowing:
1. ✅ Try creating multiple orders
2. ✅ Watch messages appear in Kafdrop in real-time
3. ✅ Check consumer group offsets
4. ✅ Try stopping Payment Service and see messages queue up
5. ✅ Restart Payment Service and see it process queued messages
