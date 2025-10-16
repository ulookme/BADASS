#!/bin/bash

echo "=== Construction des images Docker ==="

echo "Building host image..."
docker build -t host_image:latest -f Dockerfile.host .

echo "Building router image..."
docker build -t routeur_image:latest -f Dockerfile.router .

echo ""
echo "=== Images créées ==="
docker images | grep -E "host_image|routeur_image"

echo ""
echo "Pour importer dans GNS3:"
echo "1. Edit > Preferences > Docker containers"
echo "2. New > Existing image"
echo "3. Sélectionner host_image:latest et routeur_image:latest"
