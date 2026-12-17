#! /bin/bash

sudo pacman --needed --noconfirm -S plasma-meta \
                                    sddm \
                                    sddm-kcm \
                                    plasma-nm \
                                    plasma-pa \
                                    rtkit \
                                    plasma-systemmonitor \
                                    xdg-desktop-portal \
                                    xdg-desktop-portal-kde
sudo pacman --needed --noconfirm -S kclock
