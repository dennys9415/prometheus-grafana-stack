.PHONY: help start stop restart logs clean deploy validate

help:
	@echo "Available commands:"
	@echo "  start    - Start the monitoring stack"
	@echo "  stop     - Stop the monitoring stack"
	@echo "  restart  - Restart the monitoring stack"
	@echo "  logs     - Show logs from all services"
	@echo "  clean    - Remove all containers and volumes"
	@echo "  deploy   - Deploy the stack (uses deploy.sh)"
	@echo "  validate - Validate configuration files"

start:
	docker-compose up -d

stop:
	docker-compose down

restart: stop start

logs:
	docker-compose logs -f

clean:
	docker-compose down -v
	docker system prune -f

deploy:
	./scripts/deploy.sh

validate:
	docker run --rm -v $(PWD)/prometheus:/etc/prometheus prom/prometheus:latest \
		promtool check config /etc/prometheus/prometheus.yml