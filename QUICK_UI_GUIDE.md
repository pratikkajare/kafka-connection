# Quick Guide: Viewing Kafka Data

Since you're using Homebrew Kafka, here are the easiest ways to view your Kafka topics and messages:

## 🚀 Easiest Option: Install Docker Desktop

1. **Download Docker Desktop for Mac:**
   - https://www.docker.com/products/docker-desktop
   - Install and start Docker Desktop

2. **Start Kafka UI:**
   ```bash
   ./start-kafka-ui.sh
   ```

3. **Open in browser:**
   - http://localhost:9000

You'll see a beautiful web interface with all your topics and messages!

---

## 📋 Alternative: Use Command Line Tools

If you don't want to install Docker, you can use Kafka CLI tools:

### View All Topics:
```bash
kafka-topics --bootstrap-server localhost:9092 --list
```

### View Messages in a Topic:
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

### Interactive Menu:
```bash
./view-kafka-topics.sh
```

This gives you a menu to easily browse topics and messages.

---

## 🎯 What You'll See

After creating an order with your NestJS services, you should see:

1. **Topics:**
   - `order.created`
   - `payment.processed`

2. **Messages:**
   - Order Service publishes to `order.created`
   - Payment Service publishes to `payment.processed`

---

## 💡 Recommendation

**Install Docker Desktop** - It's the easiest way to get a nice web UI for Kafka. The installation is straightforward and you'll have a professional interface to monitor your Kafka cluster.

Once Docker is installed, just run:
```bash
./start-kafka-ui.sh
```

Then open http://localhost:9000 in your browser! 🎉
