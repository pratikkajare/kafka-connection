# Quick Start Guide

## 🚀 Get Started in 5 Minutes

### Step 1: Start Kafka
```bash
docker-compose up -d
```

Wait ~10 seconds for Kafka to be ready.

### Step 2: Install Dependencies

**Terminal 1:**
```bash
cd order-service && npm install
```

**Terminal 2:**
```bash
cd payment-service && npm install
```

### Step 3: Start Services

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

### Step 4: Test It!

**Terminal 3:**
```bash
curl -X POST http://localhost:3001/orders \
  -H "Content-Type: application/json" \
  -d '{
    "userId": "user123",
    "amount": 99.99,
    "items": ["item1", "item2"]
  }'
```

## 📊 What You'll See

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

## 🎯 Key Learning Points

1. **Order Service** = Producer (publishes `order.created`)
2. **Payment Service** = Consumer (listens to `order.created`)
3. **Payment Service** = Producer (publishes `payment.processed`)
4. **Order Service** = Consumer (listens to `payment.processed`)

Both services can be producers AND consumers!

## 🔍 Verify Kafka Topics

```bash
docker-compose exec kafka kafka-topics --list --bootstrap-server localhost:9092
```

You should see:
- `order.created`
- `payment.processed`

## 🛑 Stop Everything

```bash
# Stop services (Ctrl+C in terminals)
# Stop Kafka
docker-compose down
```
