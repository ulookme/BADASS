# PARTIE 3 - BGP EVPN avec Route Reflector

## Architecture
```
                    wil-1 (Route Reflector)
                    /    |    \
                   /     |     \
              wil-2    wil-3    wil-4  (VTEPs/Leafs)
               |        |        |
          host_wil-1  host_wil-2  host_wil-3
```

## Concepts clés

### Route Reflector (RR)
- Centralise la distribution des routes BGP
- Évite les full-mesh iBGP
- Les leafs se connectent uniquement au RR

### VTEP (VXLAN Tunnel Endpoint)
- Encapsule/décapsule le trafic VXLAN
- Apprend les MACs via BGP EVPN
- Chaque leaf est un VTEP

### EVPN Routes
- **Type 2**: MAC/IP Advertisement (hosts)
- **Type 3**: IMET (Inclusive Multicast Ethernet Tag) - découverte des VTEPs
- **Type 5**: IP Prefix (routage L3)

## Configuration GNS3

### Topologie
1. Nouveau projet "P3"
2. Ajouter:
   - 1x routeur (wil-1) - Route Reflector
   - 3x routeur (wil-2, wil-3, wil-4) - Leafs
   - 3x host (host_wil-1, host_wil-2, host_wil-3)

3. Connexions:
   ```
   wil-1 eth0 <-> wil-2 eth0
   wil-1 eth1 <-> wil-3 eth0
   wil-1 eth2 <-> wil-4 eth0
   
   wil-2 eth1 <-> host_wil-1 eth0
   wil-3 eth1 <-> host_wil-2 eth0
   wil-4 eth1 <-> host_wil-3 eth0
   ```

## Application des configurations

### 1. Route Reflector (wil-1)
```bash
# Dans vtysh
configure terminal
# Copier zebra.conf
# Copier ospfd.conf
# Copier bgpd.conf
write memory
```

### 2. Leafs (wil-2, wil-3, wil-4)
Pour chaque leaf:
1. Configurer Quagga (zebra, ospf, bgp)
2. Exécuter le script shell pour VXLAN

```bash
# Partie Quagga
vtysh
configure terminal
# Copier la configuration

# Partie VXLAN (dans le shell)
# Copier les commandes ip link
```

### 3. Hosts
```bash
# Sur chaque host
# Copier le contenu du fichier host_X.txt
```

## Séquence de démarrage

1. **Démarrer tout le monde**
2. **Attendre 30 secondes** (convergence OSPF)
3. **Vérifier OSPF** sur wil-1:
   ```bash
   vtysh -c "show ip ospf neighbor"
   ```
   Doit voir 3 neighbors en état "Full"

4. **Vérifier BGP** sur wil-1:
   ```bash
   vtysh -c "show bgp summary"
   ```
   Doit voir 3 neighbors en état "Established"

5. **Vérifier EVPN** sur wil-1:
   ```bash
   vtysh -c "show bgp l2vpn evpn"
   ```
   Doit voir les routes type-3 (IMET)

6. **Démarrer les hosts**
7. **Vérifier routes type-2**:
   ```bash
   vtysh -c "show bgp l2vpn evpn route type macip"
   ```

8. **Tester connectivité**:
   ```bash
   # Depuis host_wil-1
   ping 20.1.1.2
   ping 20.1.1.3
   ```

## Troubleshooting

### OSPF ne converge pas
```bash
# Vérifier les interfaces
show ip ospf interface

# Vérifier la config
show running-config

# Logs
tail -f /var/log/quagga/ospfd.log
```

### BGP n'établit pas de session
```bash
# Vérifier la connectivité IP (loopback)
ping 1.1.1.254

# Vérifier BGP
show bgp neighbors

# Logs
tail -f /var/log/quagga/bgpd.log
```

### Pas de routes EVPN
```bash
# Vérifier que VXLAN est up
ip link show vxlan10

# Vérifier advertise-all-vni
show bgp l2vpn evpn vni

# Reconfigurer si nécessaire
vtysh
conf t
router bgp 1
address-family l2vpn evpn
advertise-all-vni
```

### Hosts ne pingent pas
```bash
# Vérifier les MACs dans la FDB
bridge fdb show dev vxlan10

# Vérifier les routes type-2
vtysh -c "show bgp l2vpn evpn route type macip"

# Vérifier avec tcpdump
tcpdump -i any icmp
```

## Export
File > Export portable project > Include base images > P3.gns3project
