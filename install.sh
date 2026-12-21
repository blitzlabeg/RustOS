#!/usr/bin/env bash
set -euo pipefail

# UziOS installer (Arch Linux)
# Installs UziOS as a standalone desktop OS (GUI session), not a nested viewer.

if [[ "${EUID:-$(id -u)}" -ne 0 ]]; then
  echo "Run as root: sudo bash ./install.sh"
  exit 1
fi

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_USER="${SUDO_USER:-${UZIOS_USER:-}}"
if [[ -z "$TARGET_USER" || "$TARGET_USER" == "root" ]]; then
  read -r -p "Target username for UziOS: " TARGET_USER
fi
if ! id "$TARGET_USER" >/dev/null 2>&1; then
  echo "User '$TARGET_USER' does not exist. Create it first."
  exit 1
fi
TARGET_HOME="$(getent passwd "$TARGET_USER" | cut -d: -f6)"

ask() {
  local prompt="$1"
  local ans
  read -r -p "$prompt [y/N]: " ans
  [[ "$ans" =~ ^[Yy]$ ]]
}

info() { printf "\n==> %s\n" "$1"; }

info "Installing base system + standalone GUI (XFCE + LightDM)"
pacman -Syu --noconfirm --needed \
  base-devel git sudo networkmanager gvfs xdg-user-dirs \
  xorg-server xorg-xinit xf86-video-vesa xf86-video-amdgpu xf86-video-intel xf86-video-nouveau \
  lightdm lightdm-gtk-greeter \
  xfce4 xfce4-goodies \
  xfwm4 xfdesktop xfce4-panel xfce4-session xfce4-settings xfce4-terminal thunar \
  plank \
  pipewire pipewire-pulse wireplumber \
  noto-fonts ttf-dejavu

systemctl enable NetworkManager.service
systemctl enable lightdm.service

mkdir -p /usr/share/xsessions
cat > /usr/share/xsessions/uzios.desktop <<'DESK'
[Desktop Entry]
Name=UziOS
Comment=UziOS (FrontDesk XFCE session)
Exec=startxfce4
TryExec=startxfce4
Type=Application
DesktopNames=XFCE;UziOS;
DESK

if [[ -d "$ROOT_DIR/frontdesk/assets/graphics/wallpapers" ]]; then
  mkdir -p /usr/share/backgrounds/uzios
  cp -f "$ROOT_DIR/frontdesk/assets/graphics/wallpapers/"* /usr/share/backgrounds/uzios/ 2>/dev/null || true
fi
if [[ -d "$ROOT_DIR/frontdesk/assets/icons" ]]; then
  mkdir -p /usr/share/icons/uzios
  cp -rf "$ROOT_DIR/frontdesk/assets/icons/"* /usr/share/icons/uzios/ 2>/dev/null || true
fi

install -d -m 755 "$TARGET_HOME/.config/autostart" "$TARGET_HOME/.config/plank/dock1/launchers"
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

mkdir -p "$TARGET_HOME/.config/xfce4/xfconf/xfce-perchannel-xml"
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
          <property name="last-image" type="string" value="/usr/share/backgrounds/uzios/Default.jpg"/>
          <property name="image-style" type="int" value="5"/>
        </property>
      </property>
    </property>
  </property>
</channel>
XML

info "Optional apps (choose what you want)"

if ask "Install fish? (Fast, friendly shell; lightweight alternative to bash/zsh)"; then
  pacman -S --noconfirm --needed fish
  chsh -s /usr/bin/fish "$TARGET_USER" || true
fi

if ask "Install rnote? (Handwritten notes/drawing app; good lightweight note app)"; then
  pacman -S --noconfirm --needed rnote
fi

if ask "Install ouch? (Simple CLI tool to compress/extract archives: zip/tar/zst etc.)"; then
  pacman -S --noconfirm --needed ouch
fi

if ask "Install Servo browser? (Experimental Rust browser; lightweight modern engine)"; then
  pacman -S --noconfirm --needed servo || echo "Servo not available in current repos; skipped."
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
fi

if ask "Install RSCode? (Code editor; VS Code-compatible, used as UziOS default editor). Needs local tarball path or URL."; then
  read -r -p "RSCode tar.gz path or URL (leave empty to skip): " RSCODE_SRC
  if [[ -n "$RSCODE_SRC" ]]; then
    tmp=/tmp/rscode.tar.gz
    if [[ "$RSCODE_SRC" =~ ^https?:// ]]; then
      curl -L "$RSCODE_SRC" -o "$tmp"
    else
      cp "$RSCODE_SRC" "$tmp"
    fi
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
  else
    echo "Skipped RSCode."
  fi
fi

if ask "Install Open Video Downloader? (GUI to download videos/audio from YouTube and many sites)"; then
  pacman -S --noconfirm --needed fuse2 || true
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
fi

if ask "Install Magnitude? (AI browser/automation desktop app)"; then
  tmp=/tmp/magnitude.pkg.tar.zst
  curl -L -o "$tmp" "https://magnitude.dev/api/installer?os=linux&arch=x64&package=pacman"
  pacman -U --noconfirm "$tmp" || echo "Magnitude install failed."
  add_plank_launcher magnitude magnitude-desktop.desktop
fi

if ask "Install ArtCraft Launcher? (Launcher to install/manage ArtCraft creative apps)"; then
  tmp=/tmp/artcraft-launcher.pkg.tar.zst
  curl -L -o "$tmp" "https://github.com/storytold/craft-launcher/releases/download/v0.21.0/artcraft-launcher-0.21.0-linux-x86_64.pkg.tar.zst"
  pacman -U --noconfirm "$tmp" || echo "ArtCraft Launcher install failed."
  add_plank_launcher artcraft-launcher ai.storyteller.artcraft-launcher.desktop
fi

chown -R "$TARGET_USER:$TARGET_USER" "$TARGET_HOME/.config"

info "UziOS install complete."
echo "Reboot and select UziOS/XFCE in LightDM for a full standalone desktop (not nested)."