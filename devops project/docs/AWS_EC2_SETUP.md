# AWS EC2 Setup Guide

Step-by-step commands to launch and configure an AWS EC2 instance for this project.

---

## 1. Launch EC2 Instance (AWS Console)

1. Log in to [AWS Console](https://console.aws.amazon.com)
2. Navigate to **EC2 → Launch Instance**
3. Configure:
   - **Name:** `devops-cicd-server`
   - **AMI:** Ubuntu Server 22.04 LTS (Free Tier eligible)
   - **Instance Type:** `t2.micro` (Free Tier)
   - **Key Pair:** Create new or use existing `.pem` file
   - **Security Group:** Create new with rules below

### Security Group Inbound Rules

| Type | Port | Source | Description |
|------|------|--------|-------------|
| SSH | 22 | My IP | SSH access |
| Custom TCP | 5000 | 0.0.0.0/0 | Flask application |
| Custom TCP | 8080 | 0.0.0.0/0 | Jenkins (if on same instance) |
| Custom TCP | 30080 | 0.0.0.0/0 | Kubernetes NodePort (optional) |

4. **Storage:** 8 GB gp2 (default)
5. Click **Launch Instance**

---

## 2. Connect to EC2 via SSH

```bash
# Set permissions on key file (Linux/Mac)
chmod 400 your-key.pem

# SSH into instance
ssh -i your-key.pem ubuntu@<EC2_PUBLIC_IP>
```

**Windows (PowerShell):**
```powershell
ssh -i "C:\path\to\your-key.pem" ubuntu@<EC2_PUBLIC_IP>
```

---

## 3. Update System Packages

```bash
sudo apt update && sudo apt upgrade -y
```

---

## 4. Install Docker on EC2

```bash
# Install Docker
sudo apt install -y docker.io

# Start and enable Docker
sudo systemctl start docker
sudo systemctl enable docker

# Add ubuntu user to docker group
sudo usermod -aG docker ubuntu

# Apply group changes (or logout and login again)
newgrp docker

# Verify installation
docker --version
docker run hello-world
```

---

## 5. Install Git and Clone Repository

```bash
sudo apt install -y git

git clone https://github.com/YOUR_USERNAME/devops-cicd-project.git
cd devops-cicd-project
```

---

## 6. Deploy Application

```bash
chmod +x scripts/deploy.sh
./scripts/deploy.sh latest
```

---

## 7. Verify Deployment

```bash
# Check container is running
docker ps

# Test health endpoint locally
curl http://localhost:5000/health

# Test from browser
# http://<EC2_PUBLIC_IP>:5000
```

---

## 8. Useful EC2 Linux Commands

```bash
# Check system info
uname -a
lsb_release -a

# Check disk usage
df -h

# Check memory
free -h

# Check running processes
top

# View deployment logs
tail -f /var/log/devops-deploy.log

# Stop application
docker stop devops-flask-app

# Restart application
docker restart devops-flask-app

# View container logs
docker logs devops-flask-app
```

---

## 9. Elastic IP (Optional but Recommended)

EC2 public IPs change on restart. Assign an Elastic IP for a static address:

1. EC2 → **Elastic IPs** → **Allocate Elastic IP**
2. **Actions** → **Associate Elastic IP address**
3. Select your instance

---

## Cost Optimization

- Use `t2.micro` (Free Tier: 750 hours/month for 12 months)
- Stop instance when not in use
- Delete unused Elastic IPs (charged when not associated)
