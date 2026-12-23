#!/usr/bin/env bash
set -euo pipefail

echo "=== Installing LineageOS 16.0 build dependencies (Ubuntu/Debian) ==="
sudo apt-get update
sudo apt-get install -y \
    bc bison build-essential ccache curl flex g++-multilib gcc-multilib git \
    gnupg gperf imagemagick lib32ncurses5-dev lib32readline-dev lib32z1-dev \
    liblz4-tool libncurses5 libncurses5-dev libsdl1.2-dev libssl-dev \
    libxml2 libxml2-utils lzop patchelf pngcrush python-is-python3 python3 \
    rsync schedtool squashfs-tools xsltproc zip zlib1g-dev

echo "=== Installing Google repo tool ==="
mkdir -p "$HOME/.local/bin"
curl -sSL https://storage.googleapis.com/git-repo-downloads/repo -o "$HOME/.local/bin/repo"
chmod a+x "$HOME/.local/bin/repo"
echo 'Ensure $HOME/.local/bin is in your PATH.'

echo "=== Configuring ccache (50 GB) ==="
export USE_CCACHE=1
export CCACHE_DIR="$HOME/.ccache"
ccache -M 50G

echo "=== Checking recommended resources ==="
df -h .
free -h
echo "NOTE: Full LineageOS 16.0 sync + build needs ~200 GB free disk and 16+ GB RAM."
