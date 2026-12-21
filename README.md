# RustOS

<p align="center">
  <img src="docs/screenshot.png" alt="RustOS desktop screenshot" width="900">
</p>

RustOS is a lightweight **Rust-first** Arch kernel desktop setup.
Goal: a fast, clean, **beautiful GUI for Arch kernel** (Windows-like feel) that runs on weak hardware.

## Why Rust-first + lightweight
- **Rust-first:** prefer Rust tools for speed, safety, and low memory use.
- **Lightweight-first:** smallest practical apps so it runs on any hardware.
- No bloat, no heavy background services.

## Desktop UI (FrontDesk)
FrontDesk is the RustOS desktop look-and-feel layer.
- Includes only: **backgrounds/wallpapers + dock UI** assets (`frontdesk/`).
- Built on a lightweight XFCE/X11 session for stability and speed.

## Base apps (Rust/lightweight)

| App | What it does | Why | Alternative of (common apps) |
|---|---|---|---|
| **Helix** (Rust) | Modal code/text editor (terminal). | Very fast, no Electron, tiny RAM. | Visual Studio Code / Visual Studio |
| **Alacritty** (Rust) | GPU-accelerated terminal. | Fast, lightweight. | Windows Terminal / CMD |
| **Nushell** (Rust) | Modern shell. | Structured data + fast startup. | PowerShell / bash / fish |
| **rnote** (Rust) | Notes + drawing. | Native, light, smooth. | Microsoft OneNote / Windows Journal |
| **ouch** (Rust) | Compress/extract archives. | One command, instant. | WinRAR / 7-Zip |
| **Servo** (Rust) | Browser engine/browser. | Rust-native browser. | Chrome / Edge / Firefox |
| **ripgrep/fd/bat/eza/zoxide** (Rust) | Fast CLI search/list/navigation tools. | Tiny + instant. | find/grep/ls/cd basics |
| **Thunar + XFCE + Plank** | File manager + desktop + dock. | Lightweight GUI base. | Windows Explorer / taskbar |

> Heavy apps are avoided by default. Startup is near-instant for Rust CLI tools; GUI apps stay lightweight.

## Install (standalone RustOS desktop)
On a real Arch kernel setup/VM (full GUI, not nested):

```bash
sudo bash ./install.sh
```

The installer sets up the standalone desktop and installs the Rust-first lightweight apps automatically.

## Run (local dev nested session)
```bash
~/RustOS/scripts/run-rustos-desktop.sh
```

## Notes
- Target: Arch kernel based setup (real hardware or VM).
- No personal artifacts should be baked into images/ISOs.
- Keep it light: add extra apps only when needed.
