#!/bin/bash

echo "╔═══════════════════════════════════════════════════╗"
echo "║         TESTS PARTIE 3 - BGP EVPN                 ║"
echo "╚═══════════════════════════════════════════════════╝"

echo ""
echo "=== Test 1: OSPF Neighbors ==="
echo "Sur chajjar-1 (RR):"
echo "  vtysh -c 'show ip ospf neighbor'"
echo ""

echo "=== Test 2: BGP Summary ==="
echo "Sur chajjar-1 (RR):"
echo "  vtysh -c 'show bgp summary'"
echo ""

echo "=== Test 3: BGP EVPN Summary ==="
echo "Sur chajjar-1 (RR):"
echo "  vtysh -c 'show bgp l2vpn evpn summary'"
echo ""

echo "=== Test 4: Routes EVPN Type 3 (IMET) ==="
echo "Sur chajjar-2:"
echo "  vtysh -c 'show bgp l2vpn evpn'"
echo "Attendu: 3 routes type-3 (une par VTEP)"
echo ""

echo "=== Test 5: Routes EVPN Type 2 (MAC/IP) ==="
echo "Démarrer les hosts puis:"
echo "  vtysh -c 'show bgp l2vpn evpn route type macip'"
echo "Attendu: routes type-2 avec les MACs des hosts"
echo ""

echo "=== Test 6: Table FDB ==="
echo "Sur chajjar-2:"
echo "  bridge fdb show dev vxlan10"
echo ""

echo "=== Test 7: Connectivité inter-hosts ==="
echo "Sur host_chajjar-1:"
echo "  ping -c 3 20.1.1.2"
echo "  ping -c 3 20.1.1.3"
echo ""

echo "=== Test 8: Capture VXLAN ==="
echo "Sur chajjar-1 interface eth0:"
echo "  tcpdump -i eth0 -n port 4789 -vv"
echo ""

echo "╔═══════════════════════════════════════════════════╗"
echo "║         Commandes de debug utiles                 ║"
echo "╚═══════════════════════════════════════════════════╝"
echo "show ip route               # Table de routage"
echo "show bgp l2vpn evpn         # Toutes les routes EVPN"
echo "show evpn vni               # Informations VNI"
echo "show evpn rmac vni all      # Router MACs"
echo "ip -d link show vxlan10     # Détails interface VXLAN"
