#!/usr/bin/env bash
# Cron: 0 3 * * * /opt/effront-academy/src/docker/scripts/backup-db.sh >> /var/log/academy-backup.log 2>&1
#
# Backup automatico do PostgreSQL da Effront Academy.
# Le credenciais de /opt/effront-academy/.env e salva dump comprimido
# em /opt/effront-academy/backups/. Remove backups com mais de 30 dias.

set -euo pipefail

ENV_FILE="${ENV_FILE:-/opt/effront-academy/.env}"
BACKUP_DIR="${BACKUP_DIR:-/opt/effront-academy/backups}"
RETENTION_DAYS=30

if [ ! -f "$ENV_FILE" ]; then
  echo "[$(date -Iseconds)] ERRO: arquivo .env nao encontrado em $ENV_FILE"
  exit 1
fi

# Carrega variaveis do .env (ignora comentarios e linhas vazias)
set -a
while IFS='=' read -r key value; do
  key=$(echo "$key" | xargs)
  [[ -z "$key" || "$key" == \#* ]] && continue
  # Remove aspas ao redor do valor
  value="${value%\"}"
  value="${value#\"}"
  value="${value%\'}"
  value="${value#\'}"
  export "$key=$value"
done < "$ENV_FILE"
set +a

DB_NAME="${POSTGRES_DB:-effront_academy_production}"
DB_USER="${POSTGRES_USER:-academy}"
TIMESTAMP="$(date +%Y%m%d_%H%M%S)"
BACKUP_FILE="${BACKUP_DIR}/${DB_NAME}_${TIMESTAMP}.sql.gz"

mkdir -p "$BACKUP_DIR"

echo "[$(date -Iseconds)] Iniciando backup de ${DB_NAME}..."

docker exec academy-postgres pg_dump \
  -U "$DB_USER" \
  -d "$DB_NAME" \
  --no-owner \
  --no-privileges \
  --format=plain \
  | gzip > "$BACKUP_FILE"

BACKUP_SIZE="$(du -h "$BACKUP_FILE" | cut -f1)"
echo "[$(date -Iseconds)] Backup salvo: ${BACKUP_FILE} (${BACKUP_SIZE})"

# ------------------------------------------------------------------
# Backup de arquivos de configuracao sensivel
# ------------------------------------------------------------------
CONFIG_BACKUP_DIR="${BACKUP_DIR}/config_${TIMESTAMP}"
mkdir -p "$CONFIG_BACKUP_DIR"

# .env (credenciais da aplicacao)
if [ -f "$ENV_FILE" ]; then
  cp "$ENV_FILE" "${CONFIG_BACKUP_DIR}/dot-env"
  chmod 600 "${CONFIG_BACKUP_DIR}/dot-env"
  echo "[$(date -Iseconds)] .env copiado para ${CONFIG_BACKUP_DIR}/dot-env"
fi

# WireGuard config e chaves
if [ -f /etc/wireguard/wg0.conf ]; then
  cp /etc/wireguard/wg0.conf "${CONFIG_BACKUP_DIR}/wg0.conf"
  chmod 600 "${CONFIG_BACKUP_DIR}/wg0.conf"
  echo "[$(date -Iseconds)] wg0.conf copiado para ${CONFIG_BACKUP_DIR}/wg0.conf"
fi

for keyfile in /etc/wireguard/*.key; do
  [ -f "$keyfile" ] || continue
  cp "$keyfile" "${CONFIG_BACKUP_DIR}/$(basename "$keyfile")"
  chmod 600 "${CONFIG_BACKUP_DIR}/$(basename "$keyfile")"
  echo "[$(date -Iseconds)] $(basename "$keyfile") copiado para ${CONFIG_BACKUP_DIR}/"
done

# Empacota config backup em tarball e remove diretorio temporario
tar czf "${BACKUP_DIR}/config_${TIMESTAMP}.tar.gz" -C "$BACKUP_DIR" "config_${TIMESTAMP}"
rm -rf "$CONFIG_BACKUP_DIR"
chmod 600 "${BACKUP_DIR}/config_${TIMESTAMP}.tar.gz"
echo "[$(date -Iseconds)] Config backup: ${BACKUP_DIR}/config_${TIMESTAMP}.tar.gz"

# ------------------------------------------------------------------
# Limpeza de backups antigos
# ------------------------------------------------------------------

# Remove backups de banco com mais de 30 dias
REMOVED=$(find "$BACKUP_DIR" -name "${DB_NAME}_*.sql.gz" -type f -mtime +${RETENTION_DAYS} -print -delete | wc -l)
if [ "$REMOVED" -gt 0 ]; then
  echo "[$(date -Iseconds)] Removidos ${REMOVED} backup(s) de banco com mais de ${RETENTION_DAYS} dias."
fi

# Remove backups de config com mais de 30 dias
REMOVED_CFG=$(find "$BACKUP_DIR" -name "config_*.tar.gz" -type f -mtime +${RETENTION_DAYS} -print -delete | wc -l)
if [ "$REMOVED_CFG" -gt 0 ]; then
  echo "[$(date -Iseconds)] Removidos ${REMOVED_CFG} backup(s) de config com mais de ${RETENTION_DAYS} dias."
fi

echo "[$(date -Iseconds)] Backup concluido com sucesso."
