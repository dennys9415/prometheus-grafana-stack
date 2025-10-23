#!/bin/bash

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
TIMEOUT=10
RETRIES=3

echo "Starting health check of monitoring stack..."
echo "==========================================="

# Function to check service health
check_service() {
    local name=$1
    local url=$2
    local endpoint=$3
    
    for i in $(seq 1 $RETRIES); do
        if curl -f -s --connect-timeout $TIMEOUT "$url$endpoint" > /dev/null; then
            echo -e "${GREEN}✓${NC} $name is healthy"
            return 0
        fi
        sleep 2
    done
    
    echo -e "${RED}✗${NC} $name is unhealthy"
    return 1
}

# Function to check container status
check_container() {
    local name=$1
    local status=$(docker-compose ps -q "$name" | xargs docker inspect --format='{{.State.Status}}' 2>/dev/null || echo "missing")
    
    if [ "$status" = "running" ]; then
        echo -e "${GREEN}✓${NC} Container $name is $status"
        return 0
    else
        echo -e "${RED}✗${NC} Container $name is $status"
        return 1
    fi
}

# Check all containers
echo "Checking container status..."
check_container prometheus
check_container grafana
check_container alertmanager
check_container node-exporter
check_container nginx

echo ""

# Check service health endpoints
echo "Checking service health..."
check_service "Prometheus" "http://localhost:9090" "/-/healthy"
check_service "Grafana" "http://localhost:3000" "/api/health"
check_service "Alertmanager" "http://localhost:9093" "/-/healthy"
check_service "Node Exporter" "http://localhost:9100" "/metrics"

echo ""

# Check Prometheus targets
echo "Checking Prometheus targets..."
TARGETS_HEALTHY=$(curl -s http://localhost:9090/api/v1/targets | jq -r '.data.activeTargets[] | select(.health == "up") | .scrapePool' | wc -l)
TARGETS_TOTAL=$(curl -s http://localhost:9090/api/v1/targets | jq -r '.data.activeTargets[] | .scrapePool' | wc -l)

echo -e "Prometheus targets: ${GREEN}$TARGETS_HEALTHY/${TARGETS_TOTAL} healthy${NC}"

# Check disk space
echo ""
echo "Checking disk space..."
DISK_USAGE=$(df -h / | awk 'NR==2 {print $5}' | sed 's/%//')
if [ "$DISK_USAGE" -gt 90 ]; then
    echo -e "${RED}✗${NC} Disk usage is high: ${DISK_USAGE}%"
elif [ "$DISK_USAGE" -gt 80 ]; then
    echo -e "${YELLOW}⚠${NC} Disk usage is moderate: ${DISK_USAGE}%"
else
    echo -e "${GREEN}✓${NC} Disk usage is normal: ${DISK_USAGE}%"
fi

# Check memory usage
MEMORY_USAGE=$(free | awk 'NR==2{printf "%.2f", $3*100/$2}')
if (( $(echo "$MEMORY_USAGE > 90" | bc -l) )); then
    echo -e "${RED}✗${NC} Memory usage is high: ${MEMORY_USAGE}%"
elif (( $(echo "$MEMORY_USAGE > 80" | bc -l) )); then
    echo -e "${YELLOW}⚠${NC} Memory usage is moderate: ${MEMORY_USAGE}%"
else
    echo -e "${GREEN}✓${NC} Memory usage is normal: ${MEMORY_USAGE}%"
fi

# Check for firing alerts
echo ""
echo "Checking alert status..."
FIRING_ALERTS=$(curl -s http://localhost:9090/api/v1/alerts | jq -r '.data.alerts[] | select(.state == "firing") | .labels.alertname' | wc -l)

if [ "$FIRING_ALERTS" -gt 0 ]; then
    echo -e "${YELLOW}⚠${NC} There are $FIRING_ALERTS firing alerts"
    echo "Firing alerts:"
    curl -s http://localhost:9090/api/v1/alerts | jq -r '.data.alerts[] | select(.state == "firing") | "- " + .labels.alertname'
else
    echo -e "${GREEN}✓${NC} No firing alerts"
fi

echo ""
echo "Health check completed at $(date)"