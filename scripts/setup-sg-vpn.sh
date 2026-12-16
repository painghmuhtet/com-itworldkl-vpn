#!/usr/bin/env bash
set -euo pipefail

# IT World KL VPN (com-itworldkl-vpn) - Singapore Node (153.79.248.180) Setup Script
# Run as root on Ubuntu/Debian Singapore VPS (153.79.248.180)

WG_IFACE="${WG_IFACE:-wg0}"
WG_PORT="${WG_PORT:-51820}"
WG_SUBNET="${WG_SUBNET:-10.66.0.0/24}"
WG_SERVER_IP="${WG_SERVER_IP:-10.66.0.1/24}"
WG_CLIENT_IP="${WG_CLIENT_IP:-10.66.0.2/32}"
SERVER_PUBLIC_IP="${SERVER_PUBLIC_IP:-153.79.248.180}"
DNS_SERVERS="${DNS_SERVERS:-1.1.1.1, 8.8.8.8}"

echo "[1/6] Updating system packages and installing WireGuard + qrencode..."
export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get install -y wireguard wireguard-tools iptables qrencode curl

echo "[2/6] Enabling IPv4 forwarding..."
sysctl -w net.ipv4.ip_forward=1
if ! grep -q "^net.ipv4.ip_forward=1" /etc/sysctl.conf; then
  echo "net.ipv4.ip_forward=1" >> /etc/sysctl.conf
fi
sysctl -p >/dev/null

echo "[3/6] Detecting primary network interface..."
MAIN_IFACE="$(ip route show default | awk '/default/ {print $5; exit}')"
MAIN_IFACE="${MAIN_IFACE:-eth0}"
echo "Using outgoing interface: ${MAIN_IFACE}"

mkdir -p /etc/wireguard
chmod 700 /etc/wireguard

SERVER_PRIV_FILE="/etc/wireguard/server_private.key"
SERVER_PUB_FILE="/etc/wireguard/server_public.key"
CLIENT_PRIV_FILE="/etc/wireguard/client_private.key"
CLIENT_PUB_FILE="/etc/wireguard/client_public.key"

if [ ! -f "$SERVER_PRIV_FILE" ]; then
  umask 077
  wg genkey | tee "$SERVER_PRIV_FILE" | wg pubkey > "$SERVER_PUB_FILE"
fi

if [ ! -f "$CLIENT_PRIV_FILE" ]; then
  umask 077
  wg genkey | tee "$CLIENT_PRIV_FILE" | wg pubkey > "$CLIENT_PUB_FILE"
fi

SERVER_PRIV_KEY="$(cat "$SERVER_PRIV_FILE")"
SERVER_PUB_KEY="$(cat "$SERVER_PUB_FILE")"
CLIENT_PRIV_KEY="$(cat "$CLIENT_PRIV_FILE")"
CLIENT_PUB_KEY="$(cat "$CLIENT_PUB_FILE")"

echo "[4/6] Writing /etc/wireguard/${WG_IFACE}.conf..."
cat > "/etc/wireguard/${WG_IFACE}.conf" <<EOF
[Interface]
Address = ${WG_SERVER_IP}
ListenPort = ${WG_PORT}
PrivateKey = ${SERVER_PRIV_KEY}
SaveConfig = false
PostUp = iptables -t nat -A POSTROUTING -s ${WG_SUBNET} -o ${MAIN_IFACE} -j MASQUERADE; iptables -A FORWARD -i ${WG_IFACE} -j ACCEPT; iptables -A FORWARD -o ${WG_IFACE} -j ACCEPT
PostDown = iptables -t nat -D POSTROUTING -s ${WG_SUBNET} -o ${MAIN_IFACE} -j MASQUERADE; iptables -D FORWARD -i ${WG_IFACE} -j ACCEPT; iptables -D FORWARD -o ${WG_IFACE} -j ACCEPT

[Peer]
# Primary Personal Device Peer
PublicKey = ${CLIENT_PUB_KEY}
AllowedIPs = ${WG_CLIENT_IP}
PersistentKeepalive = 25
EOF

chmod 600 "/etc/wireguard/${WG_IFACE}.conf"

echo "[5/6] Starting and enabling ${WG_IFACE} service..."
systemctl enable "wg-quick@${WG_IFACE}"
systemctl restart "wg-quick@${WG_IFACE}"

echo "[6/6] Generating personal client config at /etc/wireguard/client-sg-01.conf..."
cat > /etc/wireguard/client-sg-01.conf <<EOF
[Interface]
PrivateKey = ${CLIENT_PRIV_KEY}
Address = ${WG_CLIENT_IP}
DNS = ${DNS_SERVERS}
MTU = 1280

[Peer]
PublicKey = ${SERVER_PUB_KEY}
Endpoint = ${SERVER_PUBLIC_IP}:${WG_PORT}
AllowedIPs = 0.0.0.0/0
PersistentKeepalive = 25
EOF

chmod 600 /etc/wireguard/client-sg-01.conf

echo ""
echo "=========================================================="
echo "IT World KL VPN - Singapore SG-01 Ready!"
echo "Endpoint       : ${SERVER_PUBLIC_IP}:${WG_PORT}"
echo "Server PubKey  : ${SERVER_PUB_KEY}"
echo "Client Config  : /etc/wireguard/client-sg-01.conf"
echo "=========================================================="
echo ""
echo "QR Code for WireGuard Mobile App (scan if needed):"
qrencode -t ansiutf8 < /etc/wireguard/client-sg-01.conf || true
