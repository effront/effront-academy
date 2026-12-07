#!/bin/bash
set -euo pipefail

SERVER="root@${DEPLOY_HOST:?Set DEPLOY_HOST}"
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
ssh "$SERVER" <<'REMOTE'
cd /opt/effront-academy/src
docker compose -f docker/docker-compose.production.yml --env-file /opt/effront-academy/.env build --no-cache
REMOTE

echo "[3/5] Stopping old containers (if any)..."
ssh "$SERVER" <<'REMOTE'
cd /opt/effront-academy/src
docker compose -f docker/docker-compose.production.yml --env-file /opt/effront-academy/.env down --remove-orphans 2>/dev/null || true
REMOTE

echo "[4/5] Starting containers..."
ssh "$SERVER" <<'REMOTE'
cd /opt/effront-academy/src
docker compose -f docker/docker-compose.production.yml --env-file /opt/effront-academy/.env up -d
REMOTE

echo "[5/5] Waiting for health checks..."
sleep 10

ssh "$SERVER" <<'REMOTE'
docker ps --format 'table {{.Names}}\t{{.Status}}' | grep academy
REMOTE

echo ""
echo "========================================"
echo " Deploy complete!"
echo " API:  http://127.0.0.1:3001/up"
echo " Web:  http://127.0.0.1:3002/"
echo " Site: https://academy.effront.gg (after DNS + SSL)"
echo "========================================"
