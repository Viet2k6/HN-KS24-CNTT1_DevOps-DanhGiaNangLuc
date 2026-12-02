#!/bin/sh
docker rm -f web-static || true
docker run -d \
  --name web-static \
  --restart on-failure:3 \
  -p 8084:80 \
  -v "$(pwd)/intern/site:/usr/share/nginx/html:ro" \
  nginx:1.27-alpine
