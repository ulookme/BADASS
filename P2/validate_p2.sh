#!/usr/bin/env bash
# Validation P2 — ping + états VXLAN/FDB. Usage:
#   bash validate_p2.sh [--mcast]
set -euo pipefail
MODE="${1:-unicast}"

# Containers attendus
C_S1="p2_chajjar_1_s"
C_S2="p2_chajjar_2_s"
C_G1="p2_chajjar_1_g"
C_G2="p2_chajjar_2_g"

red()   { printf "\e[31m%s\e[0m\n" "$*"; }
green() { printf "\e[32m%s\e[0m\n" "$*"; }
blue()  { printf "\e[34m%s\e[0m\n" "$*"; }

need() {
  if ! docker ps --format '{{.Names}}' | grep -q "^$1$"; then
    red "Conteneur manquant: $1"; exit 2
  fi
}

need "$C_S1"; need "$C_S2"; need "$C_G1"; need "$C_G2"

blue "▶ Ping Host-1 -> Host-2"
docker exec "$C_S1" sh -lc "ping -c3 192.168.10.12"

blue "▶ Ping Host-2 -> Host-1"
docker exec "$C_S2" sh -lc "ping -c3 192.168.10.11"

blue "▶ VTEP-1: ip -d link show vxlan10"
docker exec "$C_G1" bash -lc "ip -d link show vxlan10 || true"

blue "▶ VTEP-1: bridge fdb show br br0"
docker exec "$C_G1" bash -lc "bridge fdb show br br0 || true"

blue "▶ VTEP-2: ip -d link show vxlan10"
docker exec "$C_G2" bash -lc "ip -d link show vxlan10 || true"

blue "▶ VTEP-2: bridge fdb show br br0"
docker exec "$C_G2" bash -lc "bridge fdb show br br0 || true"

if [[ "$MODE" == "--mcast" ]]; then
  blue "▶ Vérif multicast (group attendu: 239.1.1.1)"
  docker exec "$C_G1" bash -lc "ip -d link show vxlan10 | grep -q 'group 239.1.1.1'"
  docker exec "$C_G2" bash -lc "ip -d link show vxlan10 | grep -q 'group 239.1.1.1'"
fi

green "✅ Validation P2 OK ($MODE)"

