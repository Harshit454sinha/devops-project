# DevOps CI/CD Pipeline Automation Project

[![Python](https://img.shields.io/badge/Python-3.11-blue.svg)](https://python.org)
[![Flask](https://img.shields.io/badge/Flask-3.0-green.svg)](https://flask.palletsprojects.com)
[![Docker](https://img.shields.io/badge/Docker-Containerized-blue.svg)](https://docker.com)
[![Jenkins](https://img.shields.io/badge/Jenkins-CI%2FCD-red.svg)](https://jenkins.io)
[![Kubernetes](https://img.shields.io/badge/Kubernetes-Orchestration-326CE5.svg)](https://kubernetes.io)
[![AWS](https://img.shields.io/badge/AWS-EC2-orange.svg)](https://aws.amazon.com)

> End-to-end DevOps project for B.Tech CS students — automate build, test, containerize, and deploy a Flask web app using Jenkins, Docker, GitHub, AWS EC2, and Kubernetes.

---

## What This Project Does

This project demonstrates a **complete DevOps lifecycle**:

1. Developer writes code and pushes to **GitHub**
2. **GitHub Webhook** automatically triggers **Jenkins**
3. Jenkins **builds**, **tests**, and **creates a Docker image**
4. A Bash script **deploys** the container on **AWS EC2**
5. The same app can run on **Kubernetes** with scaling

**One-line summary for interviews:**
> "I built an automated CI/CD pipeline that deploys a containerized Flask application from GitHub to AWS EC2 using Jenkins, with Kubernetes manifests for orchestration."

---

## Documentation

| Document | Purpose |
|----------|---------|
| **[PROJECT_EXPLANATION_AND_INTERVIEW_GUIDE.md](docs/PROJECT_EXPLANATION_AND_INTERVIEW_GUIDE.md)** | Full project explanation + campus interview Q&A (read this before interviews) |
| [AWS_EC2_SETUP.md](docs/AWS_EC2_SETUP.md) | EC2 instance setup commands |
| [JENKINS_SETUP.md](docs/JENKINS_SETUP.md) | Jenkins installation and pipeline job |
| [DOCKER_SETUP.md](docs/DOCKER_SETUP.md) | Docker installation and commands |
| [KUBERNETES_SETUP.md](docs/KUBERNETES_SETUP.md) | Minikube, kubectl, scaling |
| [GITHUB_WEBHOOK.md](docs/GITHUB_WEBHOOK.md) | Webhook configuration steps |

---

## Architecture

```mermaid
flowchart TB
    subgraph DEV["1. Development"]
        DEV1[Developer writes code]
        DEV2[Git commit & push]
        DEV1 --> DEV2
    end

    subgraph GH["2. Version Control"]
        GH1[GitHub Repository]
        GH2[GitHub Webhook]
        DEV2 --> GH1
        GH1 --> GH2
    end

    subgraph JENKINS["3. CI/CD - Jenkins Pipeline"]
        J1[Checkout Code]
        J2[Install Dependencies]
        J3[Run Tests - pytest]
        J4[Build Docker Image]
        J5[Tag Image]
        J6[Deploy via Bash Script]
        GH2 -->|HTTP POST trigger| J1
        J1 --> J2 --> J3 --> J4 --> J5 --> J6
    end

    subgraph AWS["4. Cloud Deployment - AWS EC2"]
        EC2[Ubuntu EC2 Instance]
        DOCKER[Docker Container]
        APP[Flask App :5000]
        J6 --> EC2
        EC2 --> DOCKER --> APP
    end

    subgraph K8S["5. Orchestration - Kubernetes"]
        DEP[Deployment YAML]
        POD[Pods x2]
        SVC[Service NodePort :30080]
        DEP --> POD --> SVC
    end

    J4 -.->|Same Docker image| DEP
```

### End-to-End Flow

```
Code Change → git push → GitHub Webhook → Jenkins Pipeline
    → Checkout → Test → Docker Build → deploy.sh → EC2 Container Running
                                                          ↓
                                              Kubernetes (optional scaling)
```

---

## Project Structure

```
devops-cicd-project/
│
├── app/                          # Application source code
│   ├── app.py                    # Flask routes: /, /health, /api/info
│   └── templates/index.html      # Web UI landing page
│
├── tests/
│   └── test_app.py               # Unit tests (3 test cases)
│
├── k8s/                          # Kubernetes manifests
│   ├── deployment.yaml           # Pods, replicas, probes
│   └── service.yaml              # NodePort service
│
├── scripts/
│   └── deploy.sh                 # Automated EC2 deployment script
│
├── docs/                         # Setup guides + interview guide
│   ├── PROJECT_EXPLANATION_AND_INTERVIEW_GUIDE.md   # ★ Interview prep
│   ├── AWS_EC2_SETUP.md
│   ├── JENKINS_SETUP.md
│   ├── DOCKER_SETUP.md
│   ├── KUBERNETES_SETUP.md
│   └── GITHUB_WEBHOOK.md
│
├── Dockerfile                    # Container image definition
├── docker-compose.yml            # Local development setup
├── Jenkinsfile                   # CI/CD pipeline (6 stages)
├── requirements.txt              # Python dependencies
├── .gitignore
└── README.md
```

---

## Technology Stack

| Category | Tools Used | Role in Project |
|----------|-----------|-----------------|
| **Language** | Python 3.11 | Backend application |
| **Framework** | Flask + Gunicorn | Web server and API |
| **Testing** | pytest | Automated unit tests in CI |
| **Version Control** | Git, GitHub | Source code management |
| **CI/CD** | Jenkins, Jenkinsfile | Automated pipeline |
| **Trigger** | GitHub Webhooks | Auto-start pipeline on push |
| **Containerization** | Docker | Package app with dependencies |
| **Orchestration** | Kubernetes (Minikube) | Pod management and scaling |
| **Cloud** | AWS EC2 | Production-like deployment |
| **Scripting** | Bash, Linux | Deployment automation |
| **Local Dev** | docker-compose | Run app locally |

---

## Quick Start

### Option A: Run with Python

```bash
python3 -m venv venv
source venv/bin/activate          # Windows: venv\Scripts\activate
pip install -r requirements.txt
python app/app.py
```

Visit: http://localhost:5000

### Option B: Run with Docker

```bash
docker build -t devops-cicd-flask-app:latest .
docker run -d -p 5000:5000 --name devops-flask-app devops-cicd-flask-app:latest
curl http://localhost:5000/health
```

### Option C: Run with docker-compose

```bash
docker-compose up -d
docker-compose ps
```

### Run Tests

```bash
pytest tests/ -v
```

Expected output: **3 passed**

---

## Jenkins Pipeline Stages

| Stage | What Happens | Why It Matters |
|-------|-------------|----------------|
| **Checkout** | Pull latest code from GitHub | Always build from correct source |
| **Install Dependencies** | Create venv, pip install | Reproducible build environment |
| **Run Tests** | `pytest tests/ -v` | Catch bugs before deployment |
| **Build Docker Image** | `docker build` with build number tag | Create deployable artifact |
| **Push Docker Image** | Tag image locally | Version tracking |
| **Deploy to EC2** | Run `scripts/deploy.sh` | Automated production deployment |

Pipeline only deploys on the **`main`** branch (see `when { branch 'main' }` in Jenkinsfile).

---

## API Endpoints

| Endpoint | Method | Response | Use Case |
|----------|--------|----------|----------|
| `/` | GET | HTML landing page | User-facing UI |
| `/health` | GET | `{"status": "healthy", ...}` | Health checks (Docker, K8s probes) |
| `/api/info` | GET | App metadata JSON | Monitoring and debugging |

---

## Kubernetes Deployment

```bash
minikube start
eval $(minikube docker-env)
docker build -t devops-cicd-flask-app:latest .

kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml

kubectl get pods
kubectl get services
kubectl scale deployment devops-flask-deployment --replicas=3
minikube service devops-flask-service --url
```

---

## Implementation Phases

| Phase | Task | Guide |
|-------|------|-------|
| 1 | Build Flask app + tests | This README — Quick Start |
| 2 | Dockerize application | [DOCKER_SETUP.md](docs/DOCKER_SETUP.md) |
| 3 | Push to GitHub | `git init`, `git push` |
| 4 | Setup AWS EC2 | [AWS_EC2_SETUP.md](docs/AWS_EC2_SETUP.md) |
| 5 | Install Jenkins + pipeline | [JENKINS_SETUP.md](docs/JENKINS_SETUP.md) |
| 6 | Configure GitHub Webhook | [GITHUB_WEBHOOK.md](docs/GITHUB_WEBHOOK.md) |
| 7 | Deploy on Kubernetes | [KUBERNETES_SETUP.md](docs/KUBERNETES_SETUP.md) |
| 8 | End-to-end test | Push code → verify Jenkins → verify EC2 |

---

## Campus Interview Preparation

Before any campus or internship interview, read:

### [docs/PROJECT_EXPLANATION_AND_INTERVIEW_GUIDE.md](docs/PROJECT_EXPLANATION_AND_INTERVIEW_GUIDE.md)

This guide includes:

- 30-second, 1-minute, and 3-minute project pitches
- Simple explanations of every technology
- Architecture walkthrough for interviewers
- 25+ common interview questions with sample answers
- Challenges faced and solutions
- Demo script (what to show live)
- Resume bullet points

---

## Resume Bullet Points

1. Designed and implemented an end-to-end **CI/CD pipeline** using **Jenkins**, **Docker**, and **GitHub Webhooks** to automate build, test, and deployment of a Python Flask application on **AWS EC2**, reducing manual deployment effort.

2. **Containerized** a web application using **Docker** with health checks and environment-based configuration, enabling consistent deployments across development and production on **Linux**-based cloud servers.

3. Deployed and managed workloads on **Kubernetes** using Deployment and Service YAML manifests, demonstrating **Pod** lifecycle management, **replica scaling**, and **NodePort** service exposure.

4. Automated cloud deployment using **Bash shell scripting** and **Linux** commands, integrating **Git**, **Jenkins pipeline automation**, and **AWS EC2** for a complete **DevOps** workflow.

---

## Screenshots for Portfolio

| # | Capture This | Command / Location |
|---|-------------|-------------------|
| 1 | App in browser | http://localhost:5000 |
| 2 | Tests passing | `pytest tests/ -v` |
| 3 | Docker image | `docker images` |
| 4 | Container running | `docker ps` |
| 5 | Health endpoint | http://localhost:5000/health |
| 6 | Jenkins pipeline success | Jenkins Dashboard |
| 7 | GitHub webhook | Repo → Settings → Webhooks |
| 8 | EC2 instance running | AWS Console |
| 9 | App on EC2 IP | http://\<EC2_IP\>:5000 |
| 10 | Kubernetes pods | `kubectl get pods` |

---

## Troubleshooting

| Problem | Fix |
|---------|-----|
| Jenkins cannot run Docker | `sudo usermod -aG docker jenkins && sudo systemctl restart jenkins` |
| Webhook not triggering | Verify Jenkins URL is public; check `/github-webhook/` endpoint |
| Cannot access app on EC2 | Open port 5000 in EC2 Security Group |
| K8s pod CrashLoopBackOff | `kubectl logs <pod-name>`; rebuild image inside Minikube |
| deploy.sh permission denied | `chmod +x scripts/deploy.sh` |

---

## Prerequisites

- Git and GitHub account
- Python 3.11+ (or Docker)
- AWS account (Free Tier)
- Ubuntu VM or EC2 for Jenkins (8 GB RAM recommended)
- Basic Linux command knowledge

---

## Author

B.Tech Computer Science Student — DevOps / Cloud Computing Project

**License:** Open source for educational use.
