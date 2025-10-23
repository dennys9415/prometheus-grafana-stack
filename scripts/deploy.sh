#!/bin/bash

set -e

echo "Deploying Prometheus-Grafana Stack..."

# Check if docker is installed
if ! command -v docker &> /dev/null; then
    echo "Docker is not installed. Please install Docker first."
    exit 1
fi

# Check if docker-compose is installed
if ! command -v docker-compose &> /dev/null; then
    echo "Docker Compose is not installed. Please install Docker Compose first."
    exit 1
fi

# Create necessary directories
mkdir -p prometheus/data grafana/data alertmanager/data

# Set permissions
chmod -R 755 prometheus/data grafana/data alertmanager/data

# Copy environment file if it doesn't exist
if [ ! -f .env ]; then
    echo "Copying .env.example to .env..."
    cp .env.example .env
    echo "Please update .env file with your configuration before starting the stack."
    exit 1
fi

# Start the stack
echo "Starting the monitoring stack..."
docker-compose up -d

# Wait for services to start
echo "Waiting for services to start..."
sleep 30

# Check service status
echo "Service status:"
docker-compose ps

echo "Deployment completed!"
echo ""
echo "Access your monitoring stack:"
echo "Grafana: http://localhost:3000 (admin:admin)"
echo "Prometheus: http://localhost:9090"
echo "Alertmanager: http://localhost:9093"
echo ""
echo "Run 'docker-compose logs -f' to see the logs"