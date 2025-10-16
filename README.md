# BADASS - BGP At Doors of Autonomous Systems is Simple

Projet de configuration réseau avancée avec GNS3, Docker, VXLAN et BGP EVPN.

## 📋 Structure du projet

```
BADASS/
├── P1/                          # Partie 1: GNS3 + Docker
│   ├── Dockerfile.host
│   ├── Dockerfile.router
│   ├── start_services.sh
│   ├── build_images.sh
│   ├── host_chajjar-1.txt
│   ├── routeur_chajjar.txt
│   ├── README_P1.md
│   └── P1.gns3project           # À générer après config
│
├── P2/                          # Partie 2: VXLAN
│   ├── routeur_chajjar-1_static.txt
│   ├── routeur_chajjar-2_static.txt
│   ├── routeur_chajjar-1_multicast.txt
│   ├── routeur_chajjar-2_multicast.txt
│   ├── host_chajjar-1.txt
│   ├── host_chajjar-2.txt
│   ├── test_p2.sh
│   ├── README_P2.md
│   └── P2.gns3project           # À générer après config
│
└── P3/                          # Partie 3: BGP EVPN
    ├── chajjar-1_RR.txt        # Route Reflector
    ├── chajjar-2_leaf.txt      # VTEP Leaf 1
    ├── chajjar-3_leaf.txt      # VTEP Leaf 2
    ├── chajjar-4_leaf.txt      # VTEP Leaf 3
    ├── host_chajjar-1.txt
    ├── host_chajjar-2.txt
    ├── host_chajjar-3.txt
    ├── test_p3.sh
    ├── README_P3.md
    └── P3.gns3project           # À générer après config
```

## 🚀 Installation et démarrage rapide

### Prérequis
- Machine virtuelle (Debian/Ubuntu recommandé)
- Docker installé
- GNS3 installé (version 2.2+)
- 4GB RAM minimum, 8GB recommandé
- 20GB espace disque

### Installation rapide

```bash
# Cloner ou créer le projet
mkdir -p ~/BADASS
cd ~/BADASS

# Si tu as le script setup_badass_complete.sh
chmod +x setup_badass_complete.sh
./setup_badass_complete.sh chajjar

# Sinon, tous les fichiers sont déjà créés dans P1, P2, P3
```

## 📚 Documentation par partie

### Partie 1 - Configuration GNS3 avec Docker
Voir [P1/README_P1.md](P1/README_P1.md)

**Objectif**: Créer deux images Docker et les intégrer dans GNS3
- Image 1: Host simple avec busybox
- Image 2: Routeur avec BGP, OSPF, IS-IS

**Durée estimée**: 1-2 heures

### Partie 2 - VXLAN
Voir [P2/README_P2.md](P2/README_P2.md)

**Objectif**: Configurer un réseau VXLAN en mode statique puis multicast
- Comprendre l'encapsulation VXLAN
- Configuration de bridges Linux
- Découverte dynamique avec multicast

**Durée estimée**: 2-3 heures

### Partie 3 - BGP EVPN
Voir [P3/README_P3.md](P3/README_P3.md)

**Objectif**: Créer un data center avec BGP EVPN et route reflector
- Route Reflector BGP
- VTEPs avec apprentissage automatique des MACs
- Routes EVPN type-2 et type-3

**Durée estimée**: 4-6 heures

## 🔧 Ordre de réalisation

1. **P1**: Créer et tester les images Docker
2. **P2**: Maîtriser VXLAN (statique puis multicast)
3. **P3**: Implémenter BGP EVPN complet

⚠️ **Important**: Ne pas passer à la partie suivante avant d'avoir validé la précédente !

## 📖 Concepts à comprendre

### BGP (Border Gateway Protocol)
- Protocole de routage inter-domaines
- AS (Autonomous System)
- iBGP vs eBGP
- Route Reflector

### VXLAN (Virtual Extensible LAN)
- Encapsulation Layer 2 over Layer 3
- VNI (VXLAN Network Identifier)
- VTEP (VXLAN Tunnel Endpoint)
- Underlay vs Overlay

