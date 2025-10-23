FROM prom/prometheus:latest

# Create non-root user
RUN groupadd -r prometheus && useradd -r -g prometheus prometheus

# Copy configuration files
COPY prometheus.yml /etc/prometheus/
COPY alerts.yml /etc/prometheus/
COPY rules/ /etc/prometheus/rules/

# Set permissions
RUN chown -R prometheus:prometheus /etc/prometheus /prometheus

# Switch to non-root user
USER prometheus

# Expose Prometheus port
EXPOSE 9090

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
  CMD wget --no-verbose --tries=1 --spider http://localhost:9090/-/healthy || exit 1

# Default command
CMD ["--config.file=/etc/prometheus/prometheus.yml", \
     "--storage.tsdb.path=/prometheus", \
     "--web.console.libraries=/etc/prometheus/console_libraries", \
     "--web.console.templates=/etc/prometheus/consoles", \
     "--storage.tsdb.retention.time=30d", \
     "--web.enable-lifecycle", \
     "--web.enable-admin-api"]