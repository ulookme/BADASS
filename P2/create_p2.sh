#!/usr/bin/env bash
# create_p2.sh — génère toute la Partie 2 (arbo + scripts + README)
# Usage: bash create_p2.sh <login>
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <login>"
  exit 1
fi

LOGIN="$1"

# === paramètres (modifiables si besoin) ===
VNI=10
BR=br0
UNDERLAY1_IP="10.0.0.1/30"
UNDERLAY2_IP="10.0.0.2/30"
UNDERLAY1="10.0.0.1"
UNDERLAY2="10.0.0.2"
OVERLAY_H1="192.168.10.11/24"
OVERLAY_H2="192.168.10.12/24"
MCAST_GRP="239.1.1.1"
VXLAN_PORT=4789

# === arborescence ===
BASE="P2"
D1G="${BASE}/_${LOGIN}-1_g"
D2G="${BASE}/_${LOGIN}-2_g"
D1S="${BASE}/_${LOGIN}-1_s"
D2S="${BASE}/_${LOGIN}-2_s"

mkdir -p "$D1G" "$D2G" "$D1S" "$D2S"

# === host-1 ===
cat > "${D1S}/host_setup.sh" <<EOF
#!/usr/bin/env bash
set -euxo pipefail
ip link set dev lo up
ip link set dev eth0 up
ip addr flush dev eth0
ip addr add ${OVERLAY_H1} dev eth0
ip addr show dev eth0
EOF

# === host-2 ===
cat > "${D2S}/host_setup.sh" <<EOF
#!/usr/bin/env bash
set -euxo pipefail
ip link set dev lo up
ip link set dev eth0 up
ip addr flush dev eth0
ip addr add ${OVERLAY_H2} dev eth0
ip addr show dev eth0
EOF

# === VTEP-1 unicast ===
cat > "${D1G}/boot.sh" <<EOF
#!/usr/bin/env bash
set -euxo pipefail
ip link set lo up
ip link set eth0 up
ip addr flush dev eth0
ip addr add ${UNDERLAY1_IP} dev eth0
ip link set eth1 up

ip link add ${BR} type bridge || true
ip link set ${BR} up

ip link add vxlan${VNI} type vxlan id ${VNI} dstport ${VXLAN_PORT} \\
  local ${UNDERLAY1} remote ${UNDERLAY2} dev eth0 || true

ip link set vxlan${VNI} master ${BR}
ip link set eth1 master ${BR}
ip link set vxlan${VNI} up

bridge fdb append 00:00:00:00:00:00 dev vxlan${VNI} dst ${UNDERLAY2} || true

ip -d link show vxlan${VNI}
bridge fdb show br ${BR}
EOF

# === VTEP-2 unicast ===
cat > "${D2G}/boot.sh" <<EOF
#!/usr/bin/env bash
set -euxo pipefail
ip link set lo up
ip link set eth0 up
ip addr flush dev eth0
ip addr add ${UNDERLAY2_IP} dev eth0
ip link set eth1 up

ip link add ${BR} type bridge || true
ip link set ${BR} up

ip link add vxlan${VNI} type vxlan id ${VNI} dstport ${VXLAN_PORT} \\
  local ${UNDERLAY2} remote ${UNDERLAY1} dev eth0 || true

ip link set vxlan${VNI} master ${BR}
ip link set eth1 master ${BR}
ip link set vxlan${VNI} up

bridge fdb append 00:00:00:00:00:00 dev vxlan${VNI} dst ${UNDERLAY1} || true

ip -d link show vxlan${VNI}
bridge fdb show br ${BR}
EOF

# === VTEP-1 multicast ===
cat > "${D1G}/boot_mcast.sh" <<EOF
#!/usr/bin/env bash
set -euxo pipefail
ip link set lo up
ip link set eth0 up
ip addr flush dev eth0
ip addr add ${UNDERLAY1_IP} dev eth0
ip link set eth0 multicast on
ip link set eth1 up

ip link add ${BR} type bridge || true
ip link set ${BR} up

