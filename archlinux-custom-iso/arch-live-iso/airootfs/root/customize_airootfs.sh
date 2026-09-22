#!/bin/bash

set -e

# Enable graphical boot
systemctl set-default graphical.target

# Enable services
systemctl enable NetworkManager.service
systemctl enable sddm.service

# Create live user
useradd --create-home --shell /bin/bash --groups wheel liveuser

# Passwordless sudo for liveuser
echo "liveuser ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/liveuser
chmod 440 /etc/sudoers.d/liveuser

# Configure SDDM autologin

plasma-apply-lookandfeel traummaus-dark
systemctl --user restart plasma-plasmashell