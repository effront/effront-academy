#!/usr/bin/env bash
# Reproduz localmente o ESLint do Codacy (mesmo ruleset da cloud, com plugins) e
# falha apenas nas issues das linhas que voce alterou em relacao a main - igual ao
# gate do CI (.github/workflows/codacy-eslint.yml). Util antes de abrir/atualizar
# uma PR, pra nao descobrir os findings so depois no Codacy.
#
# Pre-requisitos:
#   - Docker rodando (a CLI do Codacy sobe containers de tool).
#   - CODACY_PROJECT_TOKEN exportado (repository token do Codacy; sem ele o Codacy
#     usa a config default, que NAO bate com a cloud).
#   - Commit das suas mudancas antes de rodar (o diff e HEAD vs main).
#
# Uso:  CODACY_PROJECT_TOKEN=xxxx bash scripts/codacy-eslint-local.sh
#
# Variaveis opcionais:
#   BASE_REF           (default: origin/main) base do diff
#   CODACY_CLI_IMAGE   (default: codacy/codacy-analysis-cli:stable) imagem fixada
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BASE_REF="${BASE_REF:-origin/main}"
CODACY_CLI_IMAGE="${CODACY_CLI_IMAGE:-codacy/codacy-analysis-cli:stable}"
SARIF="$(mktemp -t codacy-eslint.XXXXXX.sarif)"

fail() { echo "ERRO: $*" >&2; exit 1; }

command -v docker >/dev/null 2>&1 || fail "Docker nao encontrado no PATH."
docker info >/dev/null 2>&1 || fail "Docker nao esta acessivel (daemon parado ou sem permissao)."
command -v python3 >/dev/null 2>&1 || fail "python3 nao encontrado no PATH."
[ -n "${CODACY_PROJECT_TOKEN:-}" ] || fail "CODACY_PROJECT_TOKEN nao exportado - sem ele nao ha paridade com a cloud."

git -C "$ROOT" rev-parse --verify "$BASE_REF" >/dev/null 2>&1 \
  || fail "ref base '$BASE_REF' nao existe. Rode 'git fetch origin main' antes."

echo "==> Rodando ESLint do Codacy (pode baixar imagens na primeira vez)..."
docker run --rm \
  --env CODACY_CODE="$ROOT" \
  --env CODACY_PROJECT_TOKEN \
  --volume /var/run/docker.sock:/var/run/docker.sock \
  --volume "$ROOT":"$ROOT" \
  --volume /tmp:/tmp \
  "$CODACY_CLI_IMAGE" \
  analyze \
    --tool eslint \
    --format sarif \
    --output "$SARIF" \
    --directory "$ROOT" \
    --project-token "$CODACY_PROJECT_TOKEN" \
    --skip-commit-uuid-validation \
    --max-allowed-issues 2147483647

echo "==> Filtrando pelas linhas alteradas (vs $BASE_REF)..."
python3 -I "$ROOT/.github/scripts/codacy_sarif_gate.py" \
  --sarif "$SARIF" \
  --base "$BASE_REF" \
  --head HEAD

rc=$?
rm -f "$SARIF"
exit $rc
