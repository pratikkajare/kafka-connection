# Fixing Kafka UI Connection Issues

If you're getting FreeMarker errors or connection issues with Kafdrop, here are solutions:

## Problem

Kafka UI (Kafdrop) running in Docker can't connect to Kafka running on your Mac via Homebrew because:

- Kafka might only be listening on `localhost:9092`
- Docker containers can't access `localhost` of the host machine directly

## Solution 1: Use Network Mode (Recommended)

Update your Kafka configuration to listen on all interfaces, then restart:

```bash
# Edit Kafka config
nano /usr/local/Cellar/kafka/4.1.1/libexec/config/server.properties

# Change this line:
# listeners=PLAINTEXT://:9092,CONTROLLER://:9093
# To:
# listeners=PLAINTEXT://0.0.0.0:9092,CONTROLLER://0.0.0.0:9093

# Restart Kafka
brew services restart kafka
```

Then restart Kafdrop:

```bash
docker stop kafdrop && docker rm kafdrop
./start-kafka-ui.sh
```

## Solution 2: Use AKHQ (Alternative UI)

AKHQ sometimes handles connections better:

```bash
./start-kafka-ui-akhq.sh
```

Then open: <http://localhost:8080>

## Solution 3: Use Command Line Tools

If UI continues to have issues, use CLI tools:

```bash
./view-kafka-topics.sh
```

## Solution 4: Check Kafka is Accessible

Test if Kafka is reachable from Docker:

```bash
# Get your Mac's IP
ifconfig | grep "inet " | grep -v 127.0.0.1

# Test from Docker
docker run --rm --add-host=host.docker.internal:host-gateway \
  confluentinc/cp-kafka:latest \
  kafka-topics --bootstrap-server host.docker.internal:9092 --list
```

If this works, Kafdrop should work too.

## Current Status

The updated `start-kafka-ui.sh` script now:

- ✅ Automatically detects your Mac's IP address
- ✅ Uses `--add-host=host.docker.internal:host-gateway` for better connectivity
- ✅ Falls back to `host.docker.internal` if IP detection fails

Try accessing <http://localhost:9000> now. If you still see FreeMarker errors, the Kafka connection is likely the issue - try Solution 1 above.
