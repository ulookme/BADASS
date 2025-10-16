#!/bin/bash

echo "╔════════════════════════════════════════════════════════╗"
echo "║     BADASS - Script de test global                     ║"
echo "╚════════════════════════════════════════════════════════╝"

# Vérification de l'environnement
echo ""
echo "=== Vérification de l'environnement ==="

# Docker
if command -v docker &> /dev/null; then
    echo "✓ Docker installé: $(docker --version)"
else
    echo "✗ Docker n'est pas installé"
    exit 1
fi

# GNS3
if command -v gns3 &> /dev/null; then
    echo "✓ GNS3 installé"
else
    echo "✗ GNS3 n'est pas installé"
fi

# Images Docker
echo ""
echo "=== Images Docker disponibles ==="
docker images | grep -E "host_image|routeur_image" || echo "Aucune image trouvée - Exécuter P1/build_images.sh"

# Structure des fichiers
echo ""
echo "=== Structure du projet ==="
for part in P1 P2 P3; do
    if [ -d "$part" ]; then
        echo "✓ $part/ existe"
        file_count=$(find "$part" -type f | wc -l)
        echo "  └─ $file_count fichiers"
    else
        echo "✗ $part/ manquant"
    fi
done

echo ""
echo "=== Tests par partie ==="

# P1
if [ -f "P1/build_images.sh" ]; then
    echo "✓ P1: Script de build présent"
    if docker images | grep -q "host_image"; then
        echo "  └─ Images construites"
    else
        echo "  └─ Images non construites - Exécuter: cd P1 && ./build_images.sh"
    fi
else
    echo "✗ P1: Fichiers manquants"
fi

# P2
if [ -f "P2/test_p2.sh" ]; then
    echo "✓ P2: Script de test présent"
else
    echo "✗ P2: Fichiers manquants"
fi

# P3
if [ -f "P3/test_p3.sh" ]; then
    echo "✓ P3: Script de test présent"
else
    echo "✗ P3: Fichiers manquants"
fi

echo ""
echo "╔════════════════════════════════════════════════════════╗"
echo "║  Prochaines étapes:                                    ║"
echo "║  1. cd P1 && ./build_images.sh                         ║"
echo "║  2. Ouvrir GNS3 et configurer les images Docker        ║"
echo "║  3. Créer les projets P1, P2, P3 dans GNS3             ║"
echo "║  4. Appliquer les configurations                       ║"
echo "║  5. Tester avec test_p2.sh et test_p3.sh               ║"
echo "╚════════════════════════════════════════════════════════╝"
