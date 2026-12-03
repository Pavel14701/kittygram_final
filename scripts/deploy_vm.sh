#!/bin/bash
set -e
PROJECT_DIR="${PROJECT_DIR:-/home/ubuntu/kittygram_final}"
cd "$HOME"
mkdir -p "$PROJECT_DIR"
tar xzf /tmp/deploy.tgz -C "$PROJECT_DIR"
rm -f /tmp/deploy.tgz
cd "$PROJECT_DIR"
sudo docker compose -f docker-compose.production.yml pull
sudo docker compose -f docker-compose.production.yml down --remove-orphans
sudo docker compose -f docker-compose.production.yml up -d --no-build
sleep 15
sudo docker compose -f docker-compose.production.yml exec -T backend python manage.py migrate --noinput
sudo docker compose -f docker-compose.production.yml exec -T backend python manage.py collectstatic --noinput
sudo docker image prune -f
sudo docker ps --format '{{.Names}}: {{.Status}}'
