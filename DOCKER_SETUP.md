# Docker Compose Setup Guide

This project uses Docker Compose to run Kafka, Zookeeper, and Redis locally. Follow the steps below to get everything running.

## Prerequisites

- **Windows 10/11** (Home, Pro, Enterprise, or Education edition)
- **Administrator access** to your machine
- **At least 8GB RAM** available

## Quick Start (Automated Installation)

### Option A: Using PowerShell Script (Recommended)

1. **Open PowerShell as Administrator**
   - Right-click PowerShell → Select "Run as Administrator"

2. **Allow script execution** (one-time):
   ```powershell
   Set-ExecutionPolicy -ExecutionPolicy Bypass -Scope Process
   ```

3. **Run the installation script**:
   ```powershell
   C:\projects\poc\7-day-prep\day1\demo\install-docker-wsl.ps1
   ```

4. **Wait for completion** (10-20 minutes depending on internet speed)

5. **If prompted to restart Windows, do so**, then the script will continue automatically

### Option B: Using Batch File

1. **Right-click `install-docker-wsl.bat`** → "Run as Administrator"
2. **Follow on-screen prompts**
3. **Restart Windows if prompted**
4. **Run the batch file again** after restart

## Manual Installation (if automated scripts fail)

If the automated scripts don't work, follow these steps manually:

### Step 1: Enable WSL2

Open PowerShell as Administrator and run:
```powershell
wsl --install -d Ubuntu
wsl --set-default-version 2
```

After installation completes, **restart Windows**.

Verify installation:
```powershell
wsl -l -v
```

### Step 2: Install Docker in WSL Ubuntu

Open WSL (type `wsl` in PowerShell), then run:

```bash
sudo apt update
sudo apt install -y ca-certificates curl gnupg lsb-release

sudo mkdir -p /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
  $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin

sudo service docker start
docker --version
docker compose version
```

### Step 3: Start Docker on WSL Boot (Optional but Recommended)

Edit the WSL configuration to start Docker automatically:

```bash
sudo nano /etc/wsl.conf
```

Add or ensure these lines exist:
```ini
[boot]
systemd=true
```

Save (Ctrl+X, then Y, then Enter).

Then exit WSL and restart it:
```bash
exit
```

From PowerShell:
```powershell
wsl --shutdown
wsl
```

## Running Docker Compose

### 1. Navigate to Project Directory

From PowerShell:
```powershell
wsl
cd /mnt/c/projects/poc/7-day-prep/day1/demo
```

### 2. Start All Services

```bash
docker compose up -d
```

### 3. Verify Services are Running

```bash
docker compose ps
```

You should see three containers:
- **zookeeper** (port 2181)
- **kafka** (port 9092)
- **redis** (port 6379)

### 4. View Service Logs

**Kafka logs** (most important):
```bash
docker compose logs -f kafka
```

**Zookeeper logs**:
```bash
docker compose logs -f zookeeper
```

**All logs**:
```bash
docker compose logs -f
```

### 5. Stop Services

```bash
docker compose down
```

### 6. Remove Volumes (Reset Data)

```bash
docker compose down -v
```

## Troubleshooting

### Docker Compose Not Found

**Error**: `docker compose: command not found`

**Solution**: 
- If you want to use the Docker CLI from inside WSL, first enter WSL by running `wsl` in PowerShell.
- If you want `docker` to work directly from Windows PowerShell, install a forwarding function in your PowerShell profile:
  ```powershell
  powershell -ExecutionPolicy Bypass -File .\enable-docker-powershell.ps1 -InstallToProfile
  ```
  Then restart PowerShell and run `docker version` again.

This project assumes Docker is installed inside WSL, so Windows PowerShell will only understand `docker` if you add a forwarding shim or install Docker Desktop.

### Kafka Container Keeps Restarting

**Check logs**:
```bash
docker compose logs kafka --tail 100
```

**Common causes**:
- Port 9092 is in use: `netstat -an | grep 9092`
- Insufficient memory: Ensure Docker Desktop has at least 4GB allocated
- Bad advertised listener: The compose file should use `host.docker.internal` for Windows

### Zookeeper Connection Error

**Error**: Kafka container can't connect to Zookeeper

**Solution**:
```bash
docker compose restart zookeeper
sleep 10
docker compose restart kafka
```

### Port Already in Use

If ports 9092, 2181, or 6379 are already in use:

1. Find what's using the port (in WSL):
   ```bash
   sudo lsof -i :9092
   ```

2. Either kill that process or change the port in `docker-compose.yml`:
   ```yaml
   ports:
     - "9093:9092"  # Map to different port on host
   ```

### Docker Service Won't Start

**In WSL**:
```bash
sudo service docker start
sudo service docker status
```

If it fails, check available disk space:
```bash
df -h
```

### Permission denied while trying to connect to the Docker API

**Error**: `permission denied while trying to connect to the docker API at unix:///var/run/docker.sock`

**Cause**: Your WSL user can reach the Docker daemon, but it is not in the `docker` group yet, or the group membership has not been refreshed.

**Fix**:
```bash
sudo usermod -aG docker $USER
exit
```
Then from PowerShell run:
```powershell
wsl --shutdown
wsl
```
Open a new WSL shell and verify:
```bash
id -nG
docker version
```

If `docker` still asks for permission, start Docker once with `sudo docker version`, then open a brand-new WSL session so the group change takes effect.

## Accessing Services from Your Application

From Spring Boot running on Windows (not in WSL):
- Kafka: `localhost:9092`
- Redis: `localhost:6379`
- Zookeeper: `localhost:2181`

From Spring Boot running in WSL:
- Kafka: `kafka:9092` (service name)
- Redis: `redis:6379`
- Zookeeper: `zookeeper:2181`

## Common Commands Cheat Sheet

```bash
# Start services in background
docker compose up -d

# Stop services but keep volumes
docker compose stop

# Stop and remove all containers
docker compose down

# Stop and remove all containers + volumes
docker compose down -v

# View running containers
docker compose ps

# View all containers (including stopped)
docker compose ps -a

# View logs (all services)
docker compose logs -f

# View logs (specific service, last 100 lines)
docker compose logs kafka --tail 100

# View resource usage
docker compose stats

# Execute command in container
docker compose exec kafka /bin/bash

# Rebuild images
docker compose build --no-cache

# Restart specific service
docker compose restart kafka
```

## Additional Help

If you still have issues:

1. **Verify Docker installation**:
   ```bash
   docker --version
   docker compose version
   ```

2. **Check system resources** (in WSL):
   ```bash
   free -h
   df -h
   ```

3. **Ensure Docker daemon is running** (in WSL):
   ```bash
   sudo service docker status
   ```

4. **Check firewall/antivirus** - Ensure they're not blocking Docker ports

5. **Reset Docker** (if all else fails):
   ```bash
   docker system prune -a --volumes
   ```

---

**Happy containerizing!** 🐳

