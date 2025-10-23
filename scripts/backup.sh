#!/bin/bash

set -e

# Configuration
BACKUP_DIR="./backup"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_NAME="monitoring_backup_$TIMESTAMP"
RETENTION_DAYS=7

echo "Starting monitoring stack backup..."

# Create backup directory
mkdir -p "$BACKUP_DIR/$BACKUP_NAME"

# Backup Prometheus data
echo "Backing up Prometheus data..."
docker-compose exec -T prometheus tar czf - /prometheus > "$BACKUP_DIR/$BACKUP_NAME/prometheus_data.tar.gz" 2>/dev/null || echo "Prometheus data backup skipped"

# Backup Grafana data
echo "Backing up Grafana data..."
docker-compose exec -T grafana tar czf - /var/lib/grafana > "$BACKUP_DIR/$BACKUP_NAME/grafana_data.tar.gz" 2>/dev/null || echo "Grafana data backup skipped"

# Backup Alertmanager data
echo "Backing up Alertmanager data..."
docker-compose exec -T alertmanager tar czf - /alertmanager > "$BACKUP_DIR/$BACKUP_NAME/alertmanager_data.tar.gz" 2>/dev/null || echo "Alertmanager data backup skipped"

# Backup configurations
echo "Backing up configurations..."
tar czf "$BACKUP_DIR/$BACKUP_NAME/configurations.tar.gz" \
    prometheus/ \
    grafana/ \
    alertmanager/ \
    nginx/ \
    docker-compose.yml \
    .env 2>/dev/null || echo "Some configurations may not be backed up"

# Create backup manifest
cat > "$BACKUP_DIR/$BACKUP_NAME/backup_manifest.txt" << EOF
Backup created: $(date)
Services:
- Prometheus: $(docker-compose ps prometheus | grep -c Up)/1
- Grafana: $(docker-compose ps grafana | grep -c Up)/1
- Alertmanager: $(docker-compose ps alertmanager | grep -c Up)/1
- Node Exporter: $(docker-compose ps node-exporter | grep -c Up)/1
EOF

# Create restore script
cat > "$BACKUP_DIR/$BACKUP_NAME/restore.sh" << 'EOF'
#!/bin/bash
set -e
echo "Restoring monitoring stack from backup..."

# Stop services
docker-compose down

# Restore Prometheus data
if [ -f "prometheus_data.tar.gz" ]; then
    echo "Restoring Prometheus data..."
    docker volume rm prometheus-grafana-stack_prometheus_data 2>/dev/null || true
    docker-compose up -d prometheus
    sleep 10
    tar xzf prometheus_data.tar.gz -C /tmp/
    docker cp /tmp/prometheus/. prometheus-grafana-stack_prometheus_1:/prometheus/
    docker-compose restart prometheus
fi

# Restore Grafana data
if [ -f "grafana_data.tar.gz" ]; then
    echo "Restoring Grafana data..."
    docker volume rm prometheus-grafana-stack_grafana_data 2>/dev/null || true
    docker-compose up -d grafana
    sleep 10
    tar xzf grafana_data.tar.gz -C /tmp/
    docker cp /tmp/var/lib/grafana/. prometheus-grafana-stack_grafana_1:/var/lib/grafana/
    docker-compose restart grafana
fi

# Restore configurations
if [ -f "configurations.tar.gz" ]; then
    echo "Restoring configurations..."
    tar xzf configurations.tar.gz
fi

# Start all services
docker-compose up -d

echo "Restore completed!"
EOF

chmod +x "$BACKUP_DIR/$BACKUP_NAME/restore.sh"

# Create final archive
echo "Creating backup archive..."
tar czf "$BACKUP_DIR/$BACKUP_NAME.tar.gz" -C "$BACKUP_DIR" "$BACKUP_NAME"
rm -rf "$BACKUP_DIR/$BACKUP_NAME"

# Clean up old backups
echo "Cleaning up old backups..."
find "$BACKUP_DIR" -name "monitoring_backup_*.tar.gz" -mtime +$RETENTION_DAYS -delete

echo "Backup completed: $BACKUP_DIR/$BACKUP_NAME.tar.gz"
echo "Backup size: $(du -h "$BACKUP_DIR/$BACKUP_NAME.tar.gz" | cut -f1)"