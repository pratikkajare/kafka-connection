# Troubleshooting Kafka UI (FreeMarker Errors)

## The Problem

You're seeing FreeMarker template errors when accessing Kafdrop. This usually happens because:

1. **Kafdrop can't connect to Kafka** - The UI fails to render because it can't fetch data
2. **Kafka is only advertised as `localhost`** - Docker containers can't reach it

## Quick Fix

### Option 1: Fix Kafka Configuration (Recommended)

Run this script to configure Kafka to work with Docker:

```bash
./fix-kafka-for-docker.sh
```

This will:
- Update Kafka's `advertised.listeners` to use your Mac's IP address
- Restart Kafka
- Allow Docker containers to connect

Then restart Kafdrop:
```bash
docker stop kafdrop && docker rm kafdrop
./start-kafka-ui.sh
```

### Option 2: Use AKHQ Instead

AKHQ sometimes handles connections better:

```bash
./start-kafka-ui-akhq.sh
```

Open: http://localhost:8080

### Option 3: Use Command Line Tools

If UI continues to have issues:

```bash
./view-kafka-topics.sh
```

## Understanding the Issue

**Why it happens:**
- Your NestJS services work because they run on your Mac and connect to `localhost:9092`
- Docker containers run in a separate network and can't access `localhost` of your Mac
- Kafka's `advertised.listeners=PLAINTEXT://localhost:9092` tells clients to connect to localhost
- Docker containers need to connect to your Mac's actual IP address

**The fix:**
- Change `advertised.listeners` to use your Mac's IP (e.g., `192.168.0.103:9092`)
- Docker containers can now connect
- Your NestJS services still work with `localhost:9092`

## Verify It's Working

After fixing, check:

1. **Kafdrop logs:**
   ```bash
   docker logs kafdrop | tail -20
   ```
   Should see successful connections, no errors

2. **Access the UI:**
   - http://localhost:9000 (Kafdrop)
   - http://localhost:8080 (AKHQ)

3. **You should see:**
   - List of topics (`order.created`, `payment.processed`)
   - No FreeMarker errors
   - Ability to browse messages

## Still Having Issues?

1. **Check Kafka is running:**
   ```bash
   brew services list | grep kafka
   lsof -i :9092
   ```

2. **Check Docker can reach Kafka:**
   ```bash
   docker run --rm --add-host=host.docker.internal:host-gateway \
     confluentinc/cp-kafka:latest \
     kafka-topics --bootstrap-server host.docker.internal:9092 --list
   ```

3. **Check Kafdrop logs:**
   ```bash
   docker logs kafdrop
   ```

4. **Try restarting everything:**
   ```bash
   docker stop kafdrop && docker rm kafdrop
   brew services restart kafka
   sleep 5
   ./start-kafka-ui.sh
   ```
