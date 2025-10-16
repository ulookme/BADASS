#!/usr/bin/env bash
# p2_autodeploy.sh — rend exécutables, déploie dans les conteneurs Docker GNS3 et démarre
# Usage: bash p2_autodeploy.sh <login> [--mcast]
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <login> [--mcast]"
  exit 1
fi

LOGIN="$1"
MODE="unicast"
[[ "${2:-}" == "--mcast" ]] && MODE="mcast"

# 0) chemins
ROOT_DIR="$(pwd)"
SUBDIR="${ROOT_DIR}/P2"           # ton script create_p2.sh a mis le contenu ici
if [[ ! -d "${SUBDIR}" ]]; then
  echo "❌ Dossier ${SUBDIR} introuvable. Assure-toi d'être dans ~/BADASS/P2"
  exit 1
fi

echo "▶ Rendre les scripts exécutables…"
chmod +x "${SUBDIR}"/_"${LOGIN}"-*/*/*.sh 2>/dev/null || true
chmod +x "${SUBDIR}"/_"${LOGIN}"-*/**.sh 2>/dev/null || true
chmod +x "${SUBDIR}"/_"${LOGIN}"-*/*.sh || true

# 1) Cherche les conteneurs Docker GNS3
echo "▶ Détection des conteneurs Docker GNS3…"
mapfile -t NAMES < <(docker ps --format '{{.Names}}' || true)

if [[ ${#NAMES[@]} -eq 0 ]]; then
  echo "⚠️ Aucun conteneur Docker en cours. Lance d'abord ton projet P2 dans GNS3 (les nœuds Docker doivent être démarrés)."
  echo "   Tu peux quand même créer le ZIP de rendu (étape 4)."
fi

# Filtrage par rôle (basé sur le nommage que tu as choisi)
# Adapte ici si tes nœuds portent d'autres noms dans GNS3 :
G1_PATTERN="_${LOGIN}-1_g"
G2_PATTERN="_${LOGIN}-2_g"
S1_PATTERN="_${LOGIN}-1_s"
S2_PATTERN="_${LOGIN}-2_s"

find_container () {
  local pattern="$1"
  local found=""
  for n in "${NAMES[@]:-}"; do
    if [[ "$n" == *"$pattern"* ]]; then found="$n"; break; fi
  done
  echo "$found"
}

C_G1="$(find_container "$G1_PATTERN")"
C_G2="$(find_container "$G2_PATTERN")"
C_S1="$(find_container "$S1_PATTERN")"
C_S2="$(find_container "$S2_PATTERN")"

echo "→ VTEP-1: ${C_G1:-non trouvé}"
echo "→ VTEP-2: ${C_G2:-non trouvé}"
echo "→ Host-1: ${C_S1:-non trouvé}"
echo "→ Host-2: ${C_S2:-non trouvé}"

copy_and_run() {
  local cname="$1"
  local local_path="$2"
  local remote_dir="/root/P2"
  local run_cmd="$3"

  if [[ -z "$cname" ]]; then
    echo "   ⏭️  conteneur manquant — on passe."
    return 0
  fi

  echo "   • Copie des fichiers vers ${cname}:${remote_dir}"
  docker exec "$cname" mkdir -p "$remote_dir"
  docker cp "$local_path/." "${cname}:${remote_dir}/"
  docker exec "$cname" chmod +x ${remote_dir}/*.sh || true

  echo "   • Exécution: ${run_cmd}"
  # lance dans un shell interactif pour voir les logs
  docker exec -i "$cname" bash -lc "$run_cmd"
}

# 2) Déploiement hôtes
echo "▶ Déploiement sur les hôtes…"
copy_and_run "$C_S1" "${SUBDIR}/_${LOGIN}-1_s" "bash /root/P2/host_setup.sh"
copy_and_run "$C_S2" "${SUBDIR}/_${LOGIN}-2_s" "bash /root/P2/host_setup.sh"

# 3) Déploiement VTEPs
echo "▶ Déploiement sur les VTEPs…"
if [[ "$MODE" == "mcast" ]]; then
  copy_and_run "$C_G1" "${SUBDIR}/_${LOGIN}-1_g" "ip link del vxlan10 2>/dev/null || true; bash /root/P2/boot_mcast.sh"
  copy_and_run "$C_G2" "${SUBDIR}/_${LOGIN}-2_g" "ip link del vxlan10 2>/dev/null || true; bash /root/P2/boot_mcast.sh"
else
  copy_and_run "$C_G1" "${SUBDIR}/_${LOGIN}-1_g" "ip link del vxlan10 2>/dev/null || true; bash /root/P2/boot.sh"
  copy_and_run "$C_G2" "${SUBDIR}/_${LOGIN}-2_g" "ip link del vxlan10 2>/dev/null || true; bash /root/P2/boot.sh"
fi

# 3bis) Test rapide si Host-1 présent
if [[ -n "$C_S1" ]]; then
  echo "▶ Test ping depuis Host-1 (si iputils présent) :"
  docker exec -i "$C_S1" sh -lc "ping -c3 192.168.10.12 || (echo 'ping indisponible: installe iputils ou utilise busybox ping')"
fi

# 4) ZIP de rendu
echo "▶ Création ZIP de rendu…"
( cd "${ROOT_DIR}" && zip -qr "P2.gns3project" "P2" )
echo "✅ Fini. ZIP créé: ${ROOT_DIR}/P2.gns3project"
echo "   Mode lancé: ${MODE}. Si tu n'as pas de GUI, tout se fait via docker exec."

