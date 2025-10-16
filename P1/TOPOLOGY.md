# P1 - Topologie

## Architecture
```
host_chajjar-1 (192.168.1.10/24) ←→ routeur_chajjar (192.168.1.1/24)
```

## Images Docker
- **host_image:latest** : Alpine + busybox + outils réseau
- **routeur_image:latest** : Alpine + Quagga (BGP, OSPF, IS-IS)

## Déploiement
```bash
./deploy_p1.sh
```

## Tests de validation
✅ Connectivité réseau (ping)
✅ Services Quagga actifs
✅ Configuration IP automatique

## Commandes utiles
```bash
# Accéder au host
docker exec -it host_chajjar-1 bash

# Accéder au routeur
docker exec -it routeur_chajjar bash

# Vérifier Quagga
docker exec routeur_chajjar ps aux | grep quagga

# Accéder à vtysh
docker exec -it routeur_chajjar vtysh
```
