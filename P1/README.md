# BADASS - Partie 1

## Description
Configuration de GNS3 avec Docker pour créer deux images:
1. **host_chajjar-1**: Host simple avec busybox
2. **routeur_chajjar**: Routeur avec Quagga (BGP, OSPF, IS-IS)

## Images Docker

### host_image
- Base: Alpine Linux
- Services: busybox, iproute2, iputils, bash

### routeur_image  
- Base: Alpine Linux
- Services: Quagga (zebra, bgpd, ospfd, isisd)

## Topologie
```
host_chajjar-1 (192.168.1.10/24) ←→ routeur_chajjar (192.168.1.1/24)
```

## Tests
```bash
# Construire les images
./build_images.sh

# Tester avec Docker
docker network create --subnet=192.168.1.0/24 badass-net
docker run -d --name routeur_chajjar --network badass-net --ip 192.168.1.1 routeur_image
docker run -d --name host_chajjar-1 --network badass-net --ip 192.168.1.10 host_image

# Ping test
docker exec host_chajjar-1 ping -c 3 192.168.1.1
```

## Fichiers
- `Dockerfile.host`: Image host
- `Dockerfile.router`: Image routeur
- `start_services.sh`: Démarrage services Quagga
- `host_chajjar-1_config.sh`: Configuration host
- `routeur_chajjar_config.txt`: Configuration routeur
- `P1.gns3project`: Projet GNS3 exporté (à générer)
