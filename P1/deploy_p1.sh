#!/bin/bash
echo "=== Déploiement BADASS P1 ==="

# Nettoyer
docker rm -f routeur_chajjar host_chajjar-1 2>/dev/null
docker network rm p1-net 2>/dev/null

# Créer réseau
docker network create --subnet=192.168.1.0/24 p1-net

# Démarrer routeur
docker run -d --name routeur_chajjar \
  --network p1-net \
  --ip 192.168.1.1 \
  --privileged \
  routeur_image

# Démarrer host  
docker run -d --name host_chajjar-1 \
  --network p1-net \
  --ip 192.168.1.10 \
  host_image

sleep 2

# Test
echo ""
echo "=== Test connectivité ==="
docker exec host_chajjar-1 ping -c 3 192.168.1.1

echo ""
echo "=== Conteneurs actifs ==="
docker ps --filter name=chajjar

echo ""
echo "✅ P1 déployé !"
