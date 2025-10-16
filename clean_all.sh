#!/bin/bash
echo "=== Nettoyage complet Docker ==="

echo "Arrêt de tous les conteneurs..."
docker stop $(docker ps -aq) 2>/dev/null

echo "Suppression de tous les conteneurs..."
docker rm -f $(docker ps -aq) 2>/dev/null

echo "Suppression des réseaux personnalisés..."
docker network prune -f

echo ""
echo "✓ Nettoyage terminé!"
echo ""
docker ps -a
