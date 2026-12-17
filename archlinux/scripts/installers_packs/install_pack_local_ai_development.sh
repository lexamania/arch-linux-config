#!/usr/bin/env bash

sudo pacman --needed --noconfirm -S base-devel git curl wget unzip \
    jq ripgrep fd \
    nodejs npm

# curl -fsSl https://ollama.com/install.sh | sh
sudo pacman --needed --noconfirm -S ollama ollama-cuda ollama-vulkan
sudo systemctl enable --now ollama
ollama pull qwen3:8b