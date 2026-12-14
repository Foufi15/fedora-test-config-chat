#!/usr/bin/env bash
set -Eeuo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
[[ $EUID != 0 ]] || {
  echo 'Run as your normal user, not sudo.'; exit 1
}
source /etc/os-release
[[ ($ID == fedora || $ID == ubuntu) && ! -e /run/ostree-booted ]] || {
  echo 'Requires Ubuntu or non-Atomic Fedora.'; exit 1
}
mode=${1:---fallback}
[[ $mode == --fallback || $mode == --config-only || $mode == --quickshell ]] || {
  echo 'Usage: install.sh [--fallback|--config-only|--quickshell]'; exit 2
}
state=${XDG_STATE_HOME:-$HOME/.local/state}/fedora-minimal
mkdir -p "$state"
log="$state/install-$(date +%Y%m%d-%H%M%S).log"
exec > >(tee -a "$log") 2>&1
trap 'rc=$?; echo "ERROR line $LINENO (exit $rc). Log: $log"; exit "$rc"' ERR
[[ ${XDG_CURRENT_DESKTOP:-} != *Hyprland* ]] || {
  echo 'Install from GNOME, not Hyprland.'; exit 1
}
echo "$NAME $VERSION_ID; mode $mode; log $log"
if [[ $mode != --config-only ]]; then
  if [[ $ID == ubuntu ]]; then
    # Earlier releases ship no Hyprland, or one older than the 0.48 minimum checked below.
    dpkg --compare-versions "$VERSION_ID" ge 26.04 || {
      echo "Requires Ubuntu 26.04 or later (found $VERSION_ID)."; exit 1
    }
    mako=mako-notifier nmtui=network-manager
    pkg_install() { sudo apt-get install -y "$@"; }
  else
    mako=mako nmtui=NetworkManager-tui
    pkg_install() { sudo dnf install -y "$@"; }
  fi
  sudo -v
  [[ $ID != ubuntu ]] || sudo apt-get update
  pkg_install hyprland kitty waybar wofi python3
  for p in hyprlock hypridle xdg-desktop-portal-hyprland tmux nautilus "$mako" jq grim slurp wl-clipboard brightnessctl wireplumber "$nmtui" pavucontrol blueman hyprpolkitagent ghostty yazi; do
    pkg_install "$p" || echo "Optional package unavailable: $p"
  done
  if [[ $mode == --quickshell ]] && ! command -v qs >/dev/null && ! command -v quickshell >/dev/null; then pkg_install quickshell || echo 'Quickshell unavailable; using Waybar.'; fi
fi
for p in Hyprland hyprctl kitty waybar wofi python3; do command -v "$p" >/dev/null || {
  echo "Missing $p; log: $log"; exit 1
}; done
v=$(Hyprland --version 2>&1 | sed -nE 's/.*[Hh]yprland[^0-9]*v?(0\.[0-9]+\.[0-9]+).*/\1/p' | head -1 || true)
[[ $v =~ ^0\.([0-9]+)\. ]] || {
  Hyprland --version
  echo "Cannot identify version; log: $log"; exit 1
}
minor=${BASH_REMATCH[1]}
((minor >= 48 && minor <= 57)) || {
  echo "Version not targeted: $v"; exit 1
}
export FM_MINOR=$minor FM_MODE=--fallback
[[ $mode != --quickshell ]] || export FM_MODE=auto
python3 bin/deploy.py install
printf '\nInstalled configuration for Hyprland %s. Log out and select Hyprland. GNOME stays available. Log: %s\n' "$v" "$log"
