#!/usr/bin/env bash
set -euo pipefail

# RustOS optional Craft apps installer (ArtCraft/storytold).
# Downloads selected apps on-demand so the ISO stays small.
# Usage:
#   install-craft-apps.sh                # interactive list
#   install-craft-apps.sh photocraft deckcraft

APPS_DEFAULT=(photocraft lightcraft deckcraft vectorcraft figcraft cadcraft filmcraft loopcraft anicraft)
INSTALL_DIR="${RUSTOS_APPS_DIR:-$HOME/.local/opt/craft-apps}"
BIN_DIR="${RUSTOS_BIN_DIR:-$HOME/.local/bin}"
mkdir -p "$INSTALL_DIR" "$BIN_DIR"

pick_assets() {
  local repo="$1"
  curl -fsSL "https://api.github.com/repos/storytold/${repo}/releases/latest" \
  | python3 -c '
import sys,json
d=json.load(sys.stdin)
assets=d.get("assets",[])
def score(n):
  n=n.lower()
  s=0
  if "linux" in n or "x86_64" in n or "amd64" in n: s+=5
  if n.endswith(".appimage"): s+=5
  if n.endswith(".tar.gz") or n.endswith(".tar.zst") or n.endswith(".zip"): s+=3
  if n.endswith(".deb"): s+=1
  if "sha" in n or "sum" in n or "source" in n: s-=10
  return s
assets=sorted(assets, key=lambda a: score(a.get("name","")), reverse=True)
for a in assets:
  if score(a.get("name",""))>0:
    print(a.get("name","")+"\t"+a.get("browser_download_url",""))
' 2>/dev/null || true
}

install_one() {
  local repo="$1"
  echo "==> $repo"
  local line
  line=$(pick_assets "$repo" | head -n1)
  if [ -z "$line" ]; then
    echo "  No Linux release asset found via API. Open: https://github.com/storytold/${repo}/releases"
    return 0
  fi
  local name url
  name="${line%%$'\t'*}"
  url="${line#*$'\t'}"
  echo "  downloading: $name"
  local dest="$INSTALL_DIR/$repo/$name"
  mkdir -p "$INSTALL_DIR/$repo"
  curl -fL --retry 3 -o "$dest" "$url"
  case "$name" in
    *.AppImage)
      chmod +x "$dest"
      ln -sf "$dest" "$BIN_DIR/$repo"
      ;;
    *.tar.gz|*.tgz)
      tar -xzf "$dest" -C "$INSTALL_DIR/$repo"
      ;;
    *.tar.zst)
      tar --zstd -xf "$dest" -C "$INSTALL_DIR/$repo"
      ;;
    *.zip)
      command -v unzip >/dev/null || sudo pacman -S --noconfirm unzip
      unzip -o "$dest" -d "$INSTALL_DIR/$repo"
      ;;
    *.deb)
      echo "  .deb downloaded to $dest (manual extract/install needed on Arch)."
      ;;
  esac
  echo "  done: $dest"
}

if [ "$#" -gt 0 ]; then
  APPS=("$@")
else
  echo "Craft apps (storytold) - installs to $INSTALL_DIR"
  echo "Available: ${APPS_DEFAULT[*]}"
  echo "Enter app names separated by space (or 'all'):"
  read -r choice
  if [ "$choice" = "all" ]; then
    APPS=("${APPS_DEFAULT[@]}")
  else
    read -r -a APPS <<< "$choice"
  fi
fi

for app in "${APPS[@]}"; do
  install_one "$app"
done

echo "Finished. Binaries/links (when created): $BIN_DIR"
