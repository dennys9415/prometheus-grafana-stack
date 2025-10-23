FROM grafana/grafana:latest

# Install plugins
ENV GF_INSTALL_PLUGINS="grafana-piechart-panel,grafana-worldmap-panel,grafana-clock-panel"

# Copy custom configuration
COPY config/grafana.ini /etc/grafana/grafana.ini
COPY provisioning/ /etc/grafana/provisioning/
COPY dashboards/ /var/lib/grafana/dashboards/

# Create dashboard directory
USER root
RUN mkdir -p /var/lib/grafana/dashboards && \
    chown -R grafana:grafana /var/lib/grafana/dashboards
USER grafana

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=30s --retries=3 \
  CMD curl -f http://localhost:3000/api/health || exit 1