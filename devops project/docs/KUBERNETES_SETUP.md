# Kubernetes (Minikube) Setup Guide

Learn basic Kubernetes concepts: Pods, Deployments, Services, and Scaling.

---

## 1. Install kubectl

```bash
# Download kubectl
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"

# Install
sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl

# Verify
kubectl version --client
```

**Windows (PowerShell):**
```powershell
curl.exe -LO "https://dl.k8s.io/release/v1.29.0/bin/windows/amd64/kubectl.exe"
```

---

## 2. Install Minikube

```bash
# Download Minikube
curl -LO https://storage.googleapis.com/minikube/releases/latest/minikube-linux-amd64
sudo install minikube-linux-amd64 /usr/local/bin/minikube

# Verify
minikube version
```

**Windows:** Download installer from https://minikube.sigs.k8s.io/docs/start/

---

## 3. Start Minikube Cluster

```bash
# Start cluster (requires virtualization or Docker)
minikube start --driver=docker

# Verify cluster is running
minikube status
kubectl cluster-info
```

---

## 4. Build Docker Image Inside Minikube

Kubernetes needs the image available in its environment:

```bash
# Point Docker CLI to Minikube's Docker daemon
eval $(minikube docker-env)

# Build image (from project root)
docker build -t devops-cicd-flask-app:latest .

# Verify image exists
docker images | grep devops-cicd
```

---

## 5. Deploy to Kubernetes

```bash
# Apply Deployment (creates Pods)
kubectl apply -f k8s/deployment.yaml

# Apply Service (exposes Pods)
kubectl apply -f k8s/service.yaml

# Wait for pods to be ready
kubectl wait --for=condition=ready pod -l app=devops-flask-app --timeout=60s
```

---

## 6. Verify Deployment

```bash
# View all resources
kubectl get all

# View Pods
kubectl get pods
kubectl get pods -o wide

# View Deployments
kubectl get deployments

# View Services
kubectl get services

# Describe a pod (troubleshooting)
kubectl describe pod <pod-name>

# View pod logs
kubectl logs <pod-name>
```

---

## 7. Access the Application

```bash
# Get service URL
minikube service devops-flask-service --url

# Or use port forwarding
kubectl port-forward service/devops-flask-service 8080:80
# Then open http://localhost:8080
```

---

## 8. Scaling Demonstration

```bash
# Scale to 3 replicas
kubectl scale deployment devops-flask-deployment --replicas=3

# Verify scaling
kubectl get pods
kubectl get deployments

# Scale back to 2
kubectl scale deployment devops-flask-deployment --replicas=2
```

---

## 9. Kubernetes Concepts Demonstrated

### Pods
The smallest deployable unit. Each pod runs one container.

```bash
kubectl get pods
kubectl describe pod <pod-name>
kubectl logs <pod-name>
```

### Deployments
Manages replica sets and ensures desired number of pods are running.

```bash
kubectl get deployments
kubectl describe deployment devops-flask-deployment
```

### Services
Exposes pods to network traffic. Our Service uses NodePort type.

```bash
kubectl get services
kubectl describe service devops-flask-service
```

### Scaling
Increase or decrease the number of pod replicas.

```bash
kubectl scale deployment devops-flask-deployment --replicas=5
```

---

## 10. Cleanup

```bash
# Delete resources
kubectl delete -f k8s/service.yaml
kubectl delete -f k8s/deployment.yaml

# Stop Minikube
minikube stop

# Delete Minikube cluster
minikube delete
```

---

## YAML Files Explained

### deployment.yaml
- `replicas: 2` — Runs 2 pod instances
- `livenessProbe` — Restarts unhealthy pods
- `readinessProbe` — Only routes traffic to ready pods
- `resources` — CPU/memory limits

### service.yaml
- `type: NodePort` — Exposes service on a static port (30080)
- `selector` — Routes traffic to pods with matching labels
- `port: 80` → `targetPort: 5000` — Maps service port to container port
