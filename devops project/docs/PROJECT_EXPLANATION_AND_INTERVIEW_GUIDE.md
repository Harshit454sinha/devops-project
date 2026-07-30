# DevOps CI/CD Project — Full Explanation & Campus Interview Guide

> **Purpose of this document:** Read this before campus placements, internship interviews, or viva. It explains every part of the project in simple language and gives you ready answers for common interviewer questions.

---

## Table of Contents

1. [Project Overview](#1-project-overview)
2. [30-Second / 1-Minute / 3-Minute Pitch](#2-project-pitch-templates)
3. [Problem Statement & Solution](#3-problem-statement--solution)
4. [Architecture Deep Dive](#4-architecture-deep-dive)
5. [Technology-by-Technology Explanation](#5-technology-by-technology-explanation)
6. [File-by-File Walkthrough](#6-file-by-file-walkthrough)
7. [Complete Workflow Step-by-Step](#7-complete-workflow-step-by-step)
8. [DevOps Concepts Used](#8-devops-concepts-used)
9. [Campus Interview Q&A (25+ Questions)](#9-campus-interview-qa)
10. [Challenges & How I Solved Them](#10-challenges--how-i-solved-them)
11. [What I Learned](#11-what-i-learned)
12. [Live Demo Script for Interview](#12-live-demo-script-for-interview)
13. [Resume & LinkedIn Tips](#13-resume--linkedin-tips)

---

## 1. Project Overview

### Project Title
**DevOps CI/CD Pipeline Automation using Jenkins, Docker, GitHub, AWS EC2, and Kubernetes**

### What Did I Build?
I built a **Python Flask web application** and created a fully automated pipeline that:

- Stores code on **GitHub**
- Automatically triggers **Jenkins** when code is pushed
- **Builds** and **tests** the application
- **Packages** it into a **Docker** container
- **Deploys** it on an **AWS EC2** Ubuntu server using a **Bash script**
- Can also run on **Kubernetes** with multiple replicas (scaling)

### Why Did I Build This?
In real companies, developers don't manually copy code to servers. They use **automation** so that:

- Every code change is **tested** before deployment
- Deployment is **fast** and **repeatable**
- Human errors are **reduced**
- The team follows **DevOps best practices**

This project proves I understand that entire process hands-on.

---

## 2. Project Pitch Templates

### 30-Second Pitch (Elevator Intro)

> "I built a DevOps CI/CD project where I automated the deployment of a Python Flask application. When I push code to GitHub, a webhook triggers Jenkins, which runs tests, builds a Docker image, and deploys the app on AWS EC2. I also created Kubernetes YAML files to demonstrate pod scaling. It covers the full DevOps lifecycle — from code to cloud."

### 1-Minute Pitch (Most Common in Campus Interviews)

> "My project is called DevOps CI/CD Pipeline Automation.
>
> I developed a Flask web application with health check APIs and unit tests using pytest. Then I containerized it using Docker so the app runs the same everywhere.
>
> For CI/CD, I configured Jenkins with a Jenkinsfile that has six stages: checkout, install dependencies, run tests, build Docker image, tag the image, and deploy. GitHub Webhooks automatically trigger this pipeline whenever I push to the main branch.
>
> For deployment, I wrote a Bash script that runs on an AWS EC2 Ubuntu server. It stops the old container, builds a new image, starts a fresh container, and verifies health.
>
> Additionally, I deployed the same application on Kubernetes using Deployment and Service YAML files, and demonstrated scaling from 2 to 3 replicas.
>
> This project helped me understand Git, Jenkins, Docker, AWS, Kubernetes, Linux scripting, and automation — all core skills for a DevOps Engineer role."

### 3-Minute Pitch (Technical Round / Deep Dive)

Use the 1-minute pitch, then add:

> "Let me explain the architecture. The developer pushes code to GitHub. GitHub sends an HTTP POST request to Jenkins via a webhook. Jenkins pulls the code, creates a Python virtual environment, installs dependencies from requirements.txt, and runs pytest. If all tests pass, Jenkins builds a Docker image tagged with the build number.
>
> The deploy stage runs only on the main branch. It executes deploy.sh, which performs pre-flight checks — verifying Docker is installed and running — then removes the old container, builds the new image, starts the container on port 5000, and hits the /health endpoint to confirm success.
>
> For Kubernetes, I used Minikube locally. The Deployment manifest defines 2 replicas with liveness and readiness probes on /health. The Service exposes the pods via NodePort 30080. I demonstrated scaling with kubectl scale.
>
> The key DevOps principles I applied are: Continuous Integration (automated testing on every push), Continuous Delivery (automated deployment to EC2), Infrastructure as Code (Dockerfile, Jenkinsfile, K8s YAML), and shift-left testing (tests run before deployment)."

---

## 3. Problem Statement & Solution

### Problem (What Interviewer Wants to Hear)

**Manual deployment problems:**
- Developer copies files manually to server → error-prone
- No automated testing before release → bugs reach production
- "Works on my machine" issue → different environments behave differently
- Slow release cycle → takes hours to deploy
- No rollback strategy → hard to recover from failures

### My Solution

| Problem | My Solution |
|---------|------------|
| Manual deployment | Jenkins pipeline + Bash deploy script |
| No testing | pytest stage in Jenkins — pipeline fails if tests fail |
| Environment inconsistency | Docker container packages app + dependencies |
| Slow releases | GitHub Webhook triggers pipeline automatically on push |
| No monitoring | `/health` endpoint used by Docker, Jenkins, and Kubernetes probes |
| Cannot scale | Kubernetes Deployment with replica scaling |

---

## 4. Architecture Deep Dive

### High-Level Architecture (Draw This on Whiteboard)

```
┌─────────────┐     push      ┌──────────────┐    webhook    ┌─────────────┐
│  Developer  │ ──────────►  │    GitHub    │ ────────────►  │   Jenkins   │
│  (Git)      │              │  Repository  │                │   Server    │
└─────────────┘              └──────────────┘                └──────┬──────┘
                                                                    │
                              ┌─────────────────────────────────────┤
                              │                                     │
                              ▼                                     ▼
                    ┌─────────────────┐                   ┌─────────────────┐
                    │  Run pytest     │                   │  docker build   │
                    │  (Unit Tests)   │                   │  (Create Image) │
                    └─────────────────┘                   └────────┬────────┘
                                                                     │
                                                                     ▼
                                                          ┌─────────────────┐
                                                          │  deploy.sh      │
                                                          │  (Bash Script)  │
                                                          └────────┬────────┘
                                                                   │
                                                                   ▼
                                                          ┌─────────────────┐
                                                          │  AWS EC2        │
                                                          │  Docker Container│
                                                          │  Flask :5000    │
                                                          └─────────────────┘

                    ┌─────────────────────────────────────────────────────┐
                    │  Kubernetes (Minikube) — Parallel Deployment Path   │
                    │  Deployment → Pods (x2) → Service (NodePort 30080) │
                    └─────────────────────────────────────────────────────┘
```

### Data Flow in One Push

1. You edit `app/app.py` locally
2. `git add .` → `git commit -m "message"` → `git push origin main`
3. GitHub sends webhook POST to `http://JENKINS_IP:8080/github-webhook/`
4. Jenkins starts Build #N
5. Stage 1: Clones repo from GitHub
6. Stage 2: `pip install -r requirements.txt`
7. Stage 3: `pytest tests/ -v` — if FAIL, pipeline stops here
8. Stage 4: `docker build -t devops-cicd-flask-app:N .`
9. Stage 5: Tags image locally
10. Stage 6: `./scripts/deploy.sh N` on EC2
11. App live at `http://EC2_PUBLIC_IP:5000`

---

## 5. Technology-by-Technology Explanation

### 5.1 Git & GitHub

**What is it?**
- **Git** = version control tool on your computer (tracks code changes)
- **GitHub** = cloud platform to store Git repositories online

**Why used in project?**
- Store all project source code
- Track every change with commit history
- Trigger CI/CD pipeline via webhooks on push

**How I used it:**
```bash
git init
git add .
git commit -m "Initial commit"
git remote add origin https://github.com/username/devops-cicd-project.git
git push -u origin main
```

**Interview answer:**
> "Git helps me track code versions. GitHub hosts the repository and sends a webhook to Jenkins whenever I push code, which starts the automated pipeline."

**Key terms to know:**
| Term | Meaning |
|------|---------|
| Repository (repo) | Project folder on GitHub |
| Commit | Saved snapshot of code |
| Branch | Parallel version of code (I use `main`) |
| Clone | Copy repo to local machine |
| Push | Upload local commits to GitHub |
| Pull | Download changes from GitHub |

---

### 5.2 Jenkins & CI/CD

**What is it?**
- **Jenkins** = open-source automation server for building, testing, and deploying software
- **CI (Continuous Integration)** = automatically build and test code on every change
- **CD (Continuous Delivery/Deployment)** = automatically deploy tested code to servers

**Why used in project?**
- Automate the entire build-test-deploy cycle
- No manual steps after `git push`
- Pipeline defined as code in `Jenkinsfile`

**How I used it — 6 Pipeline Stages:**

| Stage | Command / Action |
|-------|-----------------|
| Checkout | `checkout scm` — pull from GitHub |
| Install Dependencies | `pip install -r requirements.txt` |
| Run Tests | `pytest tests/ -v` |
| Build Docker Image | `docker build -t app:BUILD_NUMBER .` |
| Push Docker Image | Tag image locally |
| Deploy to EC2 | `./scripts/deploy.sh BUILD_NUMBER` |

**Interview answer:**
> "Jenkins is my CI/CD server. I defined the pipeline in a Jenkinsfile using declarative pipeline syntax. It has six stages. The deploy stage only runs on the main branch using a `when { branch 'main' }` condition. If any stage fails, the pipeline stops and nothing gets deployed."

**Key terms:**
| Term | Meaning |
|------|---------|
| Pipeline | Automated sequence of steps |
| Jenkinsfile | Pipeline definition stored in Git |
| Build | One execution of the pipeline |
| Agent | Machine that runs the pipeline (`agent any`) |
| Stage | Logical group of steps (e.g., "Run Tests") |
| Post actions | Runs after pipeline (success/failure/always) |

---

### 5.3 GitHub Webhooks

**What is it?**
A webhook is an HTTP callback — GitHub automatically sends a notification to Jenkins when an event happens (like a push).

**Why used?**
- Eliminates manual "Build Now" click in Jenkins
- True automation: push code → pipeline starts

**How configured:**
- GitHub → Repository Settings → Webhooks → Add webhook
- Payload URL: `http://JENKINS_IP:8080/github-webhook/`
- Content type: `application/json`
- Event: "Just the push event"

**Interview answer:**
> "When I push code to GitHub, GitHub sends an HTTP POST request to my Jenkins server's webhook endpoint. Jenkins receives this and automatically starts the pipeline. This is event-driven automation — no human intervention needed."

---

### 5.4 Docker

**What is it?**
Docker packages an application with all its dependencies into a **container** — a lightweight, portable unit that runs consistently on any machine.

**Why used?**
- Solves "works on my machine" problem
- Same image runs on laptop, EC2, and Kubernetes
- Isolates app from host OS

**Key concepts:**

| Concept | Explanation | In My Project |
|---------|-------------|---------------|
| **Image** | Read-only template/blueprint | `devops-cicd-flask-app:latest` |
| **Container** | Running instance of an image | `devops-flask-app` on EC2 |
| **Dockerfile** | Recipe to build an image | `Dockerfile` in project root |
| **docker build** | Create image from Dockerfile | Jenkins Stage 4 |
| **docker run** | Start a container | `deploy.sh` script |

**My Dockerfile explained line by line:**

```dockerfile
FROM python:3.11-slim          # Base image with Python
WORKDIR /app                   # Working directory inside container
COPY requirements.txt .        # Copy dependencies first (caching)
RUN pip install -r requirements.txt   # Install packages
COPY app/ ./app/               # Copy application code
EXPOSE 5000                    # Document the port
HEALTHCHECK ... curl /health   # Auto health monitoring
CMD ["gunicorn", ...]          # Production server (not flask dev server)
```

**Interview answer:**
> "I containerized my Flask app using Docker. The Dockerfile uses a slim Python base image, installs dependencies, copies the app, and runs Gunicorn as the production WSGI server. I added a HEALTHCHECK that pings /health every 30 seconds. Jenkins builds this image automatically, and deploy.sh runs it on EC2."

---

### 5.5 AWS EC2

**What is it?**
**EC2 (Elastic Compute Cloud)** = rent a virtual server (VM) in AWS cloud.

**Why used?**
- Simulates real production deployment on a cloud server
- Industry-standard cloud platform
- Free Tier available for students (t2.micro)

**How I used it:**
1. Launched Ubuntu 22.04 instance (t2.micro)
2. Opened Security Group ports: 22 (SSH), 5000 (app), 8080 (Jenkins)
3. SSH into server: `ssh -i key.pem ubuntu@EC2_IP`
4. Installed Docker
5. Cloned repo and ran `deploy.sh`

**Interview answer:**
> "I deployed my containerized application on an AWS EC2 Ubuntu instance. EC2 gives me a virtual Linux server in the cloud. I configured the Security Group to allow inbound traffic on port 5000 for the app and port 8080 for Jenkins. The Bash deployment script automates stopping the old container and starting the new one."

**Key terms:**
| Term | Meaning |
|------|---------|
| Instance | A virtual server |
| AMI | Amazon Machine Image (OS template) — I used Ubuntu 22.04 |
| Security Group | Firewall rules for the instance |
| Key Pair | SSH login credentials (.pem file) |
| Public IP | Address to access server from internet |
| t2.micro | Free Tier eligible instance type |

---

### 5.6 Kubernetes

**What is it?**
Kubernetes (K8s) is a **container orchestration** platform — it manages hundreds/thousands of containers automatically.

**Why used?**
- Demonstrate orchestration skills beyond basic Docker
- Auto-restart failed containers
- Scale application by increasing replicas
- Industry standard for container management

**Key concepts I demonstrated:**

| Concept | What It Is | My Implementation |
|---------|-----------|-------------------|
| **Pod** | Smallest unit — runs 1+ containers | Each pod runs Flask container |
| **Deployment** | Manages pod replicas | `k8s/deployment.yaml` — 2 replicas |
| **Service** | Network access to pods | `k8s/service.yaml` — NodePort 30080 |
| **Replica** | Copy of the application | `replicas: 2` in deployment |
| **Scaling** | Increase/decrease replicas | `kubectl scale --replicas=3` |
| **Probe** | Health check on pod | livenessProbe + readinessProbe on /health |
| **NodePort** | Expose service on static port | Port 30080 on cluster node |

**Interview answer:**
> "I deployed the same Docker image on Kubernetes using Minikube for local learning. The Deployment YAML defines 2 replicas with liveness and readiness probes hitting /health. The Service exposes pods via NodePort 30080. I demonstrated scaling from 2 to 3 replicas using kubectl scale. Kubernetes automatically distributes traffic and restarts unhealthy pods."

**Difference: Docker on EC2 vs Kubernetes**

| Aspect | Docker on EC2 | Kubernetes |
|--------|--------------|------------|
| Scale | Manual — run more containers yourself | Automatic — change replica count |
| Restart | Manual or --restart flag | Automatic pod restart |
| Load balancing | Not built-in | Service handles it |
| Use case | Simple deployments | Production at scale |
| My project | Production deployment path | Orchestration demonstration |

---

### 5.7 Linux & Bash Scripting

**What is it?**
- **Linux** = operating system on EC2 and Jenkins server (Ubuntu)
- **Bash** = shell scripting language for automation

**Why used?**
- Deployment automation without manual steps
- Pre-flight checks before deployment
- Logging and error handling

**What deploy.sh does:**

```
1. preflight_checks()    → Is Docker installed? Is daemon running?
2. cleanup_old_container() → Stop and remove old container
3. build_image()         → docker build with build number tag
4. deploy_container()    → docker run with env vars and port mapping
5. health_check()        → curl /health up to 10 times
6. show_status()         → Print container status and URL
```

**Interview answer:**
> "I wrote a Bash deployment script with functions for pre-flight checks, cleanup, build, deploy, and health verification. It uses `set -euo pipefail` for strict error handling — the script exits immediately on any error. It logs everything to /var/log/devops-deploy.log."

**Important Linux commands I used:**

```bash
# System
sudo apt update && sudo apt upgrade -y
sudo systemctl start docker
sudo systemctl enable jenkins

# Docker
docker build -t image:tag .
docker run -d -p 5000:5000 --name app image:tag
docker ps
docker logs app
docker stop app && docker rm app

# File permissions
chmod +x scripts/deploy.sh

# Networking
curl http://localhost:5000/health
ssh -i key.pem ubuntu@EC2_IP

# Process monitoring
top
df -h
free -h
```

---

### 5.8 Python Flask Application

**What is it?**
Flask is a lightweight Python web framework. I used it because it's simple and ideal for DevOps learning projects.

**My application has 3 endpoints:**

| Route | Purpose |
|-------|---------|
| `GET /` | HTML landing page showing app status |
| `GET /health` | JSON health check — used by Docker, K8s, deploy script |
| `GET /api/info` | Returns app metadata and tech stack |

**Why /health is important:**
- Docker HEALTHCHECK uses it
- Kubernetes liveness/readiness probes use it
- deploy.sh verifies deployment success with it
- In production, load balancers use health endpoints

**Testing with pytest:**
- 3 unit tests covering all endpoints
- Tests run in Jenkins before Docker build
- If tests fail → pipeline stops → no broken code deployed

---

## 6. File-by-File Walkthrough

Use this when interviewer asks "Explain your project files."

| File | What It Does | Interview One-Liner |
|------|-------------|-------------------|
| `app/app.py` | Flask application with 3 routes | "Main application code" |
| `app/templates/index.html` | Landing page UI | "Frontend template" |
| `tests/test_app.py` | 3 pytest unit tests | "Automated tests for CI stage" |
| `requirements.txt` | Python dependencies | "Flask, Gunicorn, pytest versions" |
| `Dockerfile` | Container image recipe | "Defines how to package the app" |
| `docker-compose.yml` | Local multi-container setup | "Run app locally with one command" |
| `Jenkinsfile` | CI/CD pipeline definition | "Pipeline as code — 6 stages" |
| `scripts/deploy.sh` | EC2 deployment automation | "Bash script for zero-downtime deploy" |
| `k8s/deployment.yaml` | K8s pod replica management | "2 replicas with health probes" |
| `k8s/service.yaml` | K8s network exposure | "NodePort service on 30080" |
| `.gitignore` | Exclude venv, secrets from Git | "Security — no secrets in repo" |

---

## 7. Complete Workflow Step-by-Step

### Phase 1: Development
```
Write Flask app → Write tests → Test locally → pytest passes
```

### Phase 2: Containerization
```
Write Dockerfile → docker build → docker run → curl /health → works
```

### Phase 3: Version Control
```
git init → git add → git commit → git push to GitHub
```

### Phase 4: Cloud Setup
```
Create AWS account → Launch EC2 → Configure Security Group → SSH in
→ Install Docker → Clone repo
```

### Phase 5: CI/CD Setup
```
Install Jenkins → Install plugins → Create pipeline job
→ Point to Jenkinsfile in GitHub → Enable webhook trigger
```

### Phase 6: Webhook
```
GitHub Settings → Webhooks → Add Jenkins URL → Test delivery
```

### Phase 7: Kubernetes
```
Install Minikube + kubectl → Build image in Minikube env
→ kubectl apply deployment + service → Verify pods → Scale replicas
```

### Phase 8: End-to-End Test
```
Edit code → git push → Jenkins auto-triggers → All stages green
→ App updated on EC2 → kubectl shows healthy pods
```

---

## 8. DevOps Concepts Used

| Concept | Definition | Where in Project |
|---------|-----------|-----------------|
| **CI (Continuous Integration)** | Merge code frequently, test automatically | Jenkins runs pytest on every push |
| **CD (Continuous Delivery)** | Automatically deploy tested code | deploy.sh runs after successful build |
| **Pipeline as Code** | Pipeline defined in a file in Git | `Jenkinsfile` |
| **Infrastructure as Code** | Infrastructure defined in files | Dockerfile, K8s YAML, Jenkinsfile |
| **Containerization** | Package app with dependencies | Docker |
| **Orchestration** | Manage containers at scale | Kubernetes |
| **Shift-Left Testing** | Test early in pipeline | Tests before Docker build |
| **Health Checks** | Verify app is running correctly | `/health` endpoint |
| **Immutable Infrastructure** | Replace containers, don't patch | deploy.sh removes old, starts new |
| **Version Control** | Track all code changes | Git + GitHub |
| **Automation** | Reduce manual work | Webhook + Jenkins + Bash script |

---

## 9. Campus Interview Q&A

### Basic Questions

**Q1: Tell me about your project.**
> Use the [1-minute pitch](#1-minute-pitch-most-common-in-campus-interviews) from Section 2.

**Q2: What is DevOps?**
> "DevOps is a culture and practice that combines Development and Operations. The goal is to deliver software faster and more reliably through automation, collaboration, and continuous feedback. My project demonstrates this by automating the entire path from code commit to cloud deployment."

**Q3: What is CI/CD?**
> "CI — Continuous Integration — means every code change is automatically built and tested. CD — Continuous Delivery — means tested code is automatically deployed. In my project, Jenkins does CI by running pytest, and CD by running deploy.sh on EC2."

**Q4: Why did you choose Flask over Spring Boot?**
> "Flask is lightweight and quick to set up, which let me focus on DevOps tools rather than application complexity. The DevOps pipeline concepts are the same regardless of language — Jenkins, Docker, and Kubernetes work identically with Java or Python."

**Q5: What is a Dockerfile?**
> "A Dockerfile is a text file with instructions to build a Docker image. It specifies the base image, dependencies, files to copy, ports to expose, and the command to run. My Dockerfile uses Python 3.11 slim, installs requirements, and runs Gunicorn."

**Q6: What is the difference between Docker image and container?**
> "An image is a read-only template — like a class in programming. A container is a running instance of that image — like an object. I build one image with `docker build` and can run multiple containers from it."

**Q7: What is a GitHub Webhook?**
> "It's an HTTP callback. When I push code, GitHub automatically sends a POST request to my Jenkins server, which triggers the pipeline. This makes the process fully automated."

**Q8: What is AWS EC2?**
> "EC2 is Amazon's virtual server service. I rent an Ubuntu Linux machine in the cloud, install Docker on it, and run my containerized application. It's accessible via a public IP address."

---

### Intermediate Questions

**Q9: Explain your Jenkins pipeline stages.**
> "Six stages: (1) Checkout — pull code from GitHub, (2) Install Dependencies — pip install, (3) Run Tests — pytest, (4) Build Docker Image — docker build with build number, (5) Push/Tag Image — version tagging, (6) Deploy to EC2 — runs deploy.sh only on main branch. Post-actions clean the workspace always."

**Q10: What happens if tests fail in Jenkins?**
> "The pipeline stops immediately at the 'Run Tests' stage. Docker build and deployment stages are skipped. This is called 'fail fast' — broken code never reaches production. Jenkins marks the build as failed (red)."

**Q11: What is the purpose of the /health endpoint?**
> "It returns a JSON response with status 'healthy'. Docker uses it for HEALTHCHECK, Kubernetes uses it for liveness and readiness probes, and my deploy.sh script uses it to verify deployment succeeded. In production, load balancers route traffic only to healthy instances."

**Q12: Explain Kubernetes Pod, Deployment, and Service.**
> "A Pod is the smallest deployable unit — it runs my Flask container. A Deployment manages how many pod replicas should run and handles updates. A Service provides a stable network endpoint to access pods — I used NodePort to expose port 30080."

**Q13: What is the difference between liveness and readiness probes?**
> "Liveness probe — is the container alive? If it fails, Kubernetes restarts the pod. Readiness probe — is the container ready to receive traffic? If it fails, Kubernetes removes it from the Service until it's ready. Both in my project check GET /health."

**Q14: How did you handle deployment on EC2?**
> "I wrote deploy.sh — a Bash script that checks Docker is running, stops the old container, builds a new image, starts a new container on port 5000, and verifies /health responds. This gives zero-touch deployment after git push."

**Q15: What is docker-compose used for?**
> "docker-compose.yml lets me run the application locally with a single `docker-compose up` command. It's for local development and testing before pushing to GitHub. It defines the service, ports, environment variables, and health check."

**Q16: What is Gunicorn and why not use Flask's built-in server?**
> "Flask's built-in server is for development only — it's single-threaded and not secure. Gunicorn is a production WSGI server that handles multiple workers and concurrent requests. My Dockerfile uses Gunicorn with 2 workers."

**Q17: What is a Security Group in AWS?**
> "It's a virtual firewall for EC2 instances. I configured inbound rules to allow SSH on port 22, my app on port 5000, and Jenkins on port 8080. Without these rules, traffic would be blocked even if the app is running."

---

### Advanced / Tricky Questions

**Q18: How would you improve this project for production?**
> "I would add: (1) HTTPS/SSL on Jenkins and the app, (2) Docker Hub or AWS ECR for image registry instead of local storage, (3) Ansible or Terraform for infrastructure provisioning, (4) monitoring with Prometheus/Grafana, (5) secrets management instead of plain env vars, (6) multi-stage Dockerfile to reduce image size, (7) staging environment before production deploy."

**Q19: What is the difference between Continuous Delivery and Continuous Deployment?**
> "Continuous Delivery — code is automatically built and tested, deployment to production requires manual approval. Continuous Deployment — every passing build goes directly to production with no human gate. My project is closer to Continuous Deployment for the main branch."

**Q20: How do you rollback if deployment fails?**
> "My deploy.sh runs a health check after deployment. If it fails, the script exits with error. For rollback, I would keep the previous Docker image tagged and modify deploy.sh to revert to the last successful image tag. In Kubernetes, I can use `kubectl rollout undo`."

**Q21: What is .gitignore and why is it important?**
> "It tells Git which files to exclude from the repository — like virtual environments, .env files with secrets, and .pem key files. This prevents accidentally committing sensitive data to GitHub."

**Q22: Explain `set -euo pipefail` in Bash.**
> "-e: exit on any error. -u: error on undefined variables. -o pipefail: fail if any command in a pipeline fails. This makes the deployment script safe — it won't continue if something goes wrong."

**Q23: Why deploy only on main branch?**
> "In my Jenkinsfile, the Deploy stage has `when { branch 'main' }`. Feature branches run build and test stages for validation, but only tested code merged to main gets deployed. This prevents incomplete features from reaching production."

**Q24: What is Minikube?**
> "Minikube runs a single-node Kubernetes cluster locally on my laptop for learning. It's not for production but lets me practice kubectl commands, write YAML manifests, and understand pod scaling without AWS costs."

**Q25: What is the difference between DevOps and Agile?**
> "Agile is a software development methodology focused on iterative delivery and team collaboration. DevOps is a practice that extends Agile principles to operations — automating deployment, infrastructure, and monitoring. They complement each other."

---

## 10. Challenges & How I Solved Them

Use these in "Tell me about a challenge" questions.

| Challenge | Solution |
|-----------|----------|
| Jenkins couldn't run Docker commands | Added Jenkins user to docker group: `sudo usermod -aG docker jenkins` |
| GitHub webhook not triggering Jenkins | Opened port 8080 in Security Group; verified webhook URL ends with `/github-webhook/` |
| App not accessible on EC2 public IP | Added inbound rule for port 5000 in EC2 Security Group |
| Kubernetes pod in CrashLoopBackOff | Built Docker image inside Minikube environment using `eval $(minikube docker-env)` |
| Permission denied on deploy.sh | Ran `chmod +x scripts/deploy.sh` |
| Tests pass locally but fail in Jenkins | Jenkins needed `python3-venv` package installed on the server |

**STAR format example:**

> **Situation:** Jenkins pipeline was failing at the Docker build stage.
> **Task:** I needed Jenkins to execute Docker commands.
> **Action:** I discovered the Jenkins user wasn't in the docker group. I ran `sudo usermod -aG docker jenkins` and restarted Jenkins.
> **Result:** Pipeline completed all 6 stages successfully and deployed to EC2.

---

## 11. What I Learned

Prepare 3-4 learning points:

1. **End-to-end automation** — I learned how code moves from a developer's laptop to a production server without manual steps.

2. **Containerization benefits** — Docker ensures my app runs identically on my laptop, EC2, and Kubernetes.

3. **CI/CD importance** — Automated testing catches bugs before deployment. I won't deploy untested code again.

4. **Cloud fundamentals** — I learned AWS EC2, Security Groups, SSH, and how cloud servers work.

5. **Kubernetes basics** — I understand pods, deployments, services, scaling, and health probes.

6. **Linux skills** — I'm comfortable with shell scripting, systemctl, apt, curl, and file permissions.

---

## 12. Live Demo Script for Interview

If interviewer says "Can you show your project?" — follow this order:

### Demo Part 1: Application (2 min)
```bash
# Show tests passing
pytest tests/ -v

# Show app running
curl http://localhost:5000/health
# Open browser → show landing page
```

### Demo Part 2: Docker (2 min)
```bash
docker images | grep devops
docker ps
docker logs devops-flask-app
```

### Demo Part 3: Jenkins (3 min)
- Open Jenkins dashboard in browser
- Show pipeline job
- Show last successful build with all 6 stages green
- Open Console Output of last build

### Demo Part 4: GitHub (1 min)
- Show repository structure
- Show webhook configuration
- Show recent commits

### Demo Part 5: AWS EC2 (2 min)
- Show app running at `http://EC2_IP:5000`
- SSH into EC2, run `docker ps`

### Demo Part 6: Kubernetes (2 min)
```bash
kubectl get pods
kubectl get services
kubectl get deployments
kubectl scale deployment devops-flask-deployment --replicas=3
kubectl get pods   # show 3 pods now
```

### If Live Demo Is Not Possible
Show screenshots in this order: GitHub repo → Jenkins pipeline → Docker → EC2 app → kubectl pods.

---

## 13. Resume & LinkedIn Tips

### Resume Project Section Format

```
DevOps CI/CD Pipeline Automation                          [GitHub Link]
Technologies: Jenkins, Docker, Kubernetes, AWS EC2, GitHub, Python, Linux

• Designed end-to-end CI/CD pipeline using Jenkins and GitHub Webhooks
• Containerized Flask application with Docker and deployed on AWS EC2
• Created Kubernetes Deployment and Service manifests with replica scaling
• Automated deployment using Bash scripting with health check verification
```

### LinkedIn Project Description
Copy the 1-minute pitch from Section 2 and add your GitHub repository link.

### Keywords for ATS (Applicant Tracking Systems)
Make sure these appear in your resume:
`DevOps`, `CI/CD`, `Jenkins`, `Docker`, `Kubernetes`, `AWS`, `EC2`, `GitHub`, `Git`, `Linux`, `Bash`, `Automation`, `Cloud Computing`, `Containerization`, `Pipeline`, `Flask`, `Python`, `pytest`, `Infrastructure`, `Deployment`

---

## Quick Revision Cheat Sheet (Night Before Interview)

| Topic | Remember This |
|-------|----------------|
| DevOps | Culture of collaboration + automation between Dev and Ops |
| CI | Auto build + test on every commit |
| CD | Auto deploy tested code |
| Docker Image vs Container | Template vs Running instance |
| Jenkinsfile | Pipeline as code in Git |
| Webhook | GitHub notifies Jenkins on push |
| EC2 | Virtual server in AWS cloud |
| Security Group | Firewall for EC2 |
| Kubernetes Pod | Smallest unit, runs containers |
| Deployment | Manages replica count |
| Service | Network access to pods |
| NodePort | Expose service on static port |
| /health | Health check for Docker, K8s, deploy script |
| pytest | Unit testing in CI stage |
| Gunicorn | Production WSGI server |
| deploy.sh | Bash automation for EC2 |
| main branch only | Deploy stage condition in Jenkinsfile |

---

**Good luck with your campus interviews!**

Read the [README.md](../README.md) for setup commands and the `docs/` folder for step-by-step installation guides.
