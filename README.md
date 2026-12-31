# Avinya OS

**Avinya OS** is a cross-platform, immutable (`bootc`) gaming Linux distribution built on Fedora & KDE Plasma, with unified support for both **x86_64** (PCs, laptops, and handhelds) and **ARM64** (Apple Silicon VMs and ARM64 devices).

---

## ✨ Features

- **Cross-Platform Editions:** Dedicated builds for **x86_64** (based on Bazzite Deck) and **ARM64** (based on Fedora Kinoite 45).
- **Atomic & Unbreakable:** OCI image-based updates via `bootc`—update live with `avinya update` and roll back instantly with `avinya rollback`.
- **SteamOS-Style Gaming Mode:** Fullscreen Gamescope session on bare metal, with automatic KWin Wayland fallback inside VMs.
- **Out-of-the-Box x86 Emulation on ARM64:** Pre-configured **FEX-Emu** + Fedora x86_64 rootfs ready on first boot (`avinya x86`).
- **Unified `avinya` CLI:** One simple command for updates, rollbacks, gaming launchers, theme resets, and Gaming Mode.
- **Custom Visual Identity:** Breeze Dark desktop theme, custom vector Avinya wallpaper, and branded `fastfetch` terminal header.

---

## ⬇️ Download Avinya OS v1.0

| Edition | Target Hardware | Direct ISO Download |
| :--- | :--- | :--- |
| **x86_64 Gaming Edition** | Windows PCs, Laptops & Handhelds (Intel/AMD) | [Download x86_64 ISO](https://archive.org/download/avinya-os-v1.0/avinya-os-x86_64-v1.0.iso) |
| **ARM64 Gaming Edition** | Apple Silicon VMs (UTM) & ARM64 Devices | [Download ARM64 ISO](https://archive.org/download/avinya-os-v1.0/avinya-os-arm64-v1.0.iso) |

- **All files, checksums & Torrent:** [Internet Archive — Avinya OS v1.0](https://archive.org/details/avinya-os-v1.0)
- **Flashing to USB:** Use [Balena Etcher](https://etcher.balena.io/), [Rufus](https://rufus.ie/), or [Ventoy](https://www.ventoy.net/).
- **Testing on Apple Silicon Mac:** Boot the ARM64 ISO in [UTM](https://mac.getutm.app/) using **Virtualize → Linux** (enable **Apple Virtualization** or **QEMU + Virtio-GPU**).

---

## 🔄 Rebase from an Existing Fedora Atomic / Bazzite System

Already running Fedora Silverblue, Kinoite, or Bazzite? Switch directly without reinstalling:

**x86_64:**
```bash
sudo bootc switch ghcr.io/diaburosama6699/avinya-os:latest
sudo systemctl reboot
