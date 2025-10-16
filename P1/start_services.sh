#!/bin/bash

echo "=== Démarrage des services Quagga ==="

# Démarrage de Zebra
if [ -f /etc/quagga/zebra.conf ]; then
    echo "Démarrage de Zebra..."
    /usr/lib/quagga/zebra -d -f /etc/quagga/zebra.conf
    sleep 1
fi

# Démarrage de BGPd
if [ -f /etc/quagga/bgpd.conf ]; then
    echo "Démarrage de BGPd..."
    /usr/lib/quagga/bgpd -d -f /etc/quagga/bgpd.conf
    sleep 1
fi

# Démarrage de OSPFd
if [ -f /etc/quagga/ospfd.conf ]; then
    echo "Démarrage de OSPFd..."
    /usr/lib/quagga/ospfd -d -f /etc/quagga/ospfd.conf
    sleep 1
fi

# Démarrage de IS-IS
if [ -f /etc/quagga/isisd.conf ]; then
    echo "Démarrage de IS-ISd..."
    /usr/lib/quagga/isisd -d -f /etc/quagga/isisd.conf
    sleep 1
fi

echo "=== Services démarrés ==="
echo "Utilisez 'vtysh' pour accéder à la CLI"

# Garder le conteneur actif
tail -f /dev/null
