FROM prom/alertmanager:latest

# Copy custom configuration
COPY alertmanager.yml /etc/alertmanager/
COPY templates/ /etc/alertmanager/templates/

# Create non-root user
USER nobody

# Expose Alertmanager port
EXPOSE 9093

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
  CMD wget --no-verbose --tries=1 --spider http://localhost:9093/-/healthy || exit 1