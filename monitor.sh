#!/bin/bash

# Big Pickle Monitoring Script
# Real-time monitoring for 100 instances

echo "🥒 Big Pickle Monitor - Real-time Stats"
echo "======================================"

while true; do
    clear
    echo "📊 $(date)"
    echo ""
    
    # Container stats
    echo "🏭 Container Status:"
    docker-compose ps big-pickle | head -10
    echo ""
    
    # Resource usage
    echo "💾 Resource Usage:"
    docker stats --no-stream --format "table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.NetIO}}" | head -11
    echo ""
    
    # Health check
    echo "🏥 Health Status:"
    HEALTHY=$(docker-compose ps -q big-pickle | xargs docker inspect --format='{{.State.Health.Status}}' 2>/dev/null | grep -c "healthy" || echo "0")
    UNHEALTHY=$(docker-compose ps -q big-pickle | xargs docker inspect --format='{{.State.Health.Status}}' 2>/dev/null | grep -c "unhealthy" || echo "0")
    TOTAL=$(docker-compose ps -q big-pickle | wc -l)
    echo "  Healthy: $HEALTHY/$TOTAL"
    echo "  Unhealthy: $UNHEALTHY/$TOTAL"
    echo ""
    
    # Load balancer status
    echo "⚖️  Load Balancer:"
    if curl -s http://localhost/health > /dev/null; then
        echo "  ✅ Responding"
    else
        echo "  ❌ Not responding"
    fi
    echo ""
    
    # System load
    echo "🖥️  System Load:"
    echo "  Load: $(uptime | awk -F'load average:' '{ print $2 }')"
    echo "  Memory: $(free -h | awk '/^Mem:/ {print $3 "/" $2}')"
    echo "  Disk: $(df -h / | awk 'NR==2 {print $3 "/" $2 " (" $5 ")"}')"
    echo ""
    
    echo "Press Ctrl+C to exit..."
    sleep 5
done