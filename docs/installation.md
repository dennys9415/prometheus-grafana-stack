# Installation Guide

## Prerequisites

### System Requirements

- **Minimum**: 2 CPU cores, 4GB RAM, 20GB disk space
- **Recommended**: 4 CPU cores, 8GB RAM, 50GB disk space
- Docker Engine 20.10+
- Docker Compose 2.0+

### Supported Platforms

- Linux (Ubuntu 18.04+, CentOS 7+)
- macOS 10.15+
- Windows 10/11 with WSL2

## Quick Installation

### 1. Clone the Repository

```bash
git clone https://github.com/your-org/prometheus-grafana-stack.git
cd prometheus-grafana-stack
```

### 2. Run Automated Deployment

```bash
chmod +x scripts/deploy.sh
./scripts/deploy.sh
```

### 3. Manual Deployment

```bash
# Copy environment file
cp .env.example .env

# Edit configuration (optional)
nano .env

# Start the stack
docker-compose up -d

# Verify services
docker-compose ps
```

## Detailed Installation

### Step 1: Install Docker and Docker Compose

Ubuntu/Debian:

```bash
# Install Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sh get-docker.sh

# Install Docker Compose
sudo curl -L "https://github.com/docker/compose/releases/download/v2.12.2/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose

# Add user to docker group
sudo usermod -aG docker $USER
```

CentOS/RHEL:

```bash
# Install Docker
sudo yum install -y yum-utils
sudo yum-config-manager --add-repo https://download.docker.com/linux/centos/docker-ce.repo
sudo yum install docker-ce docker-ce-cli containerd.io

# Start Docker
sudo systemctl start docker
sudo systemctl enable docker
```

### Step 2: Configure Firewall (if needed)

```bash
# Open required ports
sudo ufw allow 3000/tcp  # Grafana
sudo ufw allow 9090/tcp  # Prometheus
sudo ufw allow 9093/tcp  # Alertmanager
sudo ufw allow 9100/tcp  # Node Exporter
```

### Step 3: Deploy the Stack

```bash
# Create necessary directories
mkdir -p prometheus/data grafana/data alertmanager/data

# Set permissions
chmod -R 755 prometheus/data grafana/data alertmanager/data

# Deploy
docker-compose up -d
```

### Step 4: Verify Installation

Check all services are running:

```bash
docker-compose ps
```

Expected output:

| Name            |     Command                 | State   |        Ports            |
|-----------------|-----------------------------|---------|-------------------------|
| alertmanager    | /bin/alertmanager --c ...   | Up      | 0.0.0.0:9093->9093/tcp  |
| grafana         | /run.sh                     | Up      | 0.0.0.0:3000->3000/tcp  |
| node-exporter   | /bin/node_exporter -- ...   | Up      | 0.0.0.0:9100->9100/tcp  |
| prometheus      | /bin/prometheus --con ...   | Up      | 0.0.0.0:9090->9090/tcp  |
---

### Step 5: Access the Services

* Grafana: http://localhost:3000 (admin/admin)

* Prometheus: http://localhost:9090

* Alertmanager: http://localhost:9093

* Node Exporter: http://localhost:9100

## Production Deployment

### 1. Security Hardening

```bash
# Change default passwords in .env
GRAFANA_PASSWORD=strong_password_here

# Enable HTTPS (using reverse proxy)
# Set up authentication
# Configure firewall rules
```

### 2. Resource Limits

Edit docker-compose.yml:

```yaml
services:
  prometheus:
    deploy:
      resources:
        limits:
          memory: 4G
          cpus: '2.0'
```

### 3. Persistent Storage

Configure external volumes:

```yaml
volumes:
  prometheus_data:
    driver: local
    driver_opts:
      type: none
      o: bind
      device: /mnt/prometheus/data
```

### 4. Monitoring the Monitor

Deploy additional monitoring:

```bash
docker-compose -f docker-compose.monitoring.yml up -d
```

## Troubleshooting Installation

### Common Issues

1. Port conflicts: Change ports in docker-compose.yml

2. Permission errors: Run chmod 755 on data directories

3. Memory issues: Increase Docker memory allocation

4. Network issues: Check firewall and Docker network settings

### Verification Steps

```bash
# Check service health
curl http://localhost:9090/-/healthy  # Prometheus
curl http://localhost:3000/api/health # Grafana

# Check logs
docker-compose logs prometheus
docker-compose logs grafana

# Check metrics
curl http://localhost:9100/metrics    # Node Exporter
```

## Next Steps

1. Configure alerts in prometheus/alerts.yml

2. Import dashboards to Grafana

3. Set up notifications in Alertmanager

4. Add custom metrics from your applications

5. Configure backups using scripts/backup.sh