### EVPN (Ethernet VPN)
- MP-BGP extension
- Route types (2, 3, 5)
- MAC learning via control plane
- Remplacement du data plane flooding

### OSPF (Open Shortest Path First)
- Protocole de routage à état de liens
- Areas
- Router-ID
- LSA (Link State Advertisement)

### IS-IS (Intermediate System to Intermediate System)
- Protocole de routage alternatif à OSPF
- Basé sur le modèle OSI

## 🧪 Tests et validation

Chaque partie contient un script de test:
- `P1/` : Tests de base (pas de script, tests manuels)
- `P2/test_p2.sh` : Tests VXLAN
- `P3/test_p3.sh` : Tests BGP EVPN complets

### Validation finale

```bash
# P1: Les deux conteneurs communiquent
ping entre host et routeur ✓

# P2: VXLAN fonctionne
ping entre hosts via VXLAN ✓
Capture Wireshark montre encapsulation ✓

# P3: BGP EVPN fonctionne
3 VTEPs découverts automatiquement ✓
Routes type-2 et type-3 présentes ✓
Ping entre tous les hosts ✓
```

## 📤 Soumission

### Structure finale pour Git
```
~/BADASS/
├── P1/
│   ├── P1.gns3project  (fichier ZIP avec images)
│   └── fichiers de config commentés
├── P2/
│   ├── P2.gns3project  (fichier ZIP avec images)
│   └── fichiers de config commentés
└── P3/
    ├── P3.gns3project  (fichier ZIP avec images)
    └── fichiers de config commentés
```

### Checklist avant soumission
- [ ] Tous les noms contiennent ton login
- [ ] Fichiers .gns3project exportés en ZIP avec images
- [ ] Configurations commentées en détail
- [ ] Tests validés pour chaque partie
- [ ] README à jour dans chaque dossier

## 🆘 Troubleshooting

### Docker ne démarre pas dans GNS3
```bash
# Vérifier que Docker fonctionne
docker ps

# Vérifier les droits
sudo usermod -aG docker $USER
# Puis se déconnecter et reconnecter
```

### Quagga ne démarre pas
```bash
# Vérifier les logs
tail -f /var/log/quagga/*.log

# Vérifier les permissions
ls -la /etc/quagga/
chown quagga:quagga /etc/quagga/*.conf
```

### VXLAN ne fonctionne pas
```bash
# Vérifier que l'interface existe
ip link show vxlan10

# Vérifier la configuration
ip -d link show vxlan10

# Recréer si nécessaire
ip link del vxlan10
# Puis recréer avec les bonnes options
```

### BGP n'établit pas de voisinage
```bash
# Vérifier connectivité IP
ping <neighbor_ip>

# Vérifier la config BGP
vtysh -c "show bgp neighbors"

# Vérifier les logs
tail -f /var/log/quagga/bgpd.log
```

## 📚 Ressources

### RFCs importantes
- RFC 4271: BGP-4
- RFC 4760: MP-BGP
- RFC 7348: VXLAN
- RFC 7432: BGP EVPN

### Documentation
- GNS3: https://docs.gns3.com/
- Quagga: http://www.nongnu.org/quagga/
- FRRouting: https://docs.frrouting.org/

### Commandes utiles

```bash
# Docker
docker ps                    # Conteneurs actifs
docker images               # Images disponibles
docker exec -it <id> bash   # Accéder à un conteneur

# Réseau Linux
ip link show                # Interfaces réseau
ip addr show                # Adresses IP
ip route show               # Table de routage
bridge fdb show             # Forwarding database

# Quagga/FRR
vtysh                       # CLI Quagga
show running-config         # Configuration active
show ip route               # Table de routage
show ip bgp summary         # Résumé BGP
show ip ospf neighbor       # Voisins OSPF
```

## 👥 Auteur

Projet réalisé par: **chajjar**
Date: $(date +%Y-%m-%d)

---

**Bon courage pour le projet ! 🚀**
