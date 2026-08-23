#!/bin/bash
set -euo pipefail

if sudo systemctl is-active --quiet order-service; then
  sudo systemctl stop order-service
fi
