#!/usr/bin/env bash
set -euo pipefail

# RustOS installer (Arch kernel)
# Standalone desktop setup (GUI session), not nested viewer.
# Rust-first, lightweight-first.

if [[ "${EUID:-$(id -u)}" -ne 0 ]]; then
  echo "Run as root: sudo bash ./install.sh"
  exit 1
fi

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_USER="${SUDO_USER:-${RUSTOS_USER:-}}"
if [[ -z "$TARGET_USER" || "$TARGET_USER" == "root" ]]; then
  read -r -p "Target username for RustOS: " TARGET_USER
fi
if ! id "$TARGET_USER" >/dev/null 2>&1; then
  echo "User '$TARGET_USER' does not exist. Create it first."
  exit 1
fi
TARGET_HOME="$(getent passwd "$TARGET_USER" | cut -d: -f6)"

info() { printf "\n==> %s\n" "$1"; }

info "Installing base GUI (XFCE + LightDM) - lightweight"
pacman -Syu --noconfirm --needed \
  base-devel git sudo curl networkmanager gvfs xdg-user-dirs xdg-utils \
  xorg-server xorg-xinit xf86-video-vesa xf86-video-amdgpu xf86-video-intel xf86-video-nouveau \
  lightdm lightdm-gtk-greeter \
  xfce4 xfce4-goodies \
  xfwm4 xfdesktop xfce4-panel xfce4-session xfce4-settings xfce4-terminal thunar thunar-volman \
  plank pipewire pipewire-pulse wireplumber \
  noto-fonts ttf-dejavu

systemctl enable NetworkManager.service
systemctl enable lightdm.service

mkdir -p /usr/share/xsessions
cat > /usr/share/xsessions/rustos.desktop <<'DESK'
[Desktop Entry]
Name=RustOS
Comment=RustOS (FrontDesk lightweight GUI)
Exec=startxfce4
TryExec=startxfce4
Type=Application
DesktopNames=XFCE;RustOS;
DESK

if [[ -d "$ROOT_DIR/frontdesk/assets/graphics/wallpapers" ]]; then
  mkdir -p /usr/share/backgrounds/rustos
  cp -f "$ROOT_DIR/frontdesk/assets/graphics/wallpapers/"* /usr/share/backgrounds/rustos/ 2>/dev/null || true
fi

install -d -m 755 "$TARGET_HOME/.config/autostart" "$TARGET_HOME/.config/plank/dock1/launchers" "$TARGET_HOME/.config/xfce4/xfconf/xfce-perchannel-xml"
cat > "$TARGET_HOME/.config/autostart/plank.desktop" <<'AUTO'
[Desktop Entry]
Type=Application
Name=Plank
Exec=plank
X-XFCE-Autostart-Override=true
OnlyShowIn=XFCE;
AUTO

add_plank_launcher() {
  local name="$1" desktop="$2"
  cat > "$TARGET_HOME/.config/plank/dock1/launchers/${name}.dockitem" <<DOCK
[PlankDockItemPreferences]
Launcher=file:///usr/share/applications/${desktop}
DOCK
}

cat > "$TARGET_HOME/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-desktop.xml" <<'XML'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xfce4-desktop" version="1.0">
  <property name="backdrop" type="empty">
    <property name="screen0" type="empty">
      <property name="monitor0" type="empty">
        <property name="workspace0" type="empty">
          <property name="last-image" type="string" value="/usr/share/backgrounds/rustos/Default.jpg"/>
          <property name="image-style" type="int" value="5"/>
        </property>
      </property>
    </property>
  </property>
</channel>
XML

info "Installing Rust-first lightweight apps"
pacman -S --noconfirm --needed \
  helix alacritty nushell ouch rnote bat eza fd ripgrep zoxide starship \
  firefox

# Servo (Rust browser) when available
pacman -S --noconfirm --needed servo 2>/dev/null || echo "Servo not available now; skipped."
# X11 session fix (avoid Wayland crash on nested/X11 sessions)
for f in /usr/share/applications/org.servo.Servo.desktop /usr/share/applications/servo*.desktop; do
  [ -f "$f" ] && sed -i 's|^Exec=servoshell|Exec=env WAYLAND_DISPLAY= /usr/bin/servoshell|g; s|^Exec=/usr/sbin/servoshell|Exec=env WAYLAND_DISPLAY= /usr/sbin/servoshell|g' "$f" || true
done

# Default shell -> nushell (Rust)
chsh -s /usr/bin/nu "$TARGET_USER" || true

mkdir -p "$TARGET_HOME/.config"
cat > "$TARGET_HOME/.config/mimeapps.list" <<'MIME'
[Default Applications]
inode/directory=thunar.desktop
text/plain=Helix.desktop
text/x-shellscript=Helix.desktop
application/json=Helix.desktop
text/markdown=Helix.desktop
text/html=firefox.desktop
x-scheme-handler/http=firefox.desktop
x-scheme-handler/https=firefox.desktop
MIME

add_plank_launcher thunar thunar.desktop
add_plank_launcher terminal Alacritty.desktop
add_plank_launcher editor Helix.desktop
add_plank_launcher browser firefox.desktop
add_plank_launcher notes com.github.flxzt.rnote.desktop

chown -R "$TARGET_USER:$TARGET_USER" "$TARGET_HOME/.config"

info "RustOS install complete."
echo "Reboot and select RustOS/XFCE in LightDM for a full standalone desktop (not nested)."
