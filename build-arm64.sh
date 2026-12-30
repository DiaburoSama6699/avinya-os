#!/bin/bash
set -ouex pipefail

# Install gaming tools + FEX-Emu (x86/x86_64 emulator for ARM64)
dnf5 install -y \
    fastfetch \
    btop \
    gamescope \
    gamemode \
    mangohud \
    fex-emu

# Brand the OS as Avinya OS (keep ID=fedora for image builder compatibility)
sed -i 's/^PRETTY_NAME=.*/PRETTY_NAME="Avinya OS 45 (ARM64 Gaming Edition)"/' /usr/lib/os-release
sed -i 's/^NAME=.*/NAME="Avinya OS"/' /usr/lib/os-release
sed -i 's/^ID=.*/ID=fedora/' /usr/lib/os-release

# Clean up dnf caches so bootc container lint stays clean
dnf5 clean all
rm -rf /var/cache/libdnf5 /var/log/dnf5.log /run/dnf
