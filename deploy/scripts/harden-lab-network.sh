#!/bin/bash
set -euo pipefail

# ============================================================================
# Effront Academy - Hardening de rede dos labs (defense-in-depth)
# ----------------------------------------------------------------------------
# Instala regras explicitas que impedem que o lab de um usuario alcance a
# subnet de outro usuario. O Docker (DOCKER-ISOLATION) e as redes "internal"
# per-usuario ja isolam, e o WireGuard limita allowed-ips por /24, entao estas
# regras sao uma camada extra (belt-and-suspenders), nao o unico controle.
#
# Rodar no host do lab-server (189.12.99.116) como root. E idempotente: pode
# rodar de novo a cada provisionamento ou via cron sem duplicar regras.
#
#   sudo bash harden-lab-network.sh
#
# Convencao do orquestrador (docker_manager.py):
#   - cada usuario tem uma rede bridge "lab-<id>" com subnet 10.13.<id>.0/24
#   - o trafego legitimo e wg0 <-> bridge do proprio usuario
# ============================================================================

LAB_SUPERNET="10.13.0.0/16"
NETWORK_PREFIX="lab-"
CHAIN="DOCKER-USER"

fail() { echo "ERRO: $*" >&2; exit 1; }

echo "========================================"
echo " Hardening de rede dos labs"
echo "========================================"

echo "[1/5] Checando pre-requisitos (root, iptables, docker)..."
[ "$(id -u)" -eq 0 ] || fail "precisa rodar como root"
command -v iptables >/dev/null 2>&1 || fail "iptables nao encontrado"
command -v docker >/dev/null 2>&1 || fail "docker nao encontrado"
docker info >/dev/null 2>&1 || fail "daemon docker inacessivel"

echo "[2/5] Garantindo que a chain ${CHAIN} existe..."
# A chain DOCKER-USER e criada pelo proprio Docker; se nao existir, criamos e
# ligamos ao FORWARD para nao depender da ordem de boot.
if ! iptables -L "${CHAIN}" -n >/dev/null 2>&1; then
  iptables -N "${CHAIN}" || fail "falha ao criar chain ${CHAIN}"
  iptables -I FORWARD -j "${CHAIN}" || fail "falha ao ligar ${CHAIN} ao FORWARD"
  echo "  chain ${CHAIN} criada e ligada ao FORWARD"
fi

echo "[3/5] Removendo regras anteriores deste script (idempotencia)..."
# Remove qualquer regra nossa pre-existente (marcada por comentario) antes de
# reinstalar, evitando acumulo a cada execucao.
# grep por string fixa do marcador, sem exigir aspas: iptables legacy emite o
# comentario sem aspas, nf_tables com aspas - -F casa os dois.
while iptables -S "${CHAIN}" | grep -qF -- "effront-lab-isolation"; do
  RULE="$(iptables -S "${CHAIN}" | grep -m1 -F -- "effront-lab-isolation" | sed 's/^-A /-D /')"
  # shellcheck disable=SC2086
  iptables ${RULE} || fail "falha ao remover regra antiga: ${RULE}"
done

echo "[4/5] Instalando regras por rede de lab ativa..."
INSTALLED=0
for NET in $(docker network ls --filter "name=^${NETWORK_PREFIX}" --format '{{.Name}}'); do
  SUBNET="$(docker network inspect "${NET}" --format '{{range .IPAM.Config}}{{.Subnet}}{{end}}' 2>/dev/null || true)"
  BRIDGE="$(docker network inspect "${NET}" --format '{{index .Options "com.docker.network.bridge.name"}}' 2>/dev/null || true)"
  if [ -z "${BRIDGE}" ]; then
    NETID="$(docker network inspect "${NET}" --format '{{.Id}}' 2>/dev/null || true)"
    [ -n "${NETID}" ] && BRIDGE="br-${NETID:0:12}"
  fi
  [ -n "${SUBNET}" ] || { echo "  aviso: rede ${NET} sem subnet, pulando"; continue; }
  [ -n "${BRIDGE}" ] || { echo "  aviso: rede ${NET} sem bridge, pulando"; continue; }

  # Ordem importa: inserimos no topo da chain. Inserir o DROP primeiro e o
  # ACCEPT depois faz o ACCEPT ficar ACIMA do DROP (checado antes).
  # 1) DROP: deste bridge para qualquer subnet de lab.
  iptables -I "${CHAIN}" 1 -i "${BRIDGE}" -d "${LAB_SUPERNET}" \
    -m comment --comment "effront-lab-isolation" -j DROP \
    || fail "falha ao instalar DROP para ${NET}"
  # 2) ACCEPT: trafego dentro da propria subnet do usuario.
  iptables -I "${CHAIN}" 1 -i "${BRIDGE}" -d "${SUBNET}" \
    -m comment --comment "effront-lab-isolation" -j ACCEPT \
    || fail "falha ao instalar ACCEPT para ${NET}"

  echo "  ${NET}: bridge=${BRIDGE} subnet=${SUBNET} -> intra permitido, inter negado"
  INSTALLED=$((INSTALLED + 1))
done

echo "[5/5] Persistindo regras (se netfilter-persistent existir)..."
if command -v netfilter-persistent >/dev/null 2>&1; then
  netfilter-persistent save || fail "falha ao persistir regras"
  echo "  regras persistidas via netfilter-persistent"
elif [ -d /etc/iptables ]; then
  iptables-save > /etc/iptables/rules.v4 || fail "falha ao salvar /etc/iptables/rules.v4"
  echo "  regras salvas em /etc/iptables/rules.v4"
else
  echo "  aviso: nenhum mecanismo de persistencia encontrado, regras valem ate o reboot"
fi

echo "========================================"
echo " OK: ${INSTALLED} rede(s) de lab endurecida(s)"
echo "========================================"
