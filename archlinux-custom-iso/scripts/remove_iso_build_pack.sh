#!/usr/bin/env bash

custompacks="
    arch-install-scripts
    awk
    dosfstools
    e2fsprogs
    erofs-utils
    findutils
    grub
    gzip
    libarchive
    libisoburn
    mtools
    openssl
    pacman
    sed
    squashfs-tools"
sudo pacman -Rss $custompacks