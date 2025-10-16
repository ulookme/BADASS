#!/usr/bin/env bash
set -euxo pipefail
ip link set dev lo up
ip link set dev eth0 up
ip addr flush dev eth0
ip addr add 192.168.10.12/24 dev eth0
ip addr show dev eth0
