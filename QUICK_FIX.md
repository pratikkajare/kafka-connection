# Quick Fix for FreeMarker Error in Kafdrop

## The Problem

You're seeing FreeMarker template errors because Kafdrop can't connect to Kafka. Kafka is configured to advertise itself as `localhost:9092`, which Docker containers can't access.

## The Solution (2 Steps)

### Step 1: Fix Kafka Configuration

Run this script to update Kafka's advertised listeners:

```bash
./fix-kafka-for-docker.sh
```

This will:
- Update Kafka to advertise your Mac's IP address (192.168.0.103:9092)
- Restart Kafka
- Keep a backup of your original config

**Note:** Your NestJS services will still work with `localhost:9092` - this only affects what Kafka tells clients to connect to.

### Step 2: Restart Kafdrop

After fixing Kafka config, restart Kafdrop:

```bash
docker stop kafdrop && docker rm kafdrop
./start-kafka-ui.sh
```

Then open: **http://localhost:9000**

## Alternative: Use AKHQ

If Kafdrop still has issues, try AKHQ instead:

```bash
./start-kafka-ui-akhq.sh
```

Open: **http://localhost:8080**

## Verify It's Working

1. Check Kafka logs show no connection errors:
   ```bash
   docker logs kafdrop | tail -20
   ```

2. You should see topics listed in the UI:
   - `order.created`
   - `payment.processed`

3. No more FreeMarker errors!

## Why This Works

- **Before:** Kafka says "connect to localhost:9092" → Docker can't reach it
- **After:** Kafka says "connect to 192.168.0.103:9092" → Docker can reach it
- **Your services:** Still use `localhost:9092` and it works because they're on your Mac
