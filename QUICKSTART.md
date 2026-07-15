# Quick Reference: Docker Setup & Commands

## Installation (Choose One Method)

### 🚀 FASTEST: Run Automated Script as Administrator

**PowerShell** (Recommended):
```powershell
Set-ExecutionPolicy -ExecutionPolicy Bypass -Scope Process
C:\projects\poc\7-day-prep\day1\demo\install-docker-wsl.ps1
```

**Command Prompt** (Batch):
```cmd
C:\projects\poc\7-day-prep\day1\demo\install-docker-wsl.bat
```

### 📖 Full Guide
See: `DOCKER_SETUP.md` in this directory

---

## Quick Start (After Installation)

### 1️⃣ Enter WSL
```powershell
wsl
```

### 2️⃣ Navigate to Project
```bash
cd /mnt/c/projects/poc/7-day-prep/day1/demo
```

### 3️⃣ Start All Services
```bash
docker compose up -d
```

### 4️⃣ Check Status
```bash
docker compose ps
```

---

## Essential Commands

| Command | Purpose |
|---------|---------|
| `docker compose up -d` | Start all services in background |
| `docker compose down` | Stop all services |
| `docker compose ps` | List running services |
| `docker compose logs -f kafka` | View Kafka logs (live) |
| `docker compose logs -f` | View all logs (live) |
| `docker compose restart` | Restart all services |
| `docker compose exec kafka /bin/bash` | Enter Kafka container shell |
| `docker compose down -v` | Stop and remove all data |
| `docker compose stats` | View resource usage |

---

## Service Endpoints

From **Windows** (PowerShell/Application):
- Kafka: `localhost:9092`
- Redis: `localhost:6379`
- Zookeeper: `localhost:2181`

From **WSL/Linux** (WSL containers/apps):
- Kafka: `kafka:9092`
- Redis: `redis:6379`
- Zookeeper: `zookeeper:2181`

---

## Troubleshooting Quick Checks

```bash
# Verify Docker is running
docker ps

# Check specific service logs
docker compose logs kafka --tail 50

# Restart a service
docker compose restart kafka

# Check if ports are available
sudo lsof -i :9092

# View compose config
docker compose config

# Test Kafka connectivity
docker compose exec kafka kafka-broker-api-versions.sh --bootstrap-server localhost:9092
```

---

## Common Issues & Solutions

| Issue | Solution |
|-------|----------|
| "Docker not found" | Make sure you're in WSL: `wsl` |
| "Port already in use" | `docker compose down` then restart |
| "Kafka keeps crashing" | Check logs: `docker compose logs kafka` |
| "Can't connect to Kafka" | Ensure `docker compose ps` shows all healthy |
| "Need to restart docker" | `sudo service docker restart` |
| "Out of disk space" | `docker system prune -a --volumes` |
| "permission denied ... /var/run/docker.sock" | Run `sudo usermod -aG docker $USER`, then `exit`, `wsl --shutdown`, and re-open WSL |

---

## Useful one-liners

```bash
# View formatted logs (clean output)
docker compose logs kafka --no-color | tail -100

# Monitor all services in real-time
watch -n 1 'docker compose ps'

# Check Docker disk usage
docker system df

# Clean up everything
docker system prune -a --volumes --force
```

---

For more details, see: `DOCKER_SETUP.md`

---

#view kafka consumer console
docker exec -it demo-kafka-1 kafka-console-consumer --bootstrap-server localhost:9092 --topic product-events --from-beginning

#view kafka topics
docker exec -it demo-kafka-1 kafka-topics --bootstrap-server localhost:9092 --list

