# Kafka UI Options

There are several ways to view and monitor your Kafka cluster with a web UI. Here are the best options:

## Option 1: Kafdrop (Recommended - Requires Docker)

Kafdrop is a popular, lightweight Kafka UI.

### If you have Docker:

**For Homebrew Kafka:**
```bash
./start-kafka-ui.sh
```

**Or manually:**
```bash
docker run -d \
  --name kafdrop \
  -p 9000:9000 \
  -e KAFKA_BROKER_CONNECT=host.docker.internal:9092 \
  -e SERVER_SERVLET_CONTEXTPATH="/" \
  obsidiandynamics/kafdrop:latest
```

Then open: **http://localhost:9000**

### If using Docker Compose Kafka:
```bash
docker-compose up -d kafdrop
```

Then open: **http://localhost:9000**

---

## Option 2: AKHQ (Alternative - Requires Docker)

Another great Kafka UI option:

```bash
docker run -d \
  --name akhq \
  -p 8080:8080 \
  -e KAFKA_BROKER_CONNECT=host.docker.internal:9092 \
  tchiotludo/akhq:latest
```

Then open: **http://localhost:8080**

---

## Option 3: Kafka UI (No Docker - Java Required)

If you have Java installed, you can run Kafka UI directly:

### Install:
```bash
# Download Kafka UI
curl -L https://github.com/provectus/kafka-ui/releases/latest/download/kafka-ui-api.jar -o kafka-ui.jar

# Run it
java -jar kafka-ui.jar \
  --spring.kafka.bootstrap-servers=localhost:9092 \
  --server.port=8080
```

Then open: **http://localhost:8080**

---

## Option 4: Command Line Tools

You can also use Kafka CLI tools to view topics and messages:

### List Topics:
```bash
kafka-topics --bootstrap-server localhost:9092 --list
```

### View Messages in a Topic:
```bash
kafka-console-consumer \
  --bootstrap-server localhost:9092 \
  --topic order.created \
  --from-beginning
```

### View Consumer Groups:
```bash
kafka-consumer-groups \
  --bootstrap-server localhost:9092 \
  --list
```

---

## Recommended Setup

Since you're using Homebrew Kafka, I recommend:

1. **Install Docker Desktop for Mac** (if you don't have it)
   - Download from: https://www.docker.com/products/docker-desktop
   - Then run: `./start-kafka-ui.sh`

2. **Or use Kafka CLI tools** for quick checks (no installation needed)

---

## What You Can Do with Kafka UI

Once you have a UI running, you can:

- ✅ **View all topics** - See `order.created`, `payment.processed`, etc.
- ✅ **Browse messages** - Read actual message content
- ✅ **View consumer groups** - See which services are consuming
- ✅ **Monitor offsets** - Track message consumption progress
- ✅ **View partitions** - See how topics are distributed
- ✅ **Send test messages** - Produce messages directly from UI
- ✅ **View schemas** - If using Avro/JSON schemas

---

## Troubleshooting

### Kafdrop can't connect to Kafka?

If using Homebrew Kafka with Docker Kafdrop:
- Make sure `host.docker.internal` works (Docker Desktop should support this)
- Try using your Mac's IP address instead: `ifconfig | grep "inet " | grep -v 127.0.0.1`

### Port already in use?

Change the port:
```bash
docker run -d --name kafdrop -p 9001:9000 ...
```

Then access: http://localhost:9001
