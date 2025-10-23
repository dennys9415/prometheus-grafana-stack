# Prometheus Grafana Stack

A complete, production-ready monitoring stack with comprehensive alerting using Prometheus, Grafana, and Alertmanager.

## 🚀 Features

- **Prometheus** - Multi-dimensional metrics collection and storage
- **Grafana** - Advanced visualization and dashboards
- **Alertmanager** - Flexible alert routing and notification
- **Node Exporter** - System and hardware metrics
- **cAdvisor** - Container metrics
- **Pre-configured Alerts** - CPU, memory, disk, service health
- **Pre-built Dashboards** - System, Docker, and application monitoring
- **Reverse Proxy** - Nginx for unified access
- **Security** - Built-in security best practices

## 📦 Quick Start

### Prerequisites
- Docker and Docker Compose
- 2GB+ RAM
- 10GB+ free disk space

### Deployment

1. **Clone and deploy:**
```bash
git clone https://github.com/your-org/prometheus-grafana-stack.git
cd prometheus-grafana-stack
chmod +x scripts/deploy.sh
./scripts/deploy.sh
```

2. **Or manually:**

```bash
cp .env.example .env
# Edit .env with your configuration
docker-compose up -d
```

## Access Points

* Grafana: http://localhost:3000 (admin/admin)

* Prometheus: http://localhost:9090

* Alertmanager: http://localhost:9093

* Node Exporter: http://localhost:9100

* cAdvisor: http://localhost:8080

## 🔧 Configuration

### Environment Variables

Copy .env.example to .env and configure:

```bash
# Grafana
GRAFANA_USER=admin
GRAFANA_PASSWORD=securepassword

# Alerting
SMTP_HOST=smtp.gmail.com
SMTP_USER=your-email@gmail.com
SMTP_PASSWORD=your-app-password
SLACK_WEBHOOK_URL=https://hooks.slack.com/services/...
```

### Adding Custom Alerts

Edit prometheus/alerts.yml or add files to prometheus/rules/:

```yaml
- alert: CustomServiceAlert
  expr: up{job="my-service"} == 0
  for: 2m
  labels:
    severity: critical
  annotations:
    summary: "Service {{ $labels.job }} is down"
```

### Adding Dashboards

Place JSON dashboard files in grafana/dashboards/ and they will be auto-loaded.

## 📊 Pre-configured Alerts

### Host Monitoring

* High CPU usage (>80% for 5m)

* High memory usage (>85% for 5m)

* Low disk space (>80% for 5m)

* Disk predicted to fill in 4 hours

* Out of memory (<5% available)

* Network interface errors

### Service Monitoring

* Service down (up == 0)

* Prometheus-Alertmanager connectivity

* Configuration reload failures

### Docker Monitoring

* Container frequent restarts

* High container CPU usage

## 🛠️ Development

### Project Structure

```
prometheus-grafana-stack/
├── .github/
│   └── workflows/
│       ├── ci-cd.yml
│       └── security-scan.yml
├── docker-compose.yml
├── docker-compose.override.yml
├── prometheus/
│   ├── prometheus.yml
│   ├── alerts.yml
│   ├── rules/
│   │   ├── node_rules.yml
│   │   ├── docker_rules.yml
│   │   └── application_rules.yml
│   └── Dockerfile
├── grafana/
│   ├── provisioning/
│   │   ├── dashboards/
│   │   │   └── dashboard.yml
│   │   └── datasources/
│   │       └── datasource.yml
│   ├── dashboards/
│   │   ├── node-exporter-full.json
│   │   ├── docker-monitoring.json
│   │   └── alert-status.json
│   ├── config/
│   │   └── grafana.ini
│   └── Dockerfile
├── alertmanager/
│   ├── alertmanager.yml
│   ├── templates/
│   │   └── email.tmpl
│   └── Dockerfile
├── node-exporter/
│   └── docker-compose.yml
├── nginx/
│   ├── nginx.conf
│   └── Dockerfile
├── scripts/
│   ├── deploy.sh
│   ├── backup.sh
│   └── health-check.sh
├── docs/
│   ├── installation.md
│   ├── configuration.md
│   └── troubleshooting.md
├── examples/
│   ├── custom-alerts/
│   └── custom-dashboards/
├── .env.example
├── .gitignore
├── README.md
├── CHANGELOG.md
├── CONTRIBUTING.md
├── LICENSE
└── docker-compose.monitoring.yml
```

```
prometheus-grafana-stack/
├── prometheus/          # Prometheus configuration
├── grafana/            # Grafana configuration and dashboards
├── alertmanager/       # Alertmanager configuration
├── nginx/              # Reverse proxy configuration
├── scripts/            # Deployment and maintenance scripts
└── docs/               # Documentation
```

### Adding New Services

1. Add scrape config to prometheus/prometheus.yml

2. Create alert rules in prometheus/rules/

3. Add dashboard to grafana/dashboards/

## 🚨 Alerting

### Notification Channels

* Email (SMTP)

* Slack

* Webhooks

* Custom templates

### Alert Routing

* Critical alerts → On-call team + Slack

* Warning alerts → Infrastructure team

* Service-specific → Team channels

## 🔒 Security

* Default passwords should be changed

* Reverse proxy with unified access

* Network isolation with Docker networks

* Regular security updates

## 📈 Monitoring Coverage

* Infrastructure: CPU, memory, disk, network

* Containers: Resource usage, restarts, performance

* Services: Availability, response times, errors

* Business: Custom application metrics

## 🤝 Contributing

Please read CONTRIBUTING.md for details on our code of conduct and development process.

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🙏 Acknowledgments

* Prometheus community

* Grafana Labs

* CNCF ecosystem