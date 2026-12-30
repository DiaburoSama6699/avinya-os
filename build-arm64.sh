#!/bin/bash
set -ouex pipefail

# 1. Install core gaming & x86_64 emulation packages (native ARM64)
dnf5 install -y \
    fastfetch \
    btop \
    gamescope \
    gamemode \
    mangohud \
    fex-emu

# 2. Fix FEX-Emu: remove QEMU x86 static handlers so FEX owns x86/x86_64 binfmt_misc
dnf5 remove -y qemu-user-static-x86 || true
rm -f /usr/lib/binfmt.d/qemu-x86_64*.conf \
      /usr/lib/binfmt.d/qemu-i386*.conf \
      /usr/lib/binfmt.d/qemu-i486*.conf

# 3. Pre-configure FEX-Emu globally to use the bundled Fedora x86_64 RootFS
mkdir -p /usr/share/fex-emu
cat <<'EOF' > /usr/share/fex-emu/Config.json
{
  "Config": {
    "RootFS": "/usr/share/fex-emu/RootFS/default.erofs"
  }
}
EOF

# 4. Brand as Avinya OS (keep ID=fedora so Flatpak and system tools stay compatible)
sed -i 's/^NAME=.*/NAME="Avinya OS"/' /usr/lib/os-release
sed -i 's/^PRETTY_NAME=.*/PRETTY_NAME="Avinya OS (ARM64 Gaming Edition)"/' /usr/lib/os-release
sed -i 's/^DEFAULT_HOSTNAME=.*/DEFAULT_HOSTNAME="avinya"/' /usr/lib/os-release

# 5. Default KDE Plasma theme: Breeze Dark
mkdir -p /etc/xdg
cat <<'EOF' > /etc/xdg/kdeglobals
[General]
ColorScheme=BreezeDark

[KDE]
LookAndFeelPackage=org.kde.breezedark.desktop
EOF

# 6. Terminal welcome banner (interactive shells only)
cat <<'EOF' > /etc/profile.d/avinya-welcome.sh
if [[ $- == *i* ]] && [ -z "${AVINYA_BANNER_SHOWN:-}" ]; then
    export AVINYA_BANNER_SHOWN=1
    echo ""
    echo "  Welcome to Avinya OS (ARM64 Gaming Edition)"
    echo "  • Run 'avinya-gaming-setup' to install Flathub gaming apps"
    echo "  • Run 'FEXBash' to enter an x86_64 shell via FEX-Emu"
    echo "  • Run 'sudo bootc upgrade' to pull the latest OS update"
    echo ""
fi
EOF
chmod 644 /etc/profile.d/avinya-welcome.sh

# 7. One-command ARM64 gaming app installer (Flathub)
cat <<'EOF' > /usr/bin/avinya-gaming-setup
#!/bin/bash
set -euo pipefail

echo "==> Enabling Flathub..."
flatpak remote-add --if-not-exists --user flathub https://dl.flathub.org/repo/flathub.flatpakrepo

echo "==> Installing ARM64-native gaming & utility Flatpaks..."
APPS=(
    "org.libretro.RetroArch"
    "org.ppsspp.PPSSPP"
    "org.prismlauncher.PrismLauncher"
    "com.github.tchx84.Flatseal"
)

for app in "${APPS[@]}"; do
    echo "--> Installing $app..."
    flatpak install --user -y flathub "$app" || echo "Skipping $app (unavailable or failed)"
done

echo ""
echo "Done! Your ARM64 gaming apps are ready in the KDE Application Launcher."
echo "Note: x86_64-only stores (like Steam and Heroic) are not available as ARM64 Flatpaks"
echo "and run through FEX-Emu instead."
EOF
chmod +x /usr/bin/avinya-gaming-setup

# 8. Clean up dnf5 caches so bootc container lint stays clean
dnf5 clean all
rm -rf /var/cache/libdnf5 /var/log/dnf5.log /run/dnf /var/lib/dnf/repos
