#!/bin/bash
# =============================================================================
# DevOps CI/CD - Automated Deployment Script
# Deploys Docker container on AWS EC2 Ubuntu server
# Usage: ./scripts/deploy.sh [BUILD_NUMBER]
# =============================================================================

set -euo pipefail

# Configuration - Update these values for your environment
APP_NAME="devops-cicd-flask-app"
CONTAINER_NAME="devops-flask-app"
APP_PORT=5000
HOST_PORT=5000
BUILD_NUMBER="${1:-latest}"
IMAGE_TAG="${APP_NAME}:${BUILD_NUMBER}"
LOG_FILE="/var/log/devops-deploy.log"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log() {
    echo -e "${GREEN}[$(date '+%Y-%m-%d %H:%M:%S')]${NC} $1" | tee -a "$LOG_FILE"
}

error() {
    echo -e "${RED}[ERROR]${NC} $1" | tee -a "$LOG_FILE"
    exit 1
}

warn() {
    echo -e "${YELLOW}[WARN]${NC} $1" | tee -a "$LOG_FILE"
}

# Pre-flight checks
preflight_checks() {
    log "Running pre-flight checks..."

    if ! command -v docker &> /dev/null; then
        error "Docker is not installed. Run: sudo apt install docker.io"
    fi

    if ! docker info &> /dev/null; then
        error "Docker daemon is not running. Run: sudo systemctl start docker"
    fi

    log "Pre-flight checks passed."
}

# Stop and remove existing container
cleanup_old_container() {
    log "Cleaning up old container..."

    if docker ps -a --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
        docker stop "$CONTAINER_NAME" 2>/dev/null || true
        docker rm "$CONTAINER_NAME" 2>/dev/null || true
        log "Removed old container: ${CONTAINER_NAME}"
    else
        warn "No existing container found. Fresh deployment."
    fi
}

# Build Docker image (if running on EC2 directly)
build_image() {
    log "Building Docker image: ${IMAGE_TAG}..."

    if [ -f "Dockerfile" ]; then
        docker build -t "$IMAGE_TAG" -t "${APP_NAME}:latest" .
        log "Image built successfully."
    else
        warn "Dockerfile not found. Assuming image already exists."
    fi
}

# Deploy container
deploy_container() {
    log "Deploying container: ${CONTAINER_NAME}..."

    docker run -d \
        --name "$CONTAINER_NAME" \
        --restart unless-stopped \
        -p "${HOST_PORT}:${APP_PORT}" \
        -e APP_ENV=production \
        -e APP_VERSION="$BUILD_NUMBER" \
        -e HOSTNAME="$(hostname)" \
        "$IMAGE_TAG"

    log "Container deployed on port ${HOST_PORT}."
}

# Health check
health_check() {
    log "Running health check..."

    local max_retries=10
    local retry=0

    while [ $retry -lt $max_retries ]; do
        if curl -sf "http://localhost:${HOST_PORT}/health" > /dev/null 2>&1; then
            log "Health check passed!"
            curl -s "http://localhost:${HOST_PORT}/health" | tee -a "$LOG_FILE"
            return 0
        fi
        retry=$((retry + 1))
        warn "Health check attempt ${retry}/${max_retries} failed. Retrying in 3s..."
        sleep 3
    done

    error "Health check failed after ${max_retries} attempts."
}

# Show deployment status
show_status() {
    log "=== Deployment Status ==="
    docker ps --filter "name=${CONTAINER_NAME}" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
    log "Application URL: http://$(curl -s ifconfig.me 2>/dev/null || echo 'localhost'):${HOST_PORT}"
    log "Health endpoint: http://localhost:${HOST_PORT}/health"
}

# Main execution
main() {
    log "========================================="
    log "  DevOps CI/CD Deployment Started"
    log "  Build: ${BUILD_NUMBER}"
    log "========================================="

    preflight_checks
    cleanup_old_container
    build_image
    deploy_container
    health_check
    show_status

    log "Deployment completed successfully!"
}

main "$@"
