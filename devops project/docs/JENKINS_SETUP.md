# Jenkins Installation & Configuration Guide

---

## 1. Install Java (Jenkins Prerequisite)

```bash
sudo apt update
sudo apt install -y openjdk-17-jdk

# Verify
java -version
```

---

## 2. Install Jenkins

```bash
# Add Jenkins repository key
curl -fsSL https://pkg.jenkins.io/debian-stable/jenkins.io-2023.key | sudo tee \
  /usr/share/keyrings/jenkins-keyring.asc > /dev/null

# Add Jenkins repository
echo deb [signed-by=/usr/share/keyrings/jenkins-keyring.asc] \
  https://pkg.jenkins.io/debian-stable binary/ | sudo tee \
  /etc/apt/sources.list.d/jenkins.list > /dev/null

# Install Jenkins
sudo apt update
sudo apt install -y jenkins

# Start and enable Jenkins
sudo systemctl start jenkins
sudo systemctl enable jenkins

# Check status
sudo systemctl status jenkins
```

---

## 3. Initial Jenkins Setup

1. Open browser: `http://<SERVER_IP>:8080`
2. Get initial admin password:
   ```bash
   sudo cat /var/lib/jenkins/secrets/initialAdminPassword
   ```
3. Install suggested plugins
4. Create admin user
5. Set Jenkins URL: `http://<SERVER_IP>:8080`

---

## 4. Install Required Plugins

Go to **Manage Jenkins → Plugins → Available Plugins** and install:

- Git plugin
- GitHub plugin
- Docker Pipeline
- Pipeline
- GitHub Integration
- Credentials Binding

Restart Jenkins after installing plugins.

---

## 5. Configure Docker Access for Jenkins

```bash
sudo usermod -aG docker jenkins
sudo systemctl restart jenkins
```

---

## 6. Add GitHub Credentials

1. **Manage Jenkins → Credentials → System → Global credentials**
2. Click **Add Credentials**
3. Kind: **Username with password** or **Secret text** (for GitHub PAT)
4. ID: `github-credentials`

### Generate GitHub Personal Access Token (PAT)

1. GitHub → Settings → Developer settings → Personal access tokens
2. Generate new token with `repo` scope
3. Copy token and save in Jenkins credentials

---

## 7. Create Pipeline Job

1. **New Item** → Name: `devops-cicd-pipeline` → **Pipeline** → OK
2. Under **Pipeline** section:
   - Definition: **Pipeline script from SCM**
   - SCM: **Git**
   - Repository URL: `https://github.com/YOUR_USERNAME/devops-cicd-project.git`
   - Credentials: Select your GitHub credentials
   - Branch: `*/main`
   - Script Path: `Jenkinsfile`
3. Click **Save**

---

## 8. Configure Build Triggers

In the job configuration:

1. Check **GitHub hook trigger for GITScm polling**
2. Save

---

## 9. Test Pipeline Manually

1. Go to job dashboard
2. Click **Build Now**
3. Click build number → **Console Output**
4. Verify all stages pass:
   - Checkout
   - Install Dependencies
   - Run Tests
   - Build Docker Image
   - Push Docker Image
   - Deploy to EC2

---

## 10. Jenkins Useful Commands

```bash
# Restart Jenkins
sudo systemctl restart jenkins

# View Jenkins logs
sudo tail -f /var/log/jenkins/jenkins.log

# Check Jenkins port
sudo netstat -tlnp | grep 8080

# Open firewall for Jenkins (if ufw enabled)
sudo ufw allow 8080
```

---

## 11. Jenkinsfile Pipeline Stages Explained

| Stage | What It Does |
|-------|-------------|
| Checkout | Pulls latest code from GitHub |
| Install Dependencies | Creates venv, installs pip packages |
| Run Tests | Executes `pytest tests/ -v` |
| Build Docker Image | Runs `docker build` with build number tag |
| Push Docker Image | Tags image for local registry |
| Deploy to EC2 | Runs `scripts/deploy.sh` (main branch only) |
