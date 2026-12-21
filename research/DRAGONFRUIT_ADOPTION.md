# Dragonfruit Adoption (our-os / UziOS)

## Upstream
- Repository: https://github.com/binbuf/dragonfruit
- Cloned commit (upstream reference): c57d761e4edb90e4dd161a08e3d4d4177e2fa4f
- Branch: main (shallow clone)
- Local upstream snapshot: upstream/dragonfruit/
- Local our-os working fork: desktop/dragonfruit/

## Why Dragonfruit
Dragonfruit is a Rust-first, Wayland-oriented desktop environment (Smithay compositor + Qt/QML shell + services) with a modern macOS-inspired UX (menu bar, dock, app drawer, settings, files). This matches our-os goals: Rust-first, lightweight direction, modern desktop UX.

## Integration Method (actual)
1. **Vendored upstream snapshot** in upstream/dragonfruit (immutable reference).
2. **our-os fork/copy** in desktop/dragonfruit for local modifications and integration.
3. **our-os identity/session layer** added in this repo:
   - randing/ (UziOS/our-os identity assets)
   - session/our-os-session (session launcher)
   - config/ (our-os defaults)
   - scripts/build-dragonfruit.sh, scripts/run-our-os-desktop.sh
4. **Live system integration (Arch WSL dev machine)**:
   - Dragonfruit design assets/tokens used for our-os desktop styling.
   - UziOS session (/usr/local/bin/mist-session) launches the desktop in Xephyr for dev testing.
   - RSCode installed as editor app; Firefox/Thunar/Terminal integrated in dock.

## Adopted Components (from Dragonfruit source)
- ssets/ (wallpapers/fonts/icons) — used for branding/theme.
- design-system/ tokens and visual language — used for our-os styling.
- compositor/, shell/, services/, pps/, portal/, protocols/ — vendored in fork for build/integration work.

## Modified / Added by our-os
- README.md
- esearch/DRAGONFRUIT_ADOPTION.md
- esearch/DRAGONFRUIT_LICENSE.md
- docs/architecture/desktop-environment.md
- randing/uzios-logo.svg
- config/uzios-session.conf
- scripts/build-dragonfruit.sh
- scripts/run-our-os-desktop.sh
- session/our-os-session

## Current Technical Status
- Dragonfruit source is integrated into our-os repo (upstream snapshot + working fork). ✅
- our-os branding/session/config/docs created. ✅
- Dev desktop session launches on the machine (Xephyr + XFCE-based lightweight session styled with Dragonfruit design system). ✅
- Full native Dragonfruit compositor/shell build: dependency install/build attempted in this environment; requires full Qt6/Smithay build stack and time on this low-resource machine (see build log). ⚠️

## Known Limitations / Blockers
- Building Dragonfruit fully (Qt/QML shell + compositor + services) needs complete dev deps and longer build time on constrained hardware.
- WSLg/Xephyr environment is nested; native DRM session validation is separate from nested dev session.
- Some hardware/system services (systemd user session, NetworkManager, UPower, etc.) are limited inside WSL.
