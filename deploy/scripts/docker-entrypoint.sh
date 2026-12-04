#!/bin/bash
set -e

echo "==> Starting Effront Academy API..."

if [ -z "$DATABASE_URL" ]; then
  echo "ERROR: DATABASE_URL not set"
  exit 1
fi

echo "==> Waiting for database..."
until pg_isready -d "$DATABASE_URL" -q 2>/dev/null; do
  echo "    Postgres not ready, retrying in 2s..."
  sleep 2
done
echo "==> Database is ready"

echo "==> Running migrations..."
bundle exec rails db:migrate

if [ "$RAILS_ENV" = "production" ] && [ "$SEED_ON_DEPLOY" = "true" ]; then
  echo "==> Running seeds..."
  bundle exec rails db:seed
fi

echo "==> Clearing expired sessions..."
bundle exec rails runner "ActiveRecord::SessionStore::Session.where('updated_at < ?', 30.days.ago).delete_all" 2>/dev/null || true

echo "==> Precompiling bootsnap cache..."
bundle exec bootsnap precompile --gemfile app/ lib/ 2>/dev/null || true

echo "==> Starting server on port ${PORT:-3000}..."
exec bundle exec puma -C config/puma.rb
