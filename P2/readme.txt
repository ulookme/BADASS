# Partie 2 — VXLAN (VNI=10, bridge `br0`) — Guide Terminal + Vérifs

**Auteur :** chajjar

## Topologie & Adressage

- **Nœuds**
  - VTEP-1 : `_chajjar-1_g` (eth0 = underlay, eth1 = access)
  - VTEP-2 : `_chajjar-2_g` (eth0 = underlay, eth1 = access)
  - Host-1 : `_chajjar-1_s` (eth0)
  - Host-2 : `_chajjar-2_s` (eth0)
- **Underlay**
  - VTEP-1 `eth0` → `10.0.0.1/30`
  - VTEP-2 `eth0` → `10.0.0.2/30`
- **Overlay**
  - Host-1 `eth0` → `192.168.10.11/24`
  - Host-2 `eth0` → `192.168.10.12/24`
- **VXLAN**
  - VNI **10**, UDP **4789**, bridge **`br0`**
  - **Multicast** (dynamique) : groupe **239.1.1.1**

---

## Démarrage 100% Terminal (Docker pur)

Depuis le dossier parent (ex: `~/BADASS/P2`) :

```bash
# Unicast (statique)
bash p2_docker_nogui.sh chajjar

# Multicast (dynamique)
bash p2_docker_nogui.sh chajjar --mcast

# Host-1 → Host-2
docker exec -it p2_chajjar_1_s sh -lc "ping -c3 192.168.10.12"
# (option) Host-2 → Host-1
docker exec -it p2_chajjar_2_s sh -lc "ping -c3 192.168.10.11"



# VTEP-1
docker exec -it p2_chajjar_1_g bash -lc "ip -d link show vxlan10; echo '---'; bridge fdb show br br0; echo '---'; bridge link"

# VTEP-2
docker exec -it p2_chajjar_2_g bash -lc "ip -d link show vxlan10; echo '---'; bridge fdb show br br0"


ip -d link show vxlan10 contient vxlan id 10 et remote <IP du VTEP distant>

bridge fdb show br br0 contient l’entrée flood :

VTEP-1 : 00:00:00:00:00:00 dev vxlan10 dst 10.0.0.2

VTEP-2 : 00:00:00:00:00:00 dev vxlan10 dst 10.0.0.1


# Underlay (VXLAN UDP/4789)
docker exec -it p2_chajjar_1_g bash -lc "tcpdump -ni eth0 udp port 4789 -c 5"

# Overlay (ICMP dans le tunnel)
docker exec -it p2_chajjar_1_g bash -lc "tcpdump -eni vxlan10 icmp -c 5"


Vérifications — Multicast (dynamique)
Basculer en multicast
bash p2_docker_nogui.sh chajjar --mcast

# VTEP-1
docker exec -it p2_chajjar_1_g bash -lc "ip -d link show vxlan10 | grep -E 'vxlan id|group'; echo '---'; bridge fdb show br br0"

# VTEP-2
docker exec -it p2_chajjar_2_g bash -lc "ip -d link show vxlan10 | grep -E 'vxlan id|group'; echo '---'; bridge fdb show br br0"

ip -d link show vxlan10 affiche group 239.1.1.1

Pings overlay OK (voir ci-dessous)

Pings overlay (multicast)

docker exec -it p2_chajjar_1_s sh -lc "ping -c3 192.168.10.12"
docker exec -it p2_chajjar_2_s sh -lc "ping -c3 192.168.10.11"


Traces encapsulation (multicast)
docker exec -it p2_chajjar_1_g bash -lc "tcpdump -ni eth0 udp port 4789 -c 5"


Debug rapide
# Résumé VTEP-1
docker exec -it p2_chajjar_1_g bash -lc "ip -d link show vxlan10; echo; bridge fdb show br br0; echo; ip addr; echo; ip route"

# Résumé VTEP-2
docker exec -it p2_chajjar_2_g bash -lc "ip -d link show vxlan10; echo; bridge fdb show br br0; echo; ip addr; echo; ip route"

# Hosts (IP/ARP/route)
docker exec -it p2_chajjar_1_s sh -lc "ip addr; echo; ip neigh; echo; arp -n; echo; ip route"
docker exec -it p2_chajjar_2_s sh -lc "ip addr; echo; ip neigh; echo; arp -n; echo; ip route"

# Sniff 10 paquets VXLAN (underlay, VTEP-1)
docker exec -it p2_chajjar_1_g bash -lc "tcpdump -ni eth0 udp port 4789 -vv -c 10"


Validation automatique (script)
bash validate_p2.sh                # unicast par défaut
bash validate_p2.sh --mcast       # tests en multicast

Le script :

teste les pings overlay,

affiche ip -d link show vxlan10 + bridge fdb show br br0,

retourne 0 si OK, ≠0 sinon.

# Stop & remove containers
docker rm -f p2_chajjar_1_s p2_chajjar_2_s p2_chajjar_1_g p2_chajjar_2_g 2>/dev/null || true

# Remove networks
docker network rm p2_underlay p2_access1 p2_access2 2>/dev/null || true

# Relance unicast
bash ../p2_docker_nogui.sh chajjar

# Relance multicast
bash ../p2_docker_nogui.sh chajjar --mcast



