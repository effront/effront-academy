#!/bin/bash
set -euo pipefail

echo "========================================"
echo " Effront Academy - Server Setup"
echo "========================================"

DEPLOY_DIR="/opt/effront-academy"

echo "[1/6] Creating deploy directory..."
mkdir -p "$DEPLOY_DIR"

echo "[2/6] Generating secrets..."
if [ ! -f "$DEPLOY_DIR/.env" ]; then
  POSTGRES_PASSWORD=$(openssl rand -hex 24)
  REDIS_PASSWORD=$(openssl rand -hex 24)
  SECRET_KEY_BASE=$(openssl rand -hex 64)
  HASHID_SALT=$(openssl rand -hex 32)
  AR_ENCRYPTION_PRIMARY_KEY=$(openssl rand -hex 16)
  AR_ENCRYPTION_DETERMINISTIC_KEY=$(openssl rand -hex 16)
  AR_ENCRYPTION_KEY_DERIVATION_SALT=$(openssl rand -hex 16)

  LAB_TOKEN=$(cat /opt/effront-lab/.env 2>/dev/null | grep LAB_API_TOKEN | cut -d= -f2 || echo "CHANGE_ME")

  cat > "$DEPLOY_DIR/.env" <<EOF
# Postgres
POSTGRES_DB=effront_academy_production
POSTGRES_USER=academy
POSTGRES_PASSWORD=${POSTGRES_PASSWORD}

# Redis
REDIS_PASSWORD=${REDIS_PASSWORD}

# Rails
RAILS_MASTER_KEY=3e56866c151c32a771dbed338f6bc0f1
SECRET_KEY_BASE=${SECRET_KEY_BASE}
HASHID_SALT=${HASHID_SALT}
HASHID_MIN_LENGTH=8
APP_HOST=academy.effront.gg

# ActiveRecord Encryption
AR_ENCRYPTION_PRIMARY_KEY=${AR_ENCRYPTION_PRIMARY_KEY}
AR_ENCRYPTION_DETERMINISTIC_KEY=${AR_ENCRYPTION_DETERMINISTIC_KEY}
AR_ENCRYPTION_KEY_DERIVATION_SALT=${AR_ENCRYPTION_KEY_DERIVATION_SALT}

# Lab server (local - same machine)
LAB_SERVER_TOKEN=${LAB_TOKEN}
WIREGUARD_SERVER_PUBLIC_KEY=H2Bl5BW/NJ6H6LYordXW72l3AZtYvx4WACbqFYtSQBo=
WIREGUARD_ENDPOINT=189.12.99.116:51820

# SMTP (configure later)
SMTP_USERNAME=
SMTP_PASSWORD=
SMTP_ADDRESS=smtp.gmail.com
SMTP_PORT=587
SMTP_DOMAIN=effront.gg

# S3/Supabase storage (configure later)
SUPABASE_S3_ENDPOINT=
SUPABASE_S3_REGION=sa-east-1
SUPABASE_S3_ACCESS_KEY=
SUPABASE_S3_SECRET_KEY=
SUPABASE_S3_BUCKET=academy-avatars
EOF

  chmod 600 "$DEPLOY_DIR/.env"
  echo "  [OK] .env created with generated secrets"
else
  echo "  [SKIP] .env already exists"
fi

echo "[3/6] Setting up Nginx..."
cat > /etc/nginx/sites-available/academy <<'NGINX'
upstream academy_web {
    server 127.0.0.1:3002;
}

upstream academy_api {
    server 127.0.0.1:3001;
}

server {
    listen 80;
    server_name academy.effront.gg;

    location /api/ {
        proxy_pass http://academy_api;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_read_timeout 60s;
        proxy_send_timeout 60s;
        client_max_body_size 10m;
    }

    location / {
        proxy_pass http://academy_web;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_read_timeout 60s;
        proxy_send_timeout 60s;
    }
}
NGINX

ln -sf /etc/nginx/sites-available/academy /etc/nginx/sites-enabled/academy
nginx -t && systemctl reload nginx
echo "  [OK] Nginx configured"

echo "[4/6] Adding academy-api to lab server network access..."
# The API container needs to reach the lab orchestrator on host port 8000
# academy-api binds to 127.0.0.1:3001 so it can reach host's 127.0.0.1:8000
# But containers can't reach host localhost by default - use host.docker.internal
# We'll add extra_hosts in compose, but also ensure the firewall allows it

echo "[5/6] Setting permissions..."
chown -R root:root "$DEPLOY_DIR"

echo "[6/6] Done!"
echo ""
echo "  Deploy dir: $DEPLOY_DIR"
echo "  Nginx:      academy.effront.gg -> 127.0.0.1:3002 (web) / 127.0.0.1:3001 (api)"
echo ""
echo "  Next: run deploy.sh from your local machine to push code and start containers"
echo "========================================"
