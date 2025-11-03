# Big Pickle Deployment - 100 Instances

🥒 **Ultra-fast Docker deployment for 100 Big Pickle instances with load balancing and monitoring**

## Quick Start

```bash
# Deploy 100 instances
./deploy.sh

# Deploy with custom replica count
./deploy.sh 150

# Monitor in real-time
./monitor.sh
```

## Architecture

- **100 Container Instances**: Each running optimized Nginx + Big Pickle
- **Load Balancer**: High-performance Nginx reverse proxy
- **Monitoring**: Prometheus + Grafana stack
- **Auto-scaling**: Dynamic scaling support
- **Health Checks**: Built-in health monitoring

## Performance Features

- **Multi-stage Docker builds** for minimal image size
- **Resource limits** (0.1 CPU, 64MB RAM per instance)
- **Gzip compression** and static asset caching
- **Connection pooling** and keep-alive
- **Rate limiting** and DDoS protection
- **Parallel builds** for faster deployment

## Access URLs

- **Main App**: http://localhost
- **Health Check**: http://localhost/health
- **Prometheus**: http://localhost:9090
- **Grafana**: http://localhost:3000 (admin/admin123)

## Scaling Commands

```bash
# Scale up to 200 instances
docker-compose up -d --scale big-pickle=200

# Scale down to 50 instances  
docker-compose up -d --scale big-pickle=50

# Check status
docker-compose ps

# View resource usage
docker stats
```

## Monitoring

Real-time monitoring includes:
- Container health status
- CPU and memory usage
- Network I/O
- Load balancer response time
- System load metrics

## Optimization Features

- **Least connections** load balancing
- **Static asset caching** (1 year)
- **Gzip compression** (level 6)
- **Connection limits** (20 per IP)
- **Rate limiting** (10 req/s per IP)
- **Health checks** with auto-restart
- **Resource constraints** to prevent overload

## Deployment Time

- **Build**: ~2-3 minutes (parallel)
- **Deploy**: ~1-2 minutes for 100 instances
- **Health Check**: ~30-60 seconds

Total deployment time: **~5 minutes** for 100 optimized instances!