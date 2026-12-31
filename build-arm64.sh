#!/bin/bash
set -ouex pipefail

# 1. Install core gaming, x86_64 emulation & VM clipboard packages (native ARM64)
dnf5 install -y \
    fastfetch \
    btop \
    gamescope \
    gamemode \
    mangohud \
    fex-emu \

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

# 5. Register Avinya OS Wallpaper package for KDE Plasma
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

# 6. Default KDE Plasma theme (Breeze Dark) + one-time auto-apply for existing users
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

# 7. Custom Avinya OS fastfetch logo & config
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

# 8. Terminal welcome banner (interactive shells only)
cat <<'EOF' > /etc/profile.d/avinya-welcome.sh
if [[ $- == *i* ]] && [ -z "${AVINYA_BANNER_SHOWN:-}" ]; then
    export AVINYA_BANNER_SHOWN=1
    echo ""
    echo "  Welcome to Avinya OS (ARM64 Gaming Edition)"
    echo "  • Run 'avinya' to see built-in OS commands"
    echo "  • Run 'avinya gaming' to enter Gaming Mode"
    echo "  • Run 'avinya x86' to enter an x86_64 shell via FEX-Emu"
    echo ""
fi
EOF
chmod 644 /etc/profile.d/avinya-welcome.sh

# 9. One-command ARM64 gaming app installer (Flathub)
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

# 10. SteamOS-style Gaming Mode (Gamescope on bare metal, KWin Wayland from VM login screen)
cat <<'EOF' > /usr/bin/avinya-gaming-app
#!/bin/bash
if flatpak info org.libretro.RetroArch >/dev/null 2>&1; then
    exec flatpak run org.libretro.RetroArch --fullscreen
else
    exec /usr/bin/konsole -e bash -c "echo 'RetroArch is not installed yet — running avinya setup...'; /usr/bin/avinya-gaming-setup; echo ''; read -p 'Press Enter to close...'"
fi
EOF
chmod +x /usr/bin/avinya-gaming-app

cat <<'EOF' > /usr/bin/avinya-gaming-session
#!/bin/bash
set -u

# 1. Bare-metal hardware: use Gamescope as the fullscreen gaming compositor
if ! systemd-detect-virt --quiet && command -v gamescope >/dev/null 2>&1; then
    exec gamescope -W 1920 -H 1080 -f -- /usr/bin/avinya-gaming-app
fi

# 2. VM login screen (no Wayland compositor yet): spin up minimal KWin Wayland and exit when app closes
if [ -z "${WAYLAND_DISPLAY:-}" ] && command -v kwin_wayland >/dev/null 2>&1; then
    exec kwin_wayland --drm --xwayland --exit-with-session=/usr/bin/avinya-gaming-app
fi

# 3. Already inside KDE Plasma: launch fullscreen directly
exec /usr/bin/avinya-gaming-app
EOF
chmod +x /usr/bin/avinya-gaming-session

mkdir -p /usr/share/wayland-sessions /usr/share/applications
cat <<'EOF' > /usr/share/wayland-sessions/avinya-gaming.desktop
[Desktop Entry]
Name=Avinya Gaming Mode (Gamescope)
Comment=Launch Avinya OS fullscreen gaming session
Exec=/usr/bin/avinya-gaming-session
Type=Application
DesktopNames=gamescope
EOF

cat <<'EOF' > /usr/share/applications/avinya-gaming-mode.desktop
[Desktop Entry]
Name=Avinya Gaming Mode
Comment=Launch fullscreen Gaming Mode
Exec=/usr/bin/avinya-gaming-session
Icon=applications-games
Terminal=false
Type=Application
Categories=Game;
EOF

# 11. Unified 'avinya' OS Control CLI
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
        exec /usr/bin/avinya-gaming-session
        ;;
    theme)
        exec /usr/bin/avinya-apply-theme --force
        ;;
    x86)
        shift || true
        if [ $# -eq 0 ]; then
            exec FEXBash
        else
            exec FEXBash -c "$*"
        fi
        ;;
    *)
        echo "Avinya OS Control Tool"
        echo ""
        echo "Usage: avinya <command>"
        echo "  update     Pull the latest Avinya OS update over the air"
        echo "  rollback   Roll back to the previous OS version"
        echo "  status     Show booted and rollback OS images"
        echo "  setup      Install Flathub gaming apps (RetroArch, PPSSPP, Prism, Flatseal)"
        echo "  gaming     Launch Avinya Gaming Mode (Gamescope with VM fallback)"
        echo "  theme      Re-apply Avinya OS Breeze Dark theme & wallpaper"
        echo "  x86 [cmd]  Run an x86_64 shell or command via FEX-Emu"
        ;;
esac
EOF
chmod +x /usr/bin/avinya

# 12. Clean up dnf5 caches so bootc container lint stays clean
dnf5 clean all
rm -rf /var/cache/libdnf5 /var/log/dnf5.log /run/dnf /var/lib/dnf/repos
