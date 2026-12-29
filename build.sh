#!/bin/bash
set -ouex pipefail

# 1. Install a few helpful starter tools
dnf5 install -y fastfetch btop

# 2. Rebrand the OS name to Avinya OS (keep ID=fedora so the ISO builder finds Fedora 45 installer repos)
sed -i 's/^PRETTY_NAME=.*/PRETTY_NAME="Avinya OS (Gaming Edition)"/' /usr/lib/os-release
sed -i 's/^NAME=.*/NAME="Avinya OS"/' /usr/lib/os-release
sed -i 's/^ID=.*/ID=fedora/' /usr/lib/os-release

# 3. Clean up package cache so the image stays small
dnf5 clean all
