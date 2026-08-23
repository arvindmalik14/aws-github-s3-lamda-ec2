#!/bin/bash
set -euo pipefail

sudo systemctl daemon-reload
sudo systemctl start order-service
