#!/usr/bin/env bash
set -ouex pipefail

# 1. Install extra packages baked into Avinya OS
dnf5 install -y \
    fastfetch \
    btop

# 2. Rebrand the OS name shown in KDE Settings and terminals
sed -i 's/^PRETTY_NAME=.*/PRETTY_NAME="Avinya OS (Gaming Edition)"/' /usr/lib/os-release
sed -i 's/^NAME=.*/NAME="Avinya OS"/' /usr/lib/os-release

# 3. Clean up package cache so the ISO stays smaller
dnf5 clean all
