#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "==> Preparing local Solid environment"

# ------------------------------------------------------------------------------
# Directories
# ------------------------------------------------------------------------------

mkdir -p "${ROOT_DIR}/config"
mkdir -p "${ROOT_DIR}/data"
mkdir -p "${ROOT_DIR}/certs"

# ------------------------------------------------------------------------------
# Generate localhost TLS certificate if missing
# ------------------------------------------------------------------------------

CERT="${ROOT_DIR}/certs/localhost.crt"
KEY="${ROOT_DIR}/certs/localhost.key"

if [[ ! -f "$CERT" || ! -f "$KEY" ]]; then
  echo "==> Generating self-signed localhost certificate"

  openssl req \
    -x509 \
    -newkey rsa:4096 \
    -sha256 \
    -days 3650 \
    -nodes \
    -keyout "$KEY" \
    -out "$CERT" \
    -subj "/CN=localhost" \
    -addext "subjectAltName=DNS:localhost,DNS:*.localhost,IP:127.0.0.1"
fi

# ------------------------------------------------------------------------------
# Hosts file hints
# ------------------------------------------------------------------------------

echo
echo "==> Multi-user Solid typically needs wildcard-style localhost names"
echo
echo "Add these lines to /etc/hosts if not already present:"
echo
echo "127.0.0.1 localhost"
echo "127.0.0.1 alice.localhost"
echo "127.0.0.1 bob.localhost"
echo
echo "For true wildcard localhost support consider:"
echo "  dnsmasq + address=/.localhost/127.0.0.1"
echo

# ------------------------------------------------------------------------------
# Environment file
# ------------------------------------------------------------------------------

ENV_FILE="${ROOT_DIR}/.env"

if [[ ! -f "$ENV_FILE" ]]; then
  cat > "$ENV_FILE" <<EOF
HOST=localhost
PORT=8080

# Development mode
ENVIRONMENT=development

# Allow HTTP behind reverse proxies if needed
PROXY_MODE=true

SERVER_ROOT=https://localhost:8080
EOF

  echo "==> Created .env"
fi

# ------------------------------------------------------------------------------
# Quick sanity checks
# ------------------------------------------------------------------------------

command -v docker >/dev/null || {
  echo "ERROR: docker not found"
  exit 1
}

docker compose version >/dev/null 2>&1 || docker-compose version >/dev/null 2>&1 || {
  echo "ERROR: docker compose not found"
  exit 1
}

echo
echo "Environment ready."
echo
echo "Start with:"
echo "  docker-compose up"
echo
echo "Then open:"
echo "  https://localhost:8080"