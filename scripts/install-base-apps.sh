#!/usr/bin/env bash
set -euo pipefail
# UziOS base apps/packages (keep lightweight)
pacman -S --needed --noconfirm \
  fish \
  firefox \
  thunar \
  xfce4-terminal \
  xfce4-settings \
  xfce4-panel \
  xfce4-session \
  xfwm4 \
  xfdesktop \
  plank \
  xorg-server-xephyr \
  rnote \
  ouch \
  git \
  base-devel \
  sudo \
  networkmanager \
  gvfs

# RSCode is installed from local release tarball (see scripts/install-rscode.sh)
echo "Base apps installed. Install RSCode via scripts/install-rscode.sh"
