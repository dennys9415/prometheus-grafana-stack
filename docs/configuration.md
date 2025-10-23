# Configuration Guide

## Environment Variables

Create a `.env` file from `.env.example`:

```bash
# Grafana Configuration
GRAFANA_USER=admin
GRAFANA_PASSWORD=secure_password_here

# Alert Manager SMTP
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USER=your-email@gmail.com
SMTP_PASSWORD=your-app-password

# Slack Webhook
SLACK_WEBHOOK_URL=https://hooks.slack.com/services/XXX/XXX/XXX

# Timezone
TZ=UTC
```

## Prometheus Configuration

### Adding New Scrape Targets

Edit prometheus/prometheus.yml:

```yaml
scrape_configs:
  - job_name: 'my-application'
    static_configs:
      - targets: ['my-app:8080']
    metrics_path: '/metrics'
    scrape_interval: 30s
```

### Custom Alert Rules

Create new files in prometheus/rules/:

```yaml
# prometheus/rules/my_app_rules.yml
groups:
  - name: my_app.alerts
    rules:
      - alert: MyAppHighErrorRate
        expr: rate(my_app_errors_total[5m]) > 0.1
        for: 2m
        labels:
          severity: critical
        annotations:
          summary: "High error rate in MyApp"
```

## Grafana Configuration

### Adding Data Sources

Edit grafana/provisioning/datasources/datasource.yml:

```yaml
datasources:
  - name: 'My Prometheus'
    type: prometheus
    access: proxy
    url: http://prometheus:9090
    isDefault: false
```

### Adding Dashboards

Place JSON files in grafana/dashboards/ and update grafana/provisioning/dashboards/dashboard.yml.

## Alertmanager Configuration

### Notification Receivers

Edit alertmanager/alertmanager.yml:

```yaml
receivers:
  - name: 'my-team'
    email_configs:
      - to: 'team@company.com'
    slack_configs:
      - channel: '#my-team-alerts'
```

### Alert Routing

```yaml
route:
  routes:
    - match:
        team: my-team
      receiver: my-team
      group_wait: 10s
      group_interval: 10s
```

## Reverse Proxy Configuration

### Nginx Setup

Edit nginx/nginx.conf to add new routes:

```nginx
location /my-app/ {
    proxy_pass http://my-app:8080/;
    proxy_set_header Host $host;
}
```

## Security Configuration

### Changing Default Passwords

* Grafana: Set GF_SECURITY_ADMIN_PASSWORD in .env

* Alertmanager: Use external authentication

* Enable HTTPS in production

### Network Security

```yaml
# In docker-compose.yml
networks:
  monitoring:
    driver: bridge
    internal: false  # Set to true for internal only
```

## Performance Configuration

### Resource Limits

```yaml
# In docker-compose.yml
services:
  prometheus:
    deploy:
      resources:
        limits:
          memory: 2G
          cpus: '1.0'
```

### Storage Configuration

```yaml
volumes:
  prometheus_data:
    driver: local
    driver_opts:
      type: none
      o: bind
      device: /path/to/prometheus/data
```

## Backup Configuration

### Automated Backups

Configure backup schedule in scripts/backup.sh:

```bash
# Run daily at 2 AM
0 2 * * * /path/to/prometheus-grafana-stack/scripts/backup.sh
```

### Retention Policies

* Prometheus: 15-30 days

* Grafana: Configuration and dashboards

* Alertmanager: Silences and notifications