#!/bin/bash
echo "Installation des outils..."
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker $USER
sudo add-apt-repository ppa:gns3/ppa -y
sudo apt update
sudo apt install -y gns3-gui gns3-server git vim wireshark tcpdump net-tools iproute2 bridge-utils tree htop
sudo usermod -aG ubridge $USER
sudo usermod -aG libvirt $USER
echo "Redémarrer la VM: sudo reboot"
