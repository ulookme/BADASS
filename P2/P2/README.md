# Partie 2 — VXLAN (VNI=10, bridge br0)

## Arborescense
```
P2/
├─ _chajjar-1_g/boot.sh
├─ _chajjar-2_g/boot.sh
├─ _chajjar-1_g/boot_mcast.sh
├─ _chajjar-2_g/boot_mcast.sh
├─ _chajjar-1_s/host_setup.sh
├─ _chajjar-2_s/host_setup.sh
└─ README.md
```

## Adressage
- Underlay: 10.0.0.1/30 ↔ 10.0.0.2/30
- Overlay (hosts): 192.168.10.11/24 ↔ 192.168.10.12/24
- VXLAN: VNI 10, UDP 4789, bridge br0
- Multicast: 239.1.1.1

## Lancement rapide
1. Démarrer les hôtes :
   - sur _chajjar-1_s : `bash host_setup.sh`
   - sur _chajjar-2_s : `bash host_setup.sh`
2. **Mode unicast** (par défaut) :
   - sur _chajjar-1_g : `bash boot.sh`
   - sur _chajjar-2_g : `bash boot.sh`
3. **Mode multicast** (option) :
   - sur _chajjar-1_g : `bash boot_mcast.sh`
   - sur _chajjar-2_g : `bash boot_mcast.sh`
   - Assurez-vous que l'underlay accepte le multicast (même segment L2/IGMP ok).

## Vérifications
- `ping 192.168.10.12` depuis host-1 (et inversement).
- `ip -d link show vxlan10` (VNI, group/remote, port).
- `bridge fdb show br br0` (MAC apprises + entrée flood en unicast).
- `tcpdump -ni eth0 udp port 4789` (encapsulation VXLAN visible).

## GNS3
- Reliez `eth1` des VTEPs aux hôtes; `eth0` des VTEPs ensemble (unicast) ou via un switch L2 supportant le multicast (multicast).
- Export: **File → Export portable project…** et placez le ZIP ici sous `P2/`.
