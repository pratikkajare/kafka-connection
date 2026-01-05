# Kafka Microservices Example with NestJS

This project demonstrates how two different microservices communicate using Apache Kafka with NestJS.

## Architecture Overview

```
┌─────────────────┐         Kafka         ┌─────────────────┐
│  Order Service  │ ──────(publish)──────> │ Payment Service │
│   (Producer)    │                        │   (Consumer)    │
│                 │ <────(publish)──────── │                 │
└─────────────────┘                        └─────────────────┘
```

### Services

1. **Order Service** (Port 3001)
   - REST API for creating orders
   - Publishes `order.created` events to Kafka
   - Can consume `payment.processed` events

2. **Payment Service**
   - Consumes `order.created` events from Kafka
   - Processes payments
   - Publishes `payment.processed` events back to Kafka

## Flow

1. Client creates an order via Order Service REST API
2. Order Service publishes `order.created` event to Kafka
3. Payment Service consumes the event and processes payment
4. Payment Service publishes `payment.processed` event to Kafka
5. Order Service can consume the payment result (optional)

## Prerequisites

- Node.js (v18 or higher)
- Kafka (via Docker Compose OR Homebrew)
- npm or yarn

## Setup Instructions

### 1. Start Kafka Infrastructure

**Option A: Using Docker Compose (Recommended for beginners)**

```bash
docker-compose up -d
```

This will start:
- Zookeeper (port 2181)
- Kafka (port 9092)

Wait a few seconds for Kafka to be ready.

**Option B: Using Homebrew Kafka (Mac)**

If you have Kafka installed via Homebrew:

```bash
# Start Kafka service
brew services start kafka

# Verify Kafka is running
./check-kafka.sh
```

Kafka will run on port 9092. Note: Kafka 4.x uses KRaft mode (no Zookeeper needed).

### 2. Install Dependencies

#### Order Service
```bash
cd order-service
npm install
```

#### Payment Service
```bash
cd payment-service
npm install
```

### 3. Start the Services

#### Terminal 1 - Start Payment Service (Consumer)
```bash
cd payment-service
npm run start:dev
```

You should see:
```
💳 Payment Service is running and listening to Kafka messages
📡 Payment Service: Connected to Kafka
```

#### Terminal 2 - Start Order Service (Producer)
```bash
cd order-service
npm run start:dev
```

You should see:
```
Order Service is running on http://localhost:3001
📡 Order Service: Connected to Kafka
```

## Testing the Communication

### Create an Order

```bash
curl -X POST http://localhost:3001/orders \
  -H "Content-Type: application/json" \
  -d '{
    "userId": "user123",
    "amount": 99.99,
    "items": ["item1", "item2"]
  }'
```

### What Happens?

1. **Order Service** receives the request and creates an order
2. **Order Service** publishes `order.created` event to Kafka
3. **Payment Service** consumes the event (you'll see logs in Payment Service terminal)
4. **Payment Service** processes the payment (simulated 2-second delay)
5. **Payment Service** publishes `payment.processed` event to Kafka

### Check Logs

Watch both terminal windows to see the communication flow:

**Order Service logs:**
```
📤 Order Service: Published order.created event for order order-1234567890
```

**Payment Service logs:**
```
📥 Payment Service: Received order.created event { orderId: 'order-1234567890', ... }
💳 Payment Service: Processing payment for order order-1234567890
📤 Payment Service: Published payment.processed event - Status: SUCCESS
```

## Key Concepts Explained

### 1. Kafka Producer (Order Service)

The Order Service acts as a **producer** - it sends messages to Kafka topics:

```typescript
// In order.service.ts
await this.kafkaProducer.send('order.created', {
  orderId: order.id,
  userId: createOrderDto.userId,
  amount: createOrderDto.amount,
  // ...
});
```

### 2. Kafka Consumer (Payment Service)

The Payment Service acts as a **consumer** - it listens to Kafka topics:

```typescript
// In payment.controller.ts
@EventPattern('order.created')
async handleOrderCreated(@Payload() data: any) {
  await this.paymentService.processPayment(data);
}
```

### 3. Kafka Module Configuration

Both services configure Kafka connection:

```typescript
ClientsModule.register([
  {
    name: 'KAFKA_SERVICE',
    transport: Transport.KAFKA,
    options: {
      client: {
        clientId: 'service-name',
        brokers: ['localhost:9092'],
      },
      consumer: {
        groupId: 'service-consumer-group',
      },
    },
  },
])
```

## Project Structure

```
kafka/
├── docker-compose.yml          # Kafka infrastructure
├── order-service/              # Order microservice
│   ├── src/
│   │   ├── main.ts            # Entry point
│   │   ├── app.module.ts      # Main module
│   │   ├── order.controller.ts # REST endpoints
│   │   ├── order.service.ts   # Business logic + Kafka producer
│   │   ├── kafka/
│   │   │   ├── kafka.module.ts
│   │   │   └── kafka-producer.service.ts
│   │   └── dto/
│   └── package.json
├── payment-service/            # Payment microservice
│   ├── src/
│   │   ├── main.ts            # Entry point (microservice)
│   │   ├── app.module.ts      # Main module
│   │   ├── payment.controller.ts # Kafka event handlers
│   │   ├── payment.service.ts  # Business logic + Kafka producer
│   │   └── kafka/
│   │       ├── kafka.module.ts
│   │       └── kafka-producer.service.ts
│   └── package.json
└── README.md
```

## Topics Created

Kafka will automatically create these topics:
- `order.created` - Published by Order Service
- `payment.processed` - Published by Payment Service

## Benefits of This Architecture

1. **Decoupling**: Services don't need to know about each other directly
2. **Scalability**: Multiple instances of consumers can process messages
3. **Reliability**: Kafka persists messages, so they're not lost
4. **Asynchronous**: Services don't block waiting for responses
5. **Event-Driven**: Services react to events, enabling reactive architectures

## Kafka UI (Web Interface)

To visualize and monitor your Kafka topics and messages, you can use a Kafka UI:

**Quick Start (if you have Docker):**
```bash
./start-kafka-ui.sh
```
Then open: **http://localhost:9000**

For more options and alternatives, see [KAFKA_UI.md](./KAFKA_UI.md)

## Next Steps

- Add more microservices (e.g., Notification Service, Inventory Service)
- Implement bidirectional communication (Order Service consuming payment events)
- Add error handling and retry mechanisms
- Use Kafka topics for different event types
- Add authentication and authorization
- Implement distributed tracing
- Set up Kafka UI for monitoring (see KAFKA_UI.md)

## Troubleshooting

### Kafka not connecting?

**If using Docker:**
- Make sure Docker containers are running: `docker ps`
- Check Kafka logs: `docker-compose logs kafka`
- Verify Kafka is ready: `docker-compose exec kafka kafka-topics --list --bootstrap-server localhost:9092`

**If using Homebrew:**
- Check if Kafka is running: `brew services list | grep kafka`
- Start Kafka: `brew services start kafka`
- Verify connection: `./check-kafka.sh` or `kafka-topics --bootstrap-server localhost:9092 --list`
- Check Kafka logs: `brew services info kafka` or check logs in `/usr/local/var/log/kafka/`
- If you see connection errors, wait a few seconds for Kafka to fully start, then restart your NestJS services

### Services not starting?
- Make sure dependencies are installed in both services
- Check if ports 3001 and 9092 are available
- Verify Node.js version is 18+

## Clean Up

Stop all services:
```bash
# Stop NestJS services (Ctrl+C in terminals)
# Stop Kafka
docker-compose down
```
