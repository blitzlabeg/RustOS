# UziOS

UziOS is a lightweight, Rust-first Arch Linux desktop.

## Desktop UI (FrontDesk)
Assets/UI pieces live in `frontdesk/` (backgrounds + dock UI only).
FrontDesk is the UziOS desktop look-and-feel layer.
For now we only reuse/adapt **background + dock UI** styling (wallpaper + dock look) for a fast XFCE/X11 session.
We do **not** ship the full upstream Dragonfruit project source in this repo.

## Base apps
- RSCode (default code/text editor)
- rnote (default notes app)
- fish
- ouch
- Servo (browser)
- Open Video Downloader
- ArtCraft Launcher

## Install (standalone UziOS desktop)
On a real Arch Linux install/VM (full GUI, not nested):
```bash
sudo bash ./install.sh
```
The installer asks Y/N for optional apps and shows what each app does.

## Run (local dev nested session)
```bash
~/UziOS/scripts/run-uzios-desktop.sh
```

## Notes
- Keep the image light: install extra apps on-demand (see `scripts/install-craft-apps.sh`).
- No personal artifacts should be baked into images/ISOs.
