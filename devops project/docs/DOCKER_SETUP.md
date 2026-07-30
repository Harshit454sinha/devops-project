# Docker Installation Guide

Commands for installing Docker on Ubuntu 22.04 (EC2 or local VM).

---

## Method 1: Quick Install (apt)

```bash
sudo apt update
sudo apt install -y docker.io docker-compose

sudo systemctl start docker
sudo systemctl enable docker
sudo usermod -aG docker $USER
newgrp docker

docker --version
docker-compose --version
```

---

## Method 2: Official Docker Engine (Recommended for Production)

```bash
# Remove old versions
sudo apt remove docker docker-engine docker.io containerd runc 2>/dev/null

# Install prerequisites
sudo apt update
sudo apt install -y ca-certificates curl gnupg

# Add Docker GPG key
sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
sudo chmod a+r /etc/apt/keyrings/docker.gpg

# Add Docker repository
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

# Install Docker Engine
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# Verify
sudo docker run hello-world
```

---

## Docker Commands Cheat Sheet

```bash
# Build image
docker build -t devops-cicd-flask-app:latest .

# List images
docker images

# Run container
docker run -d -p 5000:5000 --name devops-flask-app devops-cicd-flask-app:latest

# List running containers
docker ps

# List all containers
docker ps -a

# View logs
docker logs devops-flask-app
docker logs -f devops-flask-app    # follow logs

# Stop container
docker stop devops-flask-app

# Remove container
docker rm devops-flask-app

# Remove image
docker rmi devops-cicd-flask-app:latest

# Execute command inside container
docker exec -it devops-flask-app bash

# Inspect container
docker inspect devops-flask-app

# Check resource usage
docker stats

# Clean up unused resources
docker system prune -f
```

---

## docker-compose Commands

```bash
# Start services
docker-compose up -d

# View running services
docker-compose ps

# View logs
docker-compose logs -f

# Stop services
docker-compose down

# Rebuild and start
docker-compose up -d --build
```

---

## Dockerfile Explained

| Instruction | Purpose |
|------------|---------|
| `FROM python:3.11-slim` | Base image |
| `WORKDIR /app` | Set working directory |
| `COPY requirements.txt .` | Copy dependencies first (layer caching) |
| `RUN pip install` | Install Python packages |
| `COPY app/ ./app/` | Copy application code |
| `EXPOSE 5000` | Document port |
| `HEALTHCHECK` | Auto health monitoring |
| `CMD ["gunicorn", ...]` | Production WSGI server |
