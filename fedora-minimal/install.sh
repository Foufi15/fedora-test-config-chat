#!/usr/bin/env bash
set -Eeuo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

die() {
  echo "ERROR: $*" >&2
  exit 1
}

[[ $EUID != 0 ]] || die 'Run as your normal user, not sudo.'
mode=${1:-}
[[ -z $mode || $mode == --fallback || $mode == --config-only ]] || {
  echo 'Usage: install.sh [--fallback|--config-only]' >&2
  exit 2
}
source /etc/os-release
# Earlier releases ship no Hyprland, or one too old for this configuration.
if [[ $ID != ubuntu ]] || dpkg --compare-versions "$VERSION_ID" lt 26.04; then die "Requires Ubuntu 26.04 or later (found $PRETTY_NAME)."; fi
[[ ! -d /cdrom/casper ]] || die 'This is a live session: install Ubuntu on the disk first, or everything is lost at reboot.'
[[ ${XDG_CURRENT_DESKTOP:-} != *Hyprland* ]] || die 'Install from GNOME, not Hyprland.'

state=${XDG_STATE_HOME:-$HOME/.local/state}/fedora-minimal
mkdir -p "$state"
log="$state/install-$(date +%Y%m%d-%H%M%S).log"
exec > >(tee -a "$log") 2>&1
trap 'echo "ERROR line $LINENO. Log: $log"' ERR
echo "$PRETTY_NAME; mode ${mode:-default}; log $log"

if ! compgen -G '/dev/dri/renderD*' >/dev/null; then
  echo 'WARNING: no 3D acceleration found. Hyprland will probably not start: in a VM, enable 3D/GPU acceleration.'
fi

pkg_install() { sudo apt-get install -y "$@"; }

if [[ $mode != --config-only ]]; then
  sudo -v
  sudo apt-get update
  pkg_install hyprland kitty waybar wofi python3
  for p in hyprlock hypridle xdg-desktop-portal-hyprland tmux nautilus mako-notifier jq grim slurp wl-clipboard brightnessctl wireplumber network-manager pavucontrol blueman hyprpolkitagent ghostty papirus-icon-theme fonts-inter; do
    pkg_install "$p" || echo "Optional package unavailable: $p"
  done
  if [[ $mode != --fallback ]]; then
    # DMS is not in the Ubuntu archive; these PPAs belong to its authors.
    { pkg_install software-properties-common &&
      sudo add-apt-repository -y ppa:duxlabs/dux-repo &&
      sudo add-apt-repository -y ppa:duxlabs/dms &&
      pkg_install dms dux-gop git; } || echo 'DMS unavailable; using Waybar/Wofi.'
  fi
fi

for p in Hyprland hyprctl kitty waybar wofi python3; do
  command -v "$p" >/dev/null || die "Missing $p; log: $log"
done
v=$(Hyprland --version 2>&1 | sed -nE 's/.*[Hh]yprland[^0-9]*v?(0\.[0-9]+\.[0-9]+).*/\1/p' | head -1 || true)
[[ $v =~ ^0\.([0-9]+)\. ]] || die "Cannot identify the Hyprland version; log: $log"
minor=${BASH_REMATCH[1]}
((minor >= 53)) || die "Hyprland 0.53 or later required (found $v)."

export FM_MINOR=$minor FM_MODE=fallback
if [[ $mode != --fallback ]] && command -v dms >/dev/null; then FM_MODE=dms; fi
python3 bin/deploy.py install
# First install only: later on, the DMS settings window manages the plugins.
if [[ $FM_MODE == dms && ! -d ${XDG_CONFIG_HOME:-$HOME/.config}/dms/plugins ]]; then
  dms plugins restore || echo 'Launcher plugins (calculator, web search) not installed; retry with: dms plugins restore'
fi
printf '\nInstalled for Hyprland %s (%s shell). Log out and select Hyprland. GNOME stays available. Log: %s\n' "$v" "$FM_MODE" "$log"