ip link add vxlan${VNI} type vxlan id ${VNI} dstport ${VXLAN_PORT} \\
  group ${MCAST_GRP} dev eth0 || true

ip link set vxlan${VNI} master ${BR}
ip link set eth1 master ${BR}
ip link set vxlan${VNI} up

ip -d link show vxlan${VNI}
bridge fdb show br ${BR}
EOF

# === VTEP-2 multicast ===
cat > "${D2G}/boot_mcast.sh" <<EOF
#!/usr/bin/env bash
set -euxo pipefail
ip link set lo up
ip link set eth0 up
ip addr flush dev eth0
ip addr add ${UNDERLAY2_IP} dev eth0
ip link set eth0 multicast on
ip link set eth1 up

ip link add ${BR} type bridge || true
ip link set ${BR} up

ip link add vxlan${VNI} type vxlan id ${VNI} dstport ${VXLAN_PORT} \\
  group ${MCAST_GRP} dev eth0 || true

ip link set vxlan${VNI} master ${BR}
ip link set eth1 master ${BR}
ip link set vxlan${VNI} up

ip -d link show vxlan${VNI}
bridge fdb show br ${BR}
EOF

# === README ===
cat > "${BASE}/README.md" <<EOF
# Partie 2 — VXLAN (VNI=${VNI}, bridge ${BR})

## Arborescense
\`\`\`
P2/
├─ _${LOGIN}-1_g/boot.sh
├─ _${LOGIN}-2_g/boot.sh
├─ _${LOGIN}-1_g/boot_mcast.sh
├─ _${LOGIN}-2_g/boot_mcast.sh
├─ _${LOGIN}-1_s/host_setup.sh
├─ _${LOGIN}-2_s/host_setup.sh
└─ README.md
\`\`\`

## Adressage
- Underlay: ${UNDERLAY1_IP} ↔ ${UNDERLAY2_IP}
- Overlay (hosts): ${OVERLAY_H1} ↔ ${OVERLAY_H2}
- VXLAN: VNI ${VNI}, UDP ${VXLAN_PORT}, bridge ${BR}
- Multicast: ${MCAST_GRP}

## Lancement rapide
1. Démarrer les hôtes :
   - sur _${LOGIN}-1_s : \`bash host_setup.sh\`
   - sur _${LOGIN}-2_s : \`bash host_setup.sh\`
2. **Mode unicast** (par défaut) :
   - sur _${LOGIN}-1_g : \`bash boot.sh\`
   - sur _${LOGIN}-2_g : \`bash boot.sh\`
3. **Mode multicast** (option) :
   - sur _${LOGIN}-1_g : \`bash boot_mcast.sh\`
   - sur _${LOGIN}-2_g : \`bash boot_mcast.sh\`
   - Assurez-vous que l'underlay accepte le multicast (même segment L2/IGMP ok).

## Vérifications
- \`ping 192.168.10.12\` depuis host-1 (et inversement).
- \`ip -d link show vxlan${VNI}\` (VNI, group/remote, port).
- \`bridge fdb show br ${BR}\` (MAC apprises + entrée flood en unicast).
- \`tcpdump -ni eth0 udp port ${VXLAN_PORT}\` (encapsulation VXLAN visible).

## GNS3
- Reliez \`eth1\` des VTEPs aux hôtes; \`eth0\` des VTEPs ensemble (unicast) ou via un switch L2 supportant le multicast (multicast).
- Export: **File → Export portable project…** et placez le ZIP ici sous \`P2/\`.
EOF

# droits d'exécution
chmod +x "${D1S}/host_setup.sh" "${D2S}/host_setup.sh"
chmod +x "${D1G}/boot.sh" "${D2G}/boot.sh" "${D1G}/boot_mcast.sh" "${D2G}/boot_mcast.sh"

echo "✅ Génération terminée dans ${BASE}/ pour le login '${LOGIN}'."
echo "Fichiers prêts. Vous pouvez lancer les scripts sur vos nodes dans GNS3."

