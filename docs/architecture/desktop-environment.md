# uzios Desktop Environment Architecture

## Foundation
uzios adopts **Dragonfruit** as the desktop environment foundation.
- Upstream: https://github.com/binbuf/dragonfruit
- Commit: `fc57d761e4edb90e4dd161a08e3d4d4177e2fa4f`

## Components (vendored fork)
Located in `desktop/dragonfruit/`:
- `compositor/` (Smithay-based Wayland compositor, Rust)
- `shell/` (Qt/QML desktop shell UI)
- `services/` (session/services)
- `apps/` (first-party apps: files/settings etc.)
- `portal/` (XDG portals integration)
- `design-system/` (tokens, QML components, assets)
- `assets/` (icons/fonts/wallpapers/cursors)

## uzios Integration Layer
- `branding/` uzios/UziOS branding assets
- `config/uzios-session.conf` session defaults
- `session/uzios-session` uzios desktop session entrypoint (dev/nested)
- `scripts/build-dragonfruit.sh` build helper
- `scripts/run-uzios-desktop.sh` run helper

## Dev Runtime (current machine)
- Host: Windows + WSL (Arch), WSLg/X11 available.
- Nested dev session: Xephyr display `:1` launched by `session/uzios-session` / `/usr/local/bin/mist-session`.
- Current visible desktop session: XFCE-based lightweight session styled with Dragonfruit design system (Inter font, Dragonfruit Midnight wallpaper, dark glass panel, bottom transparent dock, UziOS branding) for immediate usable desktop while full Dragonfruit compositor build is prepared.

## Build / Run (actual)
- Build helper: `scripts/build-dragonfruit.sh`
- Run helper: `scripts/run-uzios-desktop.sh`

## Known Limitations
- Full Dragonfruit native stack build is heavy on this machine and may require additional Qt6 dev packages.
- WSL is not a full native DRM boot environment; nested session is used for dev validation.
- systemd user session/logind/polkit are limited in this WSL environment.
