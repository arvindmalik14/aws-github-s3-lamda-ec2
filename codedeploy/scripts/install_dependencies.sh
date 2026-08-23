#!/bin/bash
set -euo pipefail

if ! command -v java &>/dev/null; then
  sudo yum install -y java-21-amazon-corretto-headless
fi

sudo mkdir -p /opt/order-service

if [ ! -f /etc/systemd/system/order-service.service ]; then
  sudo tee /etc/systemd/system/order-service.service > /dev/null <<'EOF'
[Unit]
Description=order-service Spring Boot application
After=network.target

[Service]
Type=simple
WorkingDirectory=/opt/order-service
ExecStart=/usr/bin/java -jar /opt/order-service/order-service.jar
SuccessExitStatus=143
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF
  sudo systemctl daemon-reload
  sudo systemctl enable order-service
fi
