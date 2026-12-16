#!/usr/bin/env bash
set -euo pipefail

# Install and start cloudflared service on VPS for tunnel:
# Name: itworld-dedicated-rtxpro6000-mm69
# ID:   60354b1b-0e34-415a-8830-5f3651efaf08

TUNNEL_TOKEN="${1:-${TUNNEL_TOKEN:-}}"
if [ -z "$TUNNEL_TOKEN" ]; then
  echo "Usage: TUNNEL_TOKEN='<token>' bash $0  OR  bash $0 '<token>'" >&2
  exit 1
fi

if ! command -v cloudflared >/dev/null 2>&1; then
  echo "[1/3] Installing cloudflared..."
  curl -fsSL https://pkg.cloudflare.com/cloudflare-main.gpg | tee /usr/share/keyrings/cloudflare-main.gpg >/dev/null
  . /etc/os-release
  echo "deb [signed-by=/usr/share/keyrings/cloudflare-main.gpg] https://pkg.cloudflare.com/cloudflare-main ${VERSION_CODENAME:-bookworm} main" | tee /etc/apt/sources.list.d/cloudflare-client.list >/dev/null
  apt-get update -y && apt-get install -y cloudflared
fi

echo "[2/3] Installing cloudflared service with tunnel token..."
cloudflared service install "$TUNNEL_TOKEN"

echo "[3/3] Starting and verifying cloudflared service..."
systemctl enable cloudflared
systemctl restart cloudflared
systemctl status cloudflared --no-pager || true
