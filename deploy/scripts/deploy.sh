#!/bin/bash
set -euo pipefail

SERVER="root@189.12.99.116"
DEPLOY_DIR="/opt/effront-academy"
PROJECT_DIR="$(cd "$(dirname "$0")/../.." && pwd)"

echo "========================================"
echo " Effront Academy - Deploy"
echo "========================================"
echo " Server: $SERVER"
echo " Source: $PROJECT_DIR"
echo ""

echo "[1/5] Syncing project to server..."
rsync -avz --delete \
  --exclude='.git' \
  --exclude='.git-old-sha1' \
  --exclude='node_modules' \
  --exclude='vendor/bundle' \
  --exclude='tmp' \
  --exclude='log' \
  --exclude='.env' \
  --exclude='devdocs' \
  --exclude='lab-server' \
  "$PROJECT_DIR/" "$SERVER:$DEPLOY_DIR/src/"

echo "[2/5] Building containers on server..."
ssh "$SERVER" "cd $DEPLOY_DIR/src && docker compose -f docker/docker-compose.production.yml --env-file $DEPLOY_DIR/.env build --no-cache"

echo "[3/5] Stopping old containers (if any)..."
ssh "$SERVER" "cd $DEPLOY_DIR/src && docker compose -f docker/docker-compose.production.yml --env-file $DEPLOY_DIR/.env down --remove-orphans 2>/dev/null || true"

echo "[4/5] Starting containers..."
ssh "$SERVER" "cd $DEPLOY_DIR/src && docker compose -f docker/docker-compose.production.yml --env-file $DEPLOY_DIR/.env up -d"

echo "[5/5] Waiting for health checks..."
sleep 10

ssh "$SERVER" "docker ps --format 'table {{.Names}}\t{{.Status}}' | grep academy"

echo ""
echo "========================================"
echo " Deploy complete!"
echo " API:  http://127.0.0.1:3001/up"
echo " Web:  http://127.0.0.1:3002/"
echo " Site: https://academy.effront.gg (after DNS + SSL)"
echo "========================================"
