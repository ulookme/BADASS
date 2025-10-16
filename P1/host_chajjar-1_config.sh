#!/bin/bash
# ===============================================
# Configuration HOST_CHAJJAR-1
# ===============================================
# Description: Machine hôte simple pour tests
# Interface: eth0 vers routeur_chajjar
# ===============================================

# Configuration de l'interface réseau
ip addr add 192.168.1.10/24 dev eth0
ip link set eth0 up

# Route par défaut vers le routeur
ip route add default via 192.168.1.1

# Afficher la configuration
echo "=== Configuration appliquée ==="
ip addr show eth0
ip route show

# Test de connectivité
echo "=== Test ping vers routeur ==="
ping -c 3 192.168.1.1
