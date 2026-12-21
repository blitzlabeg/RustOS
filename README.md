# RustOS

<p align="center">
  <img src="docs/screenshot.png" alt="RustOS desktop screenshot" width="900">
</p>

RustOS is a lightweight **Rust-first** Arch kernel desktop.
Goal: a fast, clean, **beautiful GUI for Arch kernel** (Windows-like feel) that can run on weak hardware.

## Why Rust-first
- Prefer Rust apps when possible for better memory safety and good performance.
- Keep the base system light (low RAM/CPU usage, minimal bloat).
- When a Rust option is not practical, we pick a lightweight alternative and keep it replaceable.

## Desktop UI (FrontDesk)
FrontDesk is the RustOS desktop look-and-feel layer.
- Includes only: **backgrounds/wallpapers + dock UI** assets (`frontdesk/`).
- Built on a lightweight XFCE/X11 session for stability and speed.
- No full upstream desktop source is bundled.

## Base apps (auto-installed by `install.sh`)

| App | What it does | Why we chose it | Startup/Weight (typical) | Alternative of (common apps) |
|---|---|---|---|---|
| **RSCode** | Code/text editor (VS Code-compatible). | Default editor for code and text; familiar workflow. | Medium (Electron-based). Usually opens in a few seconds on low-end PCs. | Visual Studio Code / Visual Studio |
| **rnote** | Notes + handwritten drawing (pen/touch friendly). | Fast native note app; replaces heavy notepad-style workflows. | Light/Fast. Usually ~1-2s. (Rust/GTK4) | Microsoft OneNote / Windows Journal |
| **fish** | Interactive shell. | Friendly defaults, autosuggestions, easy for users. | Very light. Starts instantly. | PowerShell / CMD / bash |
| **ouch** | Compress/extract archives (`zip`, `tar`, `zst`, etc.). | Simple one-command archive tool. | Very light CLI. Instant. (Rust) | WinRAR / 7-Zip |
| **Servo** | Web browser (experimental). | Rust browser engine; lightweight/modern direction. | Light-medium; startup depends on build/system. (Rust) | Google Chrome / Microsoft Edge / Firefox |
| **Open Video Downloader** | Download video/audio from many sites (GUI). | Easy GUI downloader. | Medium (AppImage). Usually a few seconds. | Internet Download Manager (IDM) / 4K Video Downloader |
| **ArtCraft Launcher** | Launcher/manager for ArtCraft creative apps. | Easy way to install creative apps on demand (keeps ISO small). | Medium. Usually a few seconds. | Adobe Creative Cloud / Microsoft Store app launchers |

### ArtCraft / Craft apps alternatives (on-demand)
Installed via `ArtCraft Launcher` or `./scripts/install-craft-apps.sh` (not all preinstalled, to keep RustOS light):

| Craft app | Alternative of |
|---|---|
| **PhotoCraft** | Adobe Photoshop |
| **LightCraft** | Adobe Lightroom |
| **VectorCraft** | Adobe Illustrator |
| **FigCraft** | Figma / Adobe XD |
| **FilmCraft** | Adobe Premiere Pro |
| **AniCraft** | Adobe Animate |
| **DeckCraft** | Microsoft PowerPoint |
| **Office-style workflow** | Microsoft Office (Word / Excel / PowerPoint) via DeckCraft + other lightweight tools |

> Startup times are approximate and depend on hardware (CPU/disk/RAM). RustOS prioritizes low idle RAM and fast boot.

## Install (standalone RustOS desktop)
On a real Arch kernel setup/VM (full GUI, not nested):

```bash
sudo bash ./install.sh
```

What the installer does:
- Installs base XFCE + LightDM desktop (standalone OS session)
- Applies FrontDesk wallpaper/dock defaults
- Installs the base apps listed above automatically
- Sets defaults (browser/editor)

## Run (local dev nested session)
For development inside WSL/another Linux session:

```bash
~/RustOS/scripts/run-rustos-desktop.sh
```

## On-demand apps
To keep the system/ISO light, install extra creative apps only when needed:
```bash
./scripts/install-craft-apps.sh
```

## Notes
- Target: Arch kernel based setup (real hardware or VM).
- No personal artifacts should be baked into images/ISOs.
- FrontDesk currently uses only background + dock UI pieces.
