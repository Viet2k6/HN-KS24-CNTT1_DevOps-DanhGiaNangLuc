#!/bin/sh
docker rm -f pg-tim-kiem || true
docker run -d \
  --name pg-tim-kiem \
  --restart unless-stopped \
  --memory=256m \
  -e POSTGRES_DB=timkiem \
  -e POSTGRES_USER=tk \
  -e POSTGRES_PASSWORD=tk2026 \
  -p 5436:5432 \
  -v pgdata-tk:/var/lib/postgresql/data \
  postgres:16-alpine
