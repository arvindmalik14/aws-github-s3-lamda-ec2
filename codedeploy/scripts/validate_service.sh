#!/bin/bash
set -euo pipefail

for i in $(seq 1 10); do
  if curl -sf http://localhost:8080/actuator/health | grep -q '"status":"UP"'; then
    echo "order-service is healthy"
    exit 0
  fi
  echo "Waiting for order-service to become healthy ($i/10)..."
  sleep 5
done

echo "order-service failed health check"
exit 1
