# Guide: Configuration VM pour BADASS

## 🖥️ Configuration depuis Mac

### Option 1: UTM (Recommandé pour Mac M1/M2/M3)

#### Installation
1. Installer UTM: https://mac.getutm.app/
2. Télécharger Debian 12 ARM64: https://www.debian.org/

#### Configuration VM
```
CPU: 4 cores
RAM: 8 GB
Disque: 40 GB
Réseau: Bridged ou Shared
```

#### Création de la VM
1. Ouvrir UTM
2. Créer > Virtualiser > Linux
3. Sélectionner l'ISO Debian
4. Configurer les ressources
5. Installer Debian (installation standard)

### Option 2: VirtualBox (Mac Intel uniquement)

#### Installation
```bash
brew install --cask virtualbox
brew install --cask virtualbox-extension-pack
```

#### Configuration VM
```
CPU: 4 cores
RAM: 8 GB
Disque: 40 GB dynamique
Réseau: NAT + Host-Only
```

### Option 3: VMware Fusion Player (Gratuit)

#### Installation
Télécharger depuis: https://www.vmware.com/products/fusion.html

#### Configuration similaire à VirtualBox

## 📦 Installation des outils dans la VM

### 1. Mise à jour du système

```bash
sudo apt update && sudo apt upgrade -y
```

### 2. Installation de Docker

```bash
# Installation des dépendances
sudo apt install -y apt-transport-https ca-certificates curl gnupg lsb-release

# Ajout de la clé GPG Docker
curl -fsSL https://download.docker.com/linux/debian/gpg | sudo gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg

# Ajout du repository
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/debian $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

# Installation
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io

# Ajout de l'utilisateur au groupe docker
sudo usermod -aG docker $USER

# Redémarrer la session ou:
newgrp docker

# Test
docker --version
docker run hello-world
```

### 3. Installation de GNS3

```bash
# Ajout du PPA GNS3
sudo add-apt-repository ppa:gns3/ppa
sudo apt update

# Installation
sudo apt install -y gns3-gui gns3-server

# Pendant l'installation:
# - Autoriser les utilisateurs non-root: OUI
# - Installer ubridge: OUI

# Ajout au groupe
sudo usermod -aG ubridge $USER
sudo usermod -aG libvirt $USER

# Redémarrer la session
```

### 4. Outils supplémentaires

```bash
sudo apt install -y \
    git \
    vim \
    wireshark \
    tcpdump \
    net-tools \
    iproute2 \
    bridge-utils \
    vlan

# Wireshark: autoriser les captures pour non-root
sudo dpkg-reconfigure wireshark-common
# Sélectionner "Yes"
sudo usermod -aG wireshark $USER
```

### 5. Configuration post-installation

```bash
# Redémarrer la VM pour appliquer les changements de groupe
sudo reboot
```

## 🚀 Transfert des fichiers Mac → VM

### Option 1: Git (Recommandé)

```bash
# Sur la VM
git clone <votre-repo>
cd BADASS
```

### Option 2: Dossier partagé (UTM)

1. Dans UTM: Settings > Sharing
2. Activer "Share Directory"
3. Sélectionner le dossier sur Mac
4. Dans la VM:
```bash
sudo mkdir /mnt/share
sudo mount -t 9p -o trans=virtio share /mnt/share
cp -r /mnt/share/BADASS ~/
```

### Option 3: SCP

```bash
# Depuis le Mac
scp -r ~/BADASS user@vm-ip:~/
```

### Option 4: Serveur web simple

```bash
# Sur Mac (dans le dossier BADASS)
python3 -m http.server 8000

# Sur la VM
wget -r http://<mac-ip>:8000/
```

## 🔧 Démarrage de GNS3

### Première utilisation

1. Lancer GNS3:
```bash
gns3
```

2. Setup Wizard:
   - Run appliances on my local computer: OK
   - Path for images: OK (par défaut)
   - Server: localhost, port 3080

### Configuration Docker dans GNS3

1. Edit > Preferences > Docker containers
2. New
3. Existing image
4. Sélectionner vos images

### Résolution des problèmes communs

#### GNS3 ne démarre pas
```bash
# Vérifier le service
sudo systemctl status gns3-server

# Redémarrer
sudo systemctl restart gns3-server

# Logs
journalctl -u gns3-server -f
```

#### Docker ne fonctionne pas dans GNS3
```bash
# Vérifier que Docker est accessible
docker ps

# Redémarrer le service GNS3
sudo systemctl restart gns3-server

# Vérifier les permissions
groups  # Doit contenir 'docker'
```

#### Problèmes de performance
```bash
# Augmenter la RAM de la VM (minimum 8GB)
# Dans UTM ou VirtualBox: arrêter la VM, augmenter RAM

# Vérifier la RAM disponible
free -h

# Limiter le nombre de conteneurs actifs simultanément
```

## 📊 Monitoring des ressources

```bash
# CPU et RAM
htop

# Docker
docker stats

# Réseau
iftop
nethogs
```

## 💾 Snapshots VM (Recommandé)

### Avant chaque partie majeure

**UTM:**
1. Arrêter la VM
2. Click droit sur la VM > Clone
3. Nommer: "BADASS_avant_P2"

**VirtualBox:**
1. Machine > Take Snapshot
2. Nommer avec description

### Points de snapshot recommandés
1. VM propre avec outils installés
2. Après P1 validé
3. Après P2 validé
4. Avant soumission finale

## 🔄 Workflow complet

### Sur Mac
```bash
# 1. Créer les fichiers
cd ~/BADASS
./setup_badass_complete.sh votre_login

# 2. Commit Git
git add .
git commit -m "Setup initial"
git push
```

### Sur VM
```bash
# 3. Cloner
git clone <votre-repo>
cd BADASS

# 4. Build Docker images (P1)
cd P1
./build_images.sh

# 5. Ouvrir GNS3 et configurer
gns3

# 6. Travailler sur chaque partie
# ...

# 7. Export et commit
# Dans GNS3: File > Export
git add P1/P1.gns3project
git commit -m "P1 terminé"
git push
```

## 🎯 Checklist installation

- [ ] VM créée (8GB RAM, 40GB disque)
- [ ] Debian installé et à jour
- [ ] Docker installé et fonctionnel
- [ ] GNS3 installé
- [ ] Utilisateur dans les groupes: docker, ubridge, libvirt, wireshark
- [ ] VM redémarrée après ajout aux groupes
- [ ] Test: `docker run hello-world` fonctionne
- [ ] Test: GNS3 démarre sans erreur
- [ ] Wireshark fonctionne
- [ ] Fichiers BADASS transférés

## 🆘 Support

### Logs utiles
```bash
# GNS3
journalctl -u gns3-server -f

# Docker
journalctl -u docker -f

# Système
dmesg | tail -50
```

### Réinitialisation complète

```bash
# Supprimer toutes les images Docker
docker system prune -a

# Réinitialiser GNS3
rm -rf ~/.config/GNS3

# Reconstruire les images
cd ~/BADASS/P1
./build_images.sh
```

---

**Note**: Pour Mac M1/M2/M3, utiliser UTM est fortement recommandé car VirtualBox ne supporte pas ARM64.
