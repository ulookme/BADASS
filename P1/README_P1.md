# PARTIE 1 - Configuration GNS3 avec Docker

## Étapes de réalisation

### 1. Construction des images Docker
```bash
cd ~/BADASS/P1
./build_images.sh
```

### 2. Configuration dans GNS3
1. Ouvrir GNS3
2. Edit > Preferences > Docker containers > New
3. Existing image > Sélectionner `host_image:latest`
   - Nom: host_wil-1
   - 1 network adapter
4. Répéter pour `routeur_image:latest`
   - Nom: routeur_wil
   - 2-3 network adapters

### 3. Création du projet
1. File > New blank project > "P1"
2. Glisser-déposer host_wil-1 et routeur_wil
3. Connecter avec un câble
4. Start all nodes

### 4. Configuration des équipements
Dans host_wil-1:
```bash
ip addr add 192.168.1.10/24 dev eth0
ip link set eth0 up
```

Dans routeur_wil (accès vtysh):
```bash
vtysh
configure terminal
# Copier le contenu de routeur_wil.txt
```

### 5. Tests
```bash
# Depuis host_wil-1
ping 192.168.1.1

# Depuis routeur_wil
show ip route
show ip bgp
show ip ospf neighbor
```

### 6. Export
File > Export portable project > Cocher "Include base images" > Save as P1.gns3project
