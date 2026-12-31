<p align="center">
  <img src="assets/avinya_wallpaper.svg" alt="Avinya OS" width="100%" />
</p>

# Avinya OS

**Avinya OS** is an atomic, image-based (`bootc`) cross-platform gaming Linux distribution built with KDE Plasma, SteamOS-style Gaming Mode, and live over-the-air updates — supporting both **`x86_64`** (PCs, laptops, handhelds) and **`arm64`** (Apple Silicon VMs & ARM64 devices).

## Editions

| Feature | `x86_64` Gaming Edition | `arm64` Gaming Edition |
| :--- | :--- | :--- |
| **OCI Image** | `ghcr.io/diaburosama6699/avinya-os:latest` | `ghcr.io/diaburosama6699/avinya-os:arm64` |
| **Base** | Universal Blue Bazzite Deck (`stable`) | Fedora Kinoite 45 (`aarch64`) |
| **Desktop** | KDE Plasma (Breeze Dark + Avinya theme) | KDE Plasma (Breeze Dark + Avinya theme) |
| **Gaming Mode** | Native SteamOS Gamescope Session | Gamescope (bare metal) / KWin Wayland (VM) |
| **x86_64 Support** | Native | Built-in **FEX-Emu** (`x86_64` out of the box) |
| **`avinya setup`** | Heroic, Lutris, ProtonUp-Qt, RetroArch, Prism, Flatseal | RetroArch, PPSSPP, Prism Launcher, Flatseal |

## Key Features

- **Atomic OTA Updates & Instant Rollbacks**: Powered by `bootc` — update directly from GitHub Container Registry without reinstalling, and roll back cleanly if needed.
- **Unified `avinya` CLI**: Manage updates, rollbacks, Gaming Mode, theming, gaming apps, and FEX-Emu from one command.
- **Out-of-the-Box FEX-Emu (ARM64)**: Pre-configured Fedora x86_64 RootFS with QEMU binfmt conflicts removed so `x86_64` Linux binaries run immediately.
- **Custom Visual Identity**: Vector SVG Avinya OS wallpaper, Breeze Dark KDE defaults, custom cyan/magenta `fastfetch` logo, and interactive terminal welcome banner.

## Built-in `avinya` Commands

| Command | Action |
| :--- | :--- |
| `avinya update` | Pull the latest Avinya OS image over the air (`sudo bootc upgrade`) |
| `avinya rollback` | Roll back to the previous OS deployment (`sudo bootc rollback`) |
| `avinya status` | Show current booted and rollback OS images |
| `avinya setup` | Enable Flathub and install edition-matched gaming apps |
| `avinya gaming` | Launch Gaming Mode |
| `avinya theme` | Re-apply Avinya OS Breeze Dark theme & wallpaper |
| `avinya x86 [cmd]` | *(ARM64)* Open an `x86_64` shell or run a command via FEX-Emu |

## Installation

### 1. Rebase an Existing Fedora Atomic / Bazzite System
```bash
# For x86_64 PCs & handhelds
sudo bootc switch ghcr.io/diaburosama6699/avinya-os:latest

# For ARM64 devices
sudo bootc switch ghcr.io/diaburosama6699/avinya-os:arm64
```
Reboot after switching.

### 2. Fresh Install (`x86_64` ISO)
Download the `install.iso` artifact from the **Build Avinya OS ISO (x86_64)** workflow in the **Actions** tab and flash it to a USB drive.

### 3. Native Apple Silicon VM (UTM on macOS)
1. Download `avinya-os-arm64-qcow2` from the **Build Avinya OS (ARM64 + QCOW2)** workflow in the **Actions** tab and unzip `disk.qcow2`.
2. In **UTM**, click **+** → **Virtualize** → **Other** → **Boot Device: Drive Image** → select `disk.qcow2` (keep **UEFI Boot** checked; recommended 8 GB RAM, 4 CPU cores).
3. Default VM login: username `avinya`, password `avinya`.

## Building & Workflows

- **`.github/workflows/build.yml`** — Builds & pushes `x86_64` image (`:latest`).
- **`.github/workflows/build-iso.yml`** — Builds bootable `x86_64` installer ISO.
- **`.github/workflows/build-arm64-image.yml`** — Fast (~3–5 min) `arm64` image-only build & push (`:arm64`) for live `avinya update` testing.
- **`.github/workflows/build-arm64.yml`** — Full `arm64` image + bootable `.qcow2` disk image build.
