#!/usr/bin/env bash
set -euxo pipefail
ip link set lo up
ip link set eth0 up
ip addr flush dev eth0
ip addr add 10.0.0.2/30 dev eth0
ip link set eth0 multicast on
ip link set eth1 up

ip link add br0 type bridge || true
ip link set br0 up

ip link add vxlan10 type vxlan id 10 dstport 4789 \
  group 239.1.1.1 dev eth0 || true

ip link set vxlan10 master br0
ip link set eth1 master br0
ip link set vxlan10 up

ip -d link show vxlan10
bridge fdb show br br0
