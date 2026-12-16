# IT World KL VPN (`com-itworldkl-vpn`)

Starter repository for **IT World KL VPN** server definitions and node configuration.

## Included Server Node

- **ID:** `sg-01`
- **Location:** Singapore (SG)
- **Public IPv4:** `153.79.248.180`
- **Public Gateway:** `153.79.248.1`
- **Subnet Mask:** `255.255.255.0`
- **Private VPC (`default-vpc`):** `10.200.208.11` (`10.200.208.0/23`)

## Starter Files

- `servers.json` — Structured server directory with the Singapore node (`153.79.248.180`).
- `config/wireguard-sg-01.example.conf` — Example WireGuard interface/peer template (replace placeholder keys and verify port/interface settings on the VPS).
- `.gitignore` — Ignores local secrets, key files, and temporary environment files.
