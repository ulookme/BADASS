#!/usr/bin/env bash
# p2_docker_nogui.sh — déploiement P2 en Docker pur (sans GUI)
# Usage:
#   bash p2_docker_nogui.sh <login> [--mcast] [--image-host alpine:3.19] [--image-vtep ubuntu:22.04]
# Exemples:
#   bash p2_docker_nogui.sh chajjar
#   bash p2_docker_nogui.sh chajjar --mcast --image-host alpine:3.20 --image-vtep ubuntu:24.04
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <login> [--mcast] [--image-host <img>] [--image-vtep <img>]"
  exit 1
fi

LOGIN="$1"; shift || true
MODE="unicast"
IMG_HOST="alpine:3.19"
IMG_VTEP="ubuntu:22.04"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --mcast) MODE="mcast"; shift;;
    --image-host) IMG_HOST="$2"; shift 2;;
    --image-vtep) IMG_VTEP="$2"; shift 2;;
    *) echo "Arg inconnu: $1"; exit 1;;
  esac
done

ROOT_DIR="$(pwd)"
CONTENT_DIR="${ROOT_DIR}/P2"   # tes scripts générés sont là (P2/_login-*)
if [[ ! -d "${CONTENT_DIR}" ]]; then
  echo "❌ Dossier scripts introuvable: ${CONTENT_DIR}"; exit 1
fi

# Réseaux Docker (bridge) : 1 underlay + 2 réseaux d'accès
NET_UNDERLAY="p2_underlay"
NET_ACC1="p2_access1"
NET_ACC2="p2_access2"

# Noms des conteneurs
C_S1="p2_${LOGIN}_1_s"
C_S2="p2_${LOGIN}_2_s"
C_G1="p2_${LOGIN}_1_g"
C_G2="p2_${LOGIN}_2_g"

echo "▶ Installation des dépendances minimales (zip éventuellement utile)…"
if ! command -v zip >/dev/null 2>&1; then
  if command -v apt >/dev/null 2>&1; then
    sudo apt update -y && sudo apt install -y zip >/dev/null
  fi
fi

echo "▶ Pull des images si nécessaire… (${IMG_HOST}, ${IMG_VTEP})"
docker pull "${IMG_HOST}" >/dev/null
docker pull "${IMG_VTEP}" >/dev/null

create_net () {
  local name="$1"
  if ! docker network inspect "$name" >/dev/null 2>&1; then
    docker network create \
      --driver bridge \
      --opt com.docker.network.bridge.enable_icc=true \
      --opt com.docker.network.bridge.enable_ip_masquerade=true \
      "$name" >/dev/null
    echo "   • réseau créé: $name"
  else
    echo "   • réseau déjà présent: $name"
  fi
}

echo "▶ Création des réseaux Docker…"
create_net "$NET_UNDERLAY"
create_net "$NET_ACC1"
create_net "$NET_ACC2"

# Fonctions utilitaires
ensure_dead () {
  local c="$1"
  if docker ps -a --format '{{.Names}}' | grep -q "^${c}\$"; then
    docker rm -f "$c" >/dev/null || true
  fi
}

run_host () {
  local cname="$1" net="$2"
  ensure_dead "$cname"
  docker run -d --name "$cname" \
    --cap-add NET_ADMIN --privileged \
    --network "$net" \
    "${IMG_HOST}" \
    sh -c "sleep infinity" >/dev/null
  echo "   • host lancé: $cname (réseau: $net)"
}

run_vtep () {
  local cname="$1" net0="$2" net1="$3"
  ensure_dead "$cname"
  # On connecte d'abord underlay (eth0), puis access (eth1)
  docker run -d --name "$cname" \
    --cap-add NET_ADMIN --privileged \
    --network "$net0" \
    "${IMG_VTEP}" \
    bash -lc "sleep infinity" >/dev/null
  docker network connect "$net1" "$cname"
  echo "   • vtep lancé: $cname (eth0=$net0, eth1=$net1)"
}

