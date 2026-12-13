#!/usr/bin/env bash

custompacks="
    arch-install-scripts
    awk
    base-devel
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
    pacman-contrib
    sed
    squashfs-tools"
sudo pacman --needed --noconfirm -S $custompacks