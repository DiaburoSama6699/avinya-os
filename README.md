# Avinya OS

[https://img.shields.io/badge/Arch-x86__64%20%7C%20ARM64-00e5ff?style=for-the-badge]
[https://img.shields.io/badge/Base-Fedora%20bootc-51a2da?style=for-the-badge]
[https://img.shields.io/badge/Desktop-KDE%20Plasma%20%2B%20Gamescope-ff2e97?style=for-the-badge]

**Avinya OS** is a cross-platform, immutable (`bootc`) gaming Linux distribution built on Fedora & KDE Plasma, with first-class support for both **x86_64** (PCs, laptops, and handhelds) and **ARM64** (Apple Silicon Macs via UTM and generic ARM64 devices).

---

## ⬇️ Download Avinya OS v1.0.0

| Edition | Architecture | Fast Download (GitHub Releases) | Single-File ISO & Torrent (Mirror) |
| :--- | :--- | :--- | :--- |
| **Avinya OS x86_64** | `x86_64` (PCs, Laptops & Handhelds) | [Download x86_64 Parts (Fast)](https://github.com/DiaburoSama6699/avinya-os/releases/tag/v1.0.0) | [Internet Archive Mirror](https://archive.org/download/avinya-os-v1.0/avinya-os-x86_64-v1.0.iso) |
| **Avinya OS ARM64** | `arm64` (Apple Silicon UTM & ARM64) | [Download ARM64 Parts (Fast)](https://github.com/DiaburoSama6699/avinya-os/releases/tag/v1.0.0) | [Internet Archive Mirror](https://archive.org/download/avinya-os-v1.0/avinya-os-arm64-v1.0.iso) |

- **Extracting Fast GitHub Release downloads:** Download all `.7z.001`, `.7z.002`, `.7z.003` parts for your edition into the same folder, then extract **`.7z.001`** using [7-Zip](https://www.7-zip.org/) (Windows), [Keka](https://www.keka.io/) / [The Unarchiver](https://theunarchiver.com/) (macOS), or `7z x *.7z.001` (Linux) to get the single `.iso`.
- **Full Archive Page (Checksums & Torrent):** [Internet Archive — Avinya OS v1.0](https://archive.org/details/avinya-os-v1.0)

---

## 🖥️ Editions Overview (x86_64 & ARM64)

| Feature | x86_64 Edition | ARM64 Edition |
| :--- | :--- | :--- |
| **Base Image** | Universal Blue Bazzite Deck (Fedora Atomic) | Fedora Kinoite 45 (`aarch64`) |
| **Desktop** | KDE Plasma (Breeze Dark + Avinya Theme) | KDE Plasma (Breeze Dark + Avinya Theme) |
| **Gaming Mode** | Fullscreen Gamescope (`steamos-session-select`) | Gamescope on bare metal / KWin Wayland fallback in VMs |
| **x86 Apps & Games** | Native (`Steam`, `Proton`, `Heroic`, `Lutris`) | Built-in **FEX-Emu** + Fedora x86_64 rootfs (`avinya x86`) |
| **Updates & Rollback** | Atomic OTA via `avinya update` / `avinya rollback` | Atomic OTA via `avinya update` / `avinya rollback` |
| **Container Image** | `ghcr.io/diaburosama6699/avinya-os:latest` | `ghcr.io/diaburosama6699/avinya-os:arm64` |

---

## 🚀 How to Install

### Option A: x86_64 PC, Laptop, or Handheld
1. Download **`avinya-os-x86_64-v1.0.iso`** (from GitHub Releases or the Internet Archive mirror above).
2. Flash it to a USB drive (8 GB+) using [Balena Etcher](https://etcher.balena.io/), [Rufus](https://rufus.ie/), or [Ventoy](https://www.ventoy.net/).
3. Boot from USB and follow the Anaconda installer.
4. After first boot, open Konsole and run `avinya setup` to install gaming launchers and tools.

### Option B: ARM64 on Apple Silicon Mac (UTM) or ARM64 Hardware
1. Download **`avinya-os-arm64-v1.0.iso`** (from GitHub Releases or the Internet Archive mirror above).
2. **In [UTM](https://mac.getutm.app/):**
   - Click **Create a New Virtual Machine → Virtualize → Linux**.
   - Select **`avinya-os-arm64-v1.0.iso`** as the Boot ISO Image.
   - Allocate at least **4–6 GB RAM** and **30 GB+ disk** (enable **Virtio-GPU** for 3D acceleration; `spice-vdagent` clipboard sharing works out of the box).
   - Boot, complete the installer, eject the ISO, and reboot into KDE Plasma.
3. **On ARM64 bare-metal devices:** Flash `avinya-os-arm64-v1.0.iso` to a USB drive with Balena Etcher and boot via UEFI.
4. After first boot, run `avinya x86` to test x86_64 emulation via FEX-Emu or `avinya setup` to install ARM64-native Flatpaks.

---

## 🔄 Rebase from an Existing Fedora Atomic / Bazzite System

Already running Fedora Silverblue, Kinoite, or Bazzite? Switch directly without reinstalling:

**x86_64:**
```bash
sudo bootc switch ghcr.io/diaburosama6699/avinya-os:latest
sudo systemctl reboot

**ARM64:**
```bash
sudo bootc switch ghcr.io/diaburosama6699/avinya-os:arm64
sudo systemctl reboot
