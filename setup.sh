#!/bin/bash

if [[ $EUID -ne 0 ]]; then
   echo "You must be root to do this." 1>&2
   exit 1
fi

apt update
apt upgrade -y
apt install -u apt-transport-https ca-certificates software-properties-common make fish
chsh -s /usr/bin/fish
curl -fsSL https://starship.rs/install.sh | sh
mkdir -p ~/.config/fish
echo "eval (dircolors -c \$HOME/.dircolors | sed 's/>&\/dev\/null$//')" >> ~/.config/fish/config.fish
echo "export QUOTING_STYLE=literal" >> ~/.config/fish/config.fish
echo "starship init fish | source" >>  ~/.config/fish/config.fish
mkdir -p ~/.config && ln -s $HOME/rpi4/shell/starship.toml $HOME/.config/starship.toml

curl -LJO https://github.com/topgrade-rs/topgrade/releases/download/v14.0.1/topgrade-v14.0.1-aarch64-unknown-linux-musl.tar.gz
tar zvxf topgrade-v14.0.1-aarch64-unknown-linux-musl.tar.gz
rm -f topgrade-v14.0.1-aarch64-unknown-linux-musl.tar.gz
sudo mv topgrade /usr/local/bin

#
# https://github.com/linuxserver/docker-radarr/issues/118
#

# wget http://ftp.us.debian.org/debian/pool/main/libs/libseccomp/libseccomp2_2.4.4-1~bpo10+1_armhf.deb
# dpkg -i libseccomp2_2.4.4-1~bpo10+1_armhf.deb
# rm -f libseccomp2_2.4.4-1~bpo10+1_armhf.deb

#
# Mounts and directories
#

mkdir /media/Media
sudo echo "192.168.115.136:/mnt/md0/media /media/Media  nfs4      noauto,x-systemd.automount,x-systemd.mount-timeout=10,x-systemd.idle-timeout=1min,retrans=1,retry=0,noatime,nodiratime,_netdev    0       0" >> /etc/fstab
mount /media/Media

mkdir /media/Backup
echo "192.168.115.136:/mnt/md0/backup /media/Backup  nfs4      noauto,x-systemd.automount,x-systemd.mount-timeout=10,x-systemd.idle-timeout=1min,retrans=1,retry=0,noatime,nodiratime,_netdev    0       0" >> /etc/fstab
mount /media/Backup

# echo "/media  /etc/auto.nfsdb  --timeout=180" >> /etc/auto.master
# echo "Media  -fstype=nfs,rw,soft  192.168.115.136:/mnt/md0/media" >> /etc/auto.nfsdb
# echo "Backup  -fstype=nfs,rw,soft  192.168.115.136:/mnt/md0/backup" >> /etc/auto.nfsdb


# sudo /etc/init.d/autofs start
# sudo systemctl enable autofs.service

mkdir -p /var/media/{plex,sonarr,tautulli,jackett,transmission,torrents,watch}

#
# Docker
#
curl -sSL https://get.docker.com | sh
usermod -aG docker pi

#
# Docker compose
#

apt install -y libffi-dev libssl-dev python3 python3-pip sqlite3
#pip3 install docker-compose #FIXME

#
# Cronjobs for backing up data and updating
#

# (crontab -l 2>/dev/null; echo '30 3 * * * PATH=$PATH:/usr/local/bin /home/pi/rpi4/media-center/update.sh') | crontab -
# (crontab -l 2>/dev/null; echo '30 4 * * * PATH=$PATH:/usr/local/bin /home/pi/rpi4/media-center/backup.sh') | crontab -

#
# Disable Password Login via SSH
#

sed -i 's/^#PasswordAuthentication yes/PasswordAuthentication no/g' /etc/ssh/sshd_config
sed -i 's/^#PermitRootLogin prohibit-password/PermitRootLogin no/g' /etc/ssh/sshd_config
sed -i 's/^#PubkeyAuthentication yes/PubkeyAuthentication yes/g' /etc/ssh/sshd_config
sed -i 's/^UsePAM yes/UsePAM no/g' /etc/ssh/sshd_config

#
# Homebridge
#

# NodeJS
apt install -y gnupg
mkdir -p /etc/apt/keyrings
echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_20.x nodistro main" | sudo tee /etc/apt/sources.list.d/nodesource.list
apt update
apt install -y nodejs gcc g++ python net-tools 

# Needed for Ecovac
apt install -y build-essential libcairo2-dev libpango1.0-dev libjpeg-dev libgif-dev librsvg2-dev

# Needd to wake NAS
apt install -y wakeonlan

# Install Homebridge
sudo git config --global url."https://github.com/".insteadOf git@github.com:
sudo git config --global url."https://".insteadOf git://
sudo npm install --location=global --unsafe-perm homebridge homebridge-config-ui-x
sudo npm install --location=global homebridge-deebotecovacs homebridge-webos-tv homebridge-cmdswitch2 homebridge-sony-audio homebridge-broadlink-rm-pro hap-nodejs
sudo hb-service install --user homebridge

# edit homebridge-sony-audio/dist/discoverer.js, add explicitSocketBind: true to node_ssdp_1.Client()

#
# Profile
#

rm -f $HOME/.dircolors
ln -s $HOME/rpi4/shell/.dircolors $HOME/.dircolors

# Create homebridge user, generate ssh-keygen, ssh to nas to add to known_hosts
# Add homebridge user on nas, set authorized_keys, edit /etc/ssh/sshd_config and add to AllowedUsers
# Add to /etc/sudoers 
# homebridge ALL=(ALL) NOPASSWD: /sbin/poweroff, /sbin/reboot, /sbin/shutdown