echo "▶ Lancement des 4 conteneurs…"
run_host "$C_S1" "$NET_ACC1"
run_host "$C_S2" "$NET_ACC2"
run_vtep "$C_G1" "$NET_UNDERLAY" "$NET_ACC1"
run_vtep "$C_G2" "$NET_UNDERLAY" "$NET_ACC2"

# Copier scripts
copy_scripts () {
  local cname="$1" local_dir="$2"
  docker exec "$cname" mkdir -p /root/P2
  docker cp "$local_dir/." "$cname:/root/P2/"
  docker exec "$cname" sh -lc "chmod +x /root/P2/*.sh || true"
}

echo "▶ Copie des scripts dans chaque conteneur…"
copy_scripts "$C_S1" "${CONTENT_DIR}/_${LOGIN}-1_s"
copy_scripts "$C_S2" "${CONTENT_DIR}/_${LOGIN}-2_s"
copy_scripts "$C_G1" "${CONTENT_DIR}/_${LOGIN}-1_g"
copy_scripts "$C_G2" "${CONTENT_DIR}/_${LOGIN}-2_g"

# Installer outils utiles dans images minimales
prep_host () {  # alpine
  local c="$1"
  docker exec "$c" sh -lc "apk add --no-cache iproute2 iputils busybox-extras >/dev/null 2>&1 || true"
}
prep_vtep () {  # ubuntu
  local c="$1"
  docker exec "$c" bash -lc "apt-get update -y >/dev/null 2>&1 && apt-get install -y iproute2 iputils-ping tcpdump >/dev/null 2>&1 || true"
}

echo "▶ Préparation des paquets dans les conteneurs…"
prep_host "$C_S1"
prep_host "$C_S2"
prep_vtep "$C_G1"
prep_vtep "$C_G2"

# Exécution des scripts
echo "▶ Configuration des hôtes (overlay)…"
docker exec "$C_S1" sh -lc "bash /root/P2/host_setup.sh || sh /root/P2/host_setup.sh"
docker exec "$C_S2" sh -lc "bash /root/P2/host_setup.sh || sh /root/P2/host_setup.sh"

echo "▶ Configuration des VTEPs (VXLAN ${MODE})…"
if [[ "$MODE" == "mcast" ]]; then
  docker exec "$C_G1" bash -lc "ip link del vxlan10 2>/dev/null || true; bash /root/P2/boot_mcast.sh"
  docker exec "$C_G2" bash -lc "ip link del vxlan10 2>/dev/null || true; bash /root/P2/boot_mcast.sh"
else
  docker exec "$C_G1" bash -lc "ip link del vxlan10 2>/dev/null || true; bash /root/P2/boot.sh"
  docker exec "$C_G2" bash -lc "ip link del vxlan10 2>/dev/null || true; bash /root/P2/boot.sh"
fi

# Test basique
echo "▶ Test ping depuis Host-1 vers 192.168.10.12…"
docker exec "$C_S1" sh -lc "ping -c3 192.168.10.12 || (echo '⚠️ ping a échoué — vérifie tcpdump sur les VTEPs' && exit 1)"

echo "✅ Tout est OK (mode: ${MODE})."
echo "   Conteneurs: $C_S1, $C_S2, $C_G1, $C_G2"
echo "   Réseaux: $NET_UNDERLAY (underlay), $NET_ACC1/$NET_ACC2 (access)"

cat <<'TIPS'

🔎 Astuces debug utiles (exemples) :
  docker exec -it p2_<login>_1_g bash -lc "ip -d link show vxlan10; bridge fdb show br br0; tcpdump -ni eth0 udp port 4789 -c 5"
  docker exec -it p2_<login>_1_s sh -lc "arp -n; ip addr; ip route"

🧹 Nettoyage complet (stop + remove) :
  docker rm -f p2_<login>_1_s p2_<login>_2_s p2_<login>_1_g p2_<login>_2_g 2>/dev/null || true
  docker network rm p2_underlay p2_access1 p2_access2 2>/dev/null || true

TIPS

