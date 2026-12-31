#!/bin/bash
set -ouex pipefail

# 1. Ensure core CLI tools are installed (Steam, Gamescope, MangoHud, GameMode are already in Bazzite Deck)
dnf5 install -y fastfetch btop

# 2. Brand as Avinya OS (keep ID=fedora so bootc-image-builder and Flatpak stay compatible)
sed -i 's/^ID=.*/ID=fedora/' /usr/lib/os-release
sed -i 's/^NAME=.*/NAME="Avinya OS"/' /usr/lib/os-release
sed -i 's/^PRETTY_NAME=.*/PRETTY_NAME="Avinya OS (x86_64 Gaming Edition)"/' /usr/lib/os-release
sed -i 's/^DEFAULT_HOSTNAME=.*/DEFAULT_HOSTNAME="avinya"/' /usr/lib/os-release

# 3. Register Avinya OS Wallpaper package for KDE Plasma
mkdir -p /usr/share/wallpapers/Avinya/contents/images
cat <<'EOF' > /usr/share/wallpapers/Avinya/metadata.json
{
  "KPlugin": {
    "Authors": [{ "Name": "Avinya OS" }],
    "Id": "Avinya",
    "License": "CC-BY-SA-4.0",
    "Name": "Avinya OS"
  }
}
EOF

# 4. Default KDE Plasma theme (Breeze Dark) + one-time auto-apply
mkdir -p /etc/xdg /etc/xdg/autostart
cat <<'EOF' > /etc/xdg/kdeglobals
[General]
ColorScheme=BreezeDark

[KDE]
LookAndFeelPackage=org.kde.breezedark.desktop
EOF

cat <<'EOF' > /usr/bin/avinya-apply-theme
#!/bin/bash
MARKER="$HOME/.config/avinya-theme-v1"
if [ ! -f "$MARKER" ] || [ "${1:-}" = "--force" ]; then
    sleep 3
    plasma-apply-lookandfeel -a org.kde.breezedark.desktop || true
    plasma-apply-wallpaperimage /usr/share/wallpapers/Avinya/contents/images/1920x1080.svg || true
    mkdir -p "$HOME/.config"
    touch "$MARKER"
fi
EOF
chmod +x /usr/bin/avinya-apply-theme

cat <<'EOF' > /etc/xdg/autostart/avinya-theme.desktop
[Desktop Entry]
Type=Application
Name=Avinya OS Theme Setup
Exec=/usr/bin/avinya-apply-theme
OnlyShowIn=KDE;
X-KDE-autostart-phase=2
EOF

# 5. Custom Avinya OS fastfetch logo & config
mkdir -p /usr/share/avinya /etc/xdg/fastfetch
cat <<'EOF' > /usr/share/avinya/logo.txt
$1           /\
$1          /  \
$1         / /\ \
$1        / /  \ \
$2       / /    \ \
$2      / /  /\  \ \
$2     / /  /  \  \ \
$2    /____/    \____\
$1       AVINYA  OS
EOF

cat <<'EOF' > /etc/xdg/fastfetch/config.jsonc
{
  "logo": {
    "type": "file",
    "source": "/usr/share/avinya/logo.txt",
    "color": {
      "1": "cyan",
      "2": "magenta"
    }
  },
  "modules": [
    "title",
    "separator",
    "os",
    "host",
    "kernel",
    "uptime",
    "packages",
    "shell",
    "de",
    "wm",
    "cpu",
    "gpu",
    "memory",
    "disk",
    "break",
    "colors"
  ]
}
EOF

# 6. Terminal welcome banner (interactive shells only)
cat <<'EOF' > /etc/profile.d/avinya-welcome.sh
if [[ $- == *i* ]] && [ -z "${AVINYA_BANNER_SHOWN:-}" ]; then
    export AVINYA_BANNER_SHOWN=1
    echo ""
    echo "  Welcome to Avinya OS (x86_64 Gaming Edition)"
    echo "  • Run 'avinya' to see built-in OS commands"
    echo "  • Run 'avinya setup' to install Heroic, Lutris, ProtonUp-Qt & RetroArch"
    echo "  • Run 'avinya gaming' to switch to SteamOS Gaming Mode"
    echo ""
fi
EOF
chmod 644 /etc/profile.d/avinya-welcome.sh

# 7. One-command x86_64 gaming app installer (Flathub)
cat <<'EOF' > /usr/bin/avinya-gaming-setup
#!/bin/bash
set -euo pipefail

echo "==> Enabling Flathub..."
flatpak remote-add --if-not-exists --user flathub https://dl.flathub.org/repo/flathub.flatpakrepo

echo "==> Installing x86_64 gaming launchers & tools..."
APPS=(
    "com.heroicgameslauncher.hgl"
    "net.lutris.Lutris"
    "net.davidotek.pupgui2"
    "org.libretro.RetroArch"
    "org.prismlauncher.PrismLauncher"
    "com.github.tchx84.Flatseal"
)

for app in "${APPS[@]}"; do
    echo "--> Installing $app..."
    flatpak install --user -y flathub "$app" || echo "Skipping $app (unavailable or failed)"
done

echo ""
echo "Done! Heroic, Lutris, ProtonUp-Qt, RetroArch, Prism Launcher, and Flatseal are ready."
EOF
chmod +x /usr/bin/avinya-gaming-setup

# 8. Unified 'avinya' OS Control CLI
cat <<'EOF' > /usr/bin/avinya
#!/bin/bash
set -euo pipefail

case "${1:-help}" in
    update)
        echo "==> Checking for Avinya OS updates..."
        sudo bootc upgrade
        echo "Done! Reboot to apply if a new image was downloaded."
        ;;
    rollback)
        echo "==> Rolling back to previous Avinya OS version..."
        sudo bootc rollback
        echo "Done! Reboot to switch back."
        ;;
    status)
        sudo bootc status
        ;;
    setup)
        exec /usr/bin/avinya-gaming-setup
        ;;
    gaming)
        if command -v steamos-session-select >/dev/null 2>&1; then
            exec steamos-session-select gamescope
        else
            echo "Click 'Return to Gaming Mode' on your desktop or select Gamescope at login."
        fi
        ;;
    theme)
        exec /usr/bin/avinya-apply-theme --force
        ;;
    *)
        echo "Avinya OS Control Tool (x86_64)"
        echo ""
        echo "Usage: avinya <command>"
        echo "  update     Pull the latest Avinya OS update over the air"
        echo "  rollback   Roll back to the previous OS version"
        echo "  status     Show booted and rollback OS images"
        echo "  setup      Install Heroic, Lutris, ProtonUp-Qt, RetroArch, Prism & Flatseal"
        echo "  gaming     Switch to SteamOS-style Gamescope Gaming Mode"
        echo "  theme      Re-apply Avinya OS Breeze Dark theme & wallpaper"
        ;;
esac
EOF
chmod +x /usr/bin/avinya

# 9. Clean up dnf5 caches
dnf5 clean all
rm -rf /var/cache/libdnf5 /var/log/dnf5.log /run/dnf /var/lib/dnf/repos
