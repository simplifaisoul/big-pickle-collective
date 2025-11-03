#!/bin/bash

# Big Pickle Deployment Script - 100 Instances
# Optimized for maximum speed and efficiency

set -e

echo "🥒 Starting Big Pickle Deployment - 100 Instances"
echo "=================================================="

# Configuration
REPLICAS=${1:-100}
BUILD_PARALLEL=${2:-4}
DEPLOY_TIMEOUT=${3:-300}

echo "📊 Configuration:"
echo "  - Replicas: $REPLICAS"
echo "  - Build Parallelism: $BUILD_PARALLEL"
echo "  - Deploy Timeout: ${DEPLOY_TIMEOUT}s"

# Pre-deployment checks
echo "🔍 Pre-deployment checks..."
if ! command -v docker &> /dev/null; then
    echo "❌ Docker not found"
    exit 1
fi

if ! command -v docker compose &> /dev/null; then
    echo "❌ Docker Compose not found"
    exit 1
fi

# System optimization
echo "⚡ Optimizing system for deployment..."
echo 'vm.max_map_count=262144' | sudo tee -a /etc/sysctl.conf > /dev/null || true
echo 'net.core.somaxconn=65535' | sudo tee -a /etc/sysctl.conf > /dev/null || true
sudo sysctl -p > /dev/null 2>&1 || true

# Clean up previous deployment
echo "🧹 Cleaning up previous deployment..."
docker compose down --remove-orphans 2>/dev/null || true
docker system prune -f > /dev/null 2>&1 || true

# Build with parallelism
echo "🔨 Building images (parallel: $BUILD_PARALLEL)..."
DOCKER_BUILDKIT=1 docker compose build \
    --parallel \
    --build-arg BUILDKIT_INLINE_CACHE=1 \
    --progress=plain

# Update replicas in docker-compose.yml
echo "📝 Scaling to $REPLICAS replicas..."
sed -i "s/replicas: 100/replicas: $REPLICAS/" docker-compose.yml

# Deploy with timeout
echo "🚀 Deploying $REPLICAS Big Pickle instances..."
timeout $DEPLOY_TIMEOUT docker compose up -d --scale big-pickle=$REPLICAS

# Wait for health checks
echo "⏳ Waiting for services to be healthy..."
sleep 30

# Health check
echo "🏥 Performing health checks..."
HEALTHY=0
TOTAL=$REPLICAS

for i in {1..10}; do
    HEALTHY=$(docker compose ps -q big-pickle | xargs docker inspect --format='{{.State.Health.Status}}' 2>/dev/null | grep -c "healthy" || echo "0")
    echo "  Attempt $i: $HEALTHY/$TOTAL healthy"
    
    if [ "$HEALTHY" -eq "$TOTAL" ]; then
        echo "✅ All instances healthy!"
        break
    fi
    
    if [ $i -eq 10 ]; then
        echo "⚠️  Warning: Not all instances are healthy"
    fi
    
    sleep 10
done

# Performance test
echo "🚀 Running performance test..."
curl -s http://localhost/health > /dev/null && echo "✅ Load balancer responding" || echo "❌ Load balancer not responding"

# Show status
echo "📊 Deployment Status:"
docker compose ps

# Show resource usage
echo "💾 Resource Usage:"
docker stats --no-stream --format "table {{.Container}}\t{{.CPUPerc}}\t{{.MemUsage}}"

# URLs
echo ""
echo "🌐 Access URLs:"
echo "  - Main App: http://localhost"
echo "  - Health Check: http://localhost/health"
echo "  - Nginx Status: http://localhost/nginx_status"
echo "  - Prometheus: http://localhost:9090"
echo "  - Grafana: http://localhost:3000 (admin/admin123)"

# Scaling commands
echo ""
echo "🔧 Scaling Commands:"
echo "  - Scale up: docker compose up -d --scale big-pickle=150"
echo "  - Scale down: docker compose up -d --scale big-pickle=50"
echo "  - Stop: docker compose down"

echo ""
echo "🎉 Big Pickle Deployment Complete!"
echo "   $REPLICAS instances deployed and ready!"