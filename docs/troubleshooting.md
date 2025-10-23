# Troubleshooting Guide

## Common Issues and Solutions

### 1. Services Not Starting

**Problem**: Docker containers fail to start

**Solution**:
```bash
# Check Docker logs
docker-compose logs [service-name]

# Check disk space
df -h

# Check memory
free -h

# Restart services
docker-compose down
docker-compose up -d
```

### 2. Prometheus Configuration Errors

Problem: Prometheus fails to start due to config issues

Solution:

```bash
# Validate configuration
docker run --rm -v $(pwd)/prometheus:/etc/prometheus prom/prometheus:latest \
  promtool check config /etc/prometheus/prometheus.yml

# Check syntax in YAML files
yamllint prometheus/*.yml
```

### 3. Grafana Login Issues

Problem: Cannot login to Grafana

Solution:

```bash
# Reset admin password
docker exec -it grafana grafana-cli admin reset-admin-password newpassword

# Check Grafana logs
docker-compose logs grafana
```

### 4. Alertmanager Not Receiving Alerts
Problem: Alerts not reaching Alertmanager

Solution:

```bash
# Check Prometheus-Alertmanager connection
curl http://localhost:9090/api/v1/alertmanagers

# Check Alertmanager status
curl http://localhost:9093/api/v1/status

# Verify configuration
docker-compose exec alertmanager amtool check-config /etc/alertmanager/alertmanager.yml
```

### 5. High Resource Usage

Problem: Monitoring stack using too much CPU/Memory

Solution:

* Adjust scrape intervals in prometheus/prometheus.yml

* Reduce retention period: --storage.tsdb.retention.time=7d

* Increase resource limits in docker-compose.yml

### 6. Dashboard Data Missing
Problem: Grafana dashboards show "No data"

Solution:

* Check if Prometheus is scraping targets: http://localhost:9090/targets

* Verify data source configuration in Grafana

* Check time range in dashboard

### 7. Disk Space Running Low

Problem: Prometheus data directory filling up

Solution:

```bash
# Clean up old data
docker-compose exec prometheus prometheus tsdb clean

# Increase retention or add storage
# In prometheus.yml: --storage.tsdb.retention.time=15d
```

## Log Analysis

### Prometheus Logs

```bash
docker-compose logs prometheus | grep -i error
```

### Grafana Logs

```bash
docker-compose logs grafana | grep -i error
```

### Alertmanager Logs

```bash
docker-compose logs alertmanager | grep -i error
```

## Performance Tuning

### Reduce Scrape Intervals

```yaml
# In prometheus.yml
scrape_interval: 30s
evaluation_interval: 30s
```

### Limit Series Retention

```yaml
# In docker-compose.yml for Prometheus
command:
  - '--storage.tsdb.retention.time=15d'
```

## Network Issues

### Check Container Connectivity

```bash
docker-compose exec prometheus ping alertmanager
docker-compose exec grafana ping prometheus
```

### Firewall Rules

Ensure ports 3000, 9090, 9093 are accessible if using reverse proxy.