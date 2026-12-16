# IT World KL VPN (`com-itworldkl-vpn`)

Personal VPN setup for accessing blocked web apps and websites via Singapore VPS (`153.79.248.180`).

## Server Details (`sg-01`)
- **Public IPv4:** `153.79.248.180`
- **Public Gateway:** `153.79.248.1`
- **Subnet Mask:** `255.255.255.0`
- **Private VPC (`default-vpc`):** `10.200.208.11` (`10.200.208.0/23`)
- **Protocol & Default Port:** WireGuard (`UDP 51820`)

## Repository Structure
- `servers.json` — Server node metadata (`sg-01`).
- `scripts/setup-sg-vpn.sh` — One-shot Ubuntu/Debian WireGuard server & client config generator for `153.79.248.180`.
- `config/wireguard-sg-01.example.conf` — Example WireGuard interface/peer template.
- `web/index.html` — IT World KL VPN bilingual web control & config helper UI (`EN | မြန်မာ`) with node IP (`153.79.248.180`) and routing mode / split tunneling controls.
- `.gitignore` — Prevents committing private keys, `.conf`, `.key`, `.pem`, or `.env` secrets.

## Quick VPS Deployment
1. SSH into `153.79.248.180` as `root`.
2. Download or copy `scripts/setup-sg-vpn.sh`, then run:
   ```bash
   chmod +x setup-sg-vpn.sh
   sudo ./setup-sg-vpn.sh
   ```
3. Copy `/etc/wireguard/client-sg-01.conf` to your phone/device (or scan the printed QR code) and import into the official WireGuard app.
