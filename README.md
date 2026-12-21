# UziOS

UziOS is a lightweight **Rust-first** Arch Linux desktop.
Goal: a fast, clean, Windows-like standalone desktop that can run on weak hardware.

## Why Rust-first
- Prefer Rust apps when possible for better memory safety and good performance.
- Keep the base system light (low RAM/CPU usage, minimal bloat).
- When a Rust option is not practical, we pick a lightweight alternative and keep it replaceable.

## Desktop UI (FrontDesk)
FrontDesk is the UziOS desktop look-and-feel layer.
- Includes only: **backgrounds/wallpapers + dock UI** assets (`frontdesk/`).
- Built on a lightweight XFCE/X11 session for stability and speed.
- No full upstream desktop source is bundled.

## Base apps (auto-installed by `install.sh`)

| App | What it does | Why we chose it | Startup/Weight (typical) | Alternatives |
|---|---|---|---|---|
| **RSCode** | Code/text editor (VS Code-compatible). | Default editor for code and text; familiar workflow. | Medium (Electron-based). Usually opens in a few seconds on low-end PCs. | VSCodium, Zed, Helix, Lapce |
| **rnote** | Notes + handwritten drawing (pen/touch friendly). | Fast native note app; replaces heavy notepad-style workflows. | Light/Fast. Usually ~1-2s. (Rust/GTK4) | Xournal++, Obsidian, Joplin |
| **fish** | Interactive shell. | Friendly defaults, autosuggestions, easy for users. | Very light. Starts instantly. | bash, zsh, nushell |
| **ouch** | Compress/extract archives (`zip`, `tar`, `zst`, etc.). | Simple one-command archive tool. | Very light CLI. Instant. (Rust) | 7z/p7zip, file-roller, bsdtar |
| **Servo** | Web browser (experimental). | Rust browser engine; lightweight/modern direction. | Light-medium; startup depends on build/system. (Rust) | Firefox, Chromium, Epiphany |
| **Open Video Downloader** | Download video/audio from many sites (GUI). | Easy GUI downloader. | Medium (AppImage). Usually a few seconds. | yt-dlp (CLI), Parabolic |
| **ArtCraft Launcher** | Launcher/manager for ArtCraft creative apps. | Easy way to install creative apps on demand (keeps ISO small). | Medium. Usually a few seconds. | Manual downloads, Flatpak/GNOME Software |

> Startup times are approximate and depend on hardware (CPU/disk/RAM). UziOS prioritizes low idle RAM and fast boot.

## Install (standalone UziOS desktop)
On a real Arch Linux install/VM (full GUI, not nested):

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
~/UziOS/scripts/run-uzios-desktop.sh
```

## On-demand apps
To keep the system/ISO light, install extra creative apps only when needed:
```bash
./scripts/install-craft-apps.sh
```

## Notes
- Target: Arch Linux (real hardware or VM).
- No personal artifacts should be baked into images/ISOs.
- FrontDesk currently uses only background + dock UI pieces.
