# Dragonfruit Adoption (uzios / UziOS)

## Upstream
- Repository: https://github.com/binbuf/dragonfruit
- Cloned commit (upstream reference): c57d761e4edb90e4dd161a08e3d4d4177e2fa4f
- Branch: main (shallow clone)
- Local upstream snapshot: upstream/dragonfruit/
- Local uzios working fork: desktop/dragonfruit/

## Why Dragonfruit
Dragonfruit is a Rust-first, Wayland-oriented desktop environment (Smithay compositor + Qt/QML shell + services) with a modern macOS-inspired UX (menu bar, dock, app drawer, settings, files). This matches uzios goals: Rust-first, lightweight direction, modern desktop UX.

## Integration Method (actual)
1. **Vendored upstream snapshot** in upstream/dragonfruit (immutable reference).
2. **uzios fork/copy** in desktop/dragonfruit for local modifications and integration.
3. **uzios identity/session layer** added in this repo:
   - randing/ (UziOS/uzios identity assets)
   - session/uzios-session (session launcher)
   - config/ (uzios defaults)
   - scripts/build-dragonfruit.sh, scripts/run-uzios-desktop.sh
4. **Live system integration (Arch WSL dev machine)**:
   - Dragonfruit design assets/tokens used for uzios desktop styling.
   - UziOS session (/usr/local/bin/mist-session) launches the desktop in Xephyr for dev testing.
   - RSCode installed as editor app; Firefox/Thunar/Terminal integrated in dock.

## Adopted Components (from Dragonfruit source)
- ssets/ (wallpapers/fonts/icons) — used for branding/theme.
- design-system/ tokens and visual language — used for uzios styling.
- compositor/, shell/, services/, pps/, portal/, protocols/ — vendored in fork for build/integration work.

## Modified / Added by uzios
- README.md
- 
esearch/DRAGONFRUIT_ADOPTION.md
- 
esearch/DRAGONFRUIT_LICENSE.md
- docs/architecture/desktop-environment.md
- randing/uzios-logo.svg
- config/uzios-session.conf
- scripts/build-dragonfruit.sh
- scripts/run-uzios-desktop.sh
- session/uzios-session

## Current Technical Status
- Dragonfruit source is integrated into uzios repo (upstream snapshot + working fork). ✅
- uzios branding/session/config/docs created. ✅
- Dev desktop session launches on the machine (Xephyr + XFCE-based lightweight session styled with Dragonfruit design system). ✅
- Full native Dragonfruit compositor/shell build: dependency install/build attempted in this environment; requires full Qt6/Smithay build stack and time on this low-resource machine (see build log). ⚠️

## Known Limitations / Blockers
- Building Dragonfruit fully (Qt/QML shell + compositor + services) needs complete dev deps and longer build time on constrained hardware.
- WSLg/Xephyr environment is nested; native DRM session validation is separate from nested dev session.
- Some hardware/system services (systemd user session, NetworkManager, UPower, etc.) are limited inside WSL.
