#!/usr/bin/env bash
set -euo pipefail

# RustOS installer (Arch kernel)
# Installs RustOS as a standalone desktop OS (GUI session), not a nested viewer.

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

info "Installing base system + standalone GUI (XFCE + LightDM)"
pacman -Syu --noconfirm --needed \
  base-devel git sudo curl networkmanager gvfs xdg-user-dirs xdg-utils \
  xorg-server xorg-xinit xf86-video-vesa xf86-video-amdgpu xf86-video-intel xf86-video-nouveau \
  lightdm lightdm-gtk-greeter \
  xfce4 xfce4-goodies \
  xfwm4 xfdesktop xfce4-panel xfce4-session xfce4-settings xfce4-terminal thunar thunar-volman \
  plank \
  pipewire pipewire-pulse wireplumber \
  noto-fonts ttf-dejavu fuse2

systemctl enable NetworkManager.service
systemctl enable lightdm.service

mkdir -p /usr/share/xsessions
cat > /usr/share/xsessions/rustos.desktop <<'DESK'
[Desktop Entry]
Name=RustOS
Comment=RustOS (FrontDesk XFCE session)
Exec=startxfce4
TryExec=startxfce4
Type=Application
DesktopNames=XFCE;RustOS;
DESK

if [[ -d "$ROOT_DIR/frontdesk/assets/graphics/wallpapers" ]]; then
  mkdir -p /usr/share/backgrounds/rustos
  cp -f "$ROOT_DIR/frontdesk/assets/graphics/wallpapers/"* /usr/share/backgrounds/rustos/ 2>/dev/null || true
fi
if [[ -d "$ROOT_DIR/frontdesk/assets/icons" ]]; then
  mkdir -p /usr/share/icons/rustos
  cp -rf "$ROOT_DIR/frontdesk/assets/icons/"* /usr/share/icons/rustos/ 2>/dev/null || true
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

cat > "$TARGET_HOME/.config/xfce4/xfconf/xfce-perchannel-xml/xfwm4.xml" <<'XML'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xfwm4" version="1.0">
  <property name="general" type="empty">
    <property name="theme" type="string" value="Default"/>
    <property name="button_layout" type="string" value="HMC|O"/>
  </property>
</channel>
XML
cat > "$TARGET_HOME/.config/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml" <<'XML'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xsettings" version="1.0">
  <property name="Net" type="empty">
    <property name="ThemeName" type="string" value="Adwaita-dark"/>
    <property name="IconThemeName" type="string" value="Adwaita"/>
  </property>
  <property name="Gtk" type="empty">
    <property name="DecorationLayout" type="string" value="minimize,maximize,close:menu"/>
  </property>
</channel>
XML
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

info "Installing RustOS apps"

info "fish (shell)"
pacman -S --noconfirm --needed fish
chsh -s /usr/bin/fish "$TARGET_USER" || true

info "rnote (notes/drawing)"
pacman -S --noconfirm --needed rnote

info "ouch (archive extract/compress)"
pacman -S --noconfirm --needed ouch

info "Servo browser"
pacman -S --noconfirm --needed servo || echo "Servo package not available now; skipped."
cat > /usr/share/applications/servo-x11.desktop <<'DESK'
[Desktop Entry]
Name=Servo
Exec=env WAYLAND_DISPLAY= /usr/bin/servoshell %u
Icon=web-browser
Terminal=false
Type=Application
Categories=Network;WebBrowser;
DESK
add_plank_launcher servo servo-x11.desktop

info "RSCode (default code/text editor)"
RSCODE_URL="https://github.com/rokartur/rscode/releases/download/v1.151.0.5/RSCode-1.151.0.5-linux-x64.tar.gz"
tmp=/tmp/rscode.tar.gz
curl -L "$RSCODE_URL" -o "$tmp"
rm -rf /opt/rscode && mkdir -p /opt/rscode
tar -xzf "$tmp" -C /opt/rscode --strip-components=1
ln -sf /opt/rscode/bin/rscode /usr/local/bin/rscode 2>/dev/null || true
ln -sf /opt/rscode/bin/code /usr/local/bin/code 2>/dev/null || true
cat > /usr/share/applications/rscode.desktop <<'DESK'
[Desktop Entry]
Name=RSCode
Exec=env WAYLAND_DISPLAY= /usr/local/bin/rscode --no-sandbox %F
Icon=code
Terminal=false
Type=Application
Categories=Development;TextEditor;
DESK
add_plank_launcher rscode rscode.desktop

info "Open Video Downloader"
mkdir -p /opt/open-video-downloader
curl -L -o /opt/open-video-downloader/Open.Video.Downloader.AppImage "https://github.com/jely2002/youtube-dl-gui/releases/download/app-v3.2.1/Open.Video.Downloader_3.2.1_amd64.AppImage"
chmod +x /opt/open-video-downloader/Open.Video.Downloader.AppImage
cat > /usr/share/applications/open-video-downloader.desktop <<'DESK'
[Desktop Entry]
Name=Open Video Downloader
Exec=/opt/open-video-downloader/Open.Video.Downloader.AppImage %U
Icon=folder-download
Terminal=false
Type=Application
Categories=Network;AudioVideo;Utility;
DESK
add_plank_launcher open-video-downloader open-video-downloader.desktop

info "Magnitude"
tmp=/tmp/magnitude.pkg.tar.zst
curl -L -o "$tmp" "https://magnitude.dev/api/installer?os=linux&arch=x64&package=pacman"
pacman -U --noconfirm "$tmp" || echo "Magnitude install failed."
add_plank_launcher magnitude magnitude-desktop.desktop

info "ArtCraft Launcher"
tmp=/tmp/artcraft-launcher.pkg.tar.zst
curl -L -o "$tmp" "https://github.com/storytold/craft-launcher/releases/download/v0.21.0/artcraft-launcher-0.21.0-linux-x86_64.pkg.tar.zst"
pacman -U --noconfirm "$tmp" || echo "ArtCraft Launcher install failed."
add_plank_launcher artcraft-launcher ai.storyteller.artcraft-launcher.desktop

# default apps
mkdir -p "$TARGET_HOME/.config"
cat > "$TARGET_HOME/.config/mimeapps.list" <<'MIME'
[Default Applications]
inode/directory=thunar.desktop
text/html=servo-x11.desktop
x-scheme-handler/http=servo-x11.desktop
x-scheme-handler/https=servo-x11.desktop
text/plain=rscode.desktop
text/x-shellscript=rscode.desktop
application/json=rscode.desktop
text/markdown=rscode.desktop
MIME

chown -R "$TARGET_USER:$TARGET_USER" "$TARGET_HOME/.config"

info "RustOS install complete."
echo "Reboot and select RustOS/XFCE in LightDM for a full standalone desktop (not nested)."