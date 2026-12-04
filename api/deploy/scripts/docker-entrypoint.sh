#!/bin/bash
set -e

echo "========================================"
echo "Effront Academy API - Docker Entrypoint"
echo "========================================"

# 1. Remove stale PID
rm -f /app/tmp/pids/server.pid

# 2. Wait for database
if [ -n "$DATABASE_URL" ]; then
  DB_HOST=$(echo "$DATABASE_URL" | sed -E 's|.*@([^@/]+):[0-9]+/.*|\1|')
  DB_PORT=$(echo "$DATABASE_URL" | sed -E 's|.*@[^@/]+:([0-9]+)/.*|\1|')
  MAX_RETRIES=30; RETRY=0
  until pg_isready -h "$DB_HOST" -p "$DB_PORT" > /dev/null 2>&1; do
    RETRY=$((RETRY + 1))
    [ $RETRY -ge $MAX_RETRIES ] && echo "[ERROR] DB timeout" >&2 && exit 1
    echo "[WAIT] Database (${RETRY}/${MAX_RETRIES})..." >&2
    sleep 2
  done
  echo "[OK] Database ready" >&2
fi

# 3. Check Redis (non-blocking)
if [ -n "$REDIS_URL" ]; then
  REDIS_CONN="${REDIS_URL#redis://}"
  if echo "$REDIS_CONN" | grep -q '@'; then
    REDIS_HP="${REDIS_CONN##*@}"; REDIS_HP="${REDIS_HP%%/*}"
  else
    REDIS_HP="${REDIS_CONN%%/*}"
  fi
  REDIS_HOST=$(echo "$REDIS_HP" | cut -d: -f1)
  REDIS_PORT=$(echo "$REDIS_HP" | cut -d: -f2)
  timeout 5 bash -c "echo > /dev/tcp/${REDIS_HOST}/${REDIS_PORT}" 2>/dev/null \
    && echo "[OK] Redis reachable" >&2 \
    || echo "[WARN] Redis unreachable" >&2
fi

# 4. Migrate
if bundle exec rails db:migrate 2>&1 | tee /tmp/migration.log >&2; then
  echo "[OK] Migrations done" >&2
else
  echo "[ERROR] Migration failed" >&2 && exit 1
fi

# 5. Start
echo "[START] Port: ${PORT:-3002} Env: ${RAILS_ENV:-production}" >&2
exec "$@"
