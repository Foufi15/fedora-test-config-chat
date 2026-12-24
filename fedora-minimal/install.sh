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
if [[ $ID == ubuntu ]] && dpkg --compare-versions "$VERSION_ID" ge 26.04; then
  apt_options=()
elif [[ $ID == debian && ${VERSION_ID:-} == 13 ]]; then
  # Needed for every package, not only Hyprland: it upgrades Mesa, and stable packages then conflict with it.
  apt_options=(-t trixie-backports)
else
  die "Requires Ubuntu 26.04 or later, or Debian 13 (found $PRETTY_NAME)."
fi
[[ ! -d /cdrom/casper && ! -d /run/live/medium ]] || die 'This is a live session: install the system on the disk first, or everything is lost at reboot.'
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

pkg_install() { sudo apt-get install -y "${apt_options[@]}" "$@"; }

enable_backports() {
  if apt-cache policy | grep 'n=trixie-backports' >/dev/null; then return; fi
  echo 'Enabling trixie-backports, the official Debian repository that has Hyprland. It also upgrades Mesa (graphics drivers), including for GNOME.'
  sudo tee /etc/apt/sources.list.d/fedora-minimal-backports.sources >/dev/null <<'EOF'
Types: deb
URIs: http://deb.debian.org/debian
Suites: trixie-backports
Components: main
Signed-By: /usr/share/keyrings/debian-archive-keyring.gpg
EOF
  sudo apt-get update
}

# DMS is in neither archive; these repositories belong to its authors.
# Called from a "||" list, where "set -e" is off: every step checks its own failure.
add_dms_repos() {
  if [[ $ID == ubuntu ]]; then
    pkg_install software-properties-common &&
      sudo add-apt-repository -y ppa:duxlabs/dux-repo &&
      sudo add-apt-repository -y ppa:duxlabs/dms
    return
  fi
  local name url
  pkg_install curl ca-certificates || return
  sudo install -d -m 755 /etc/apt/keyrings || return
  for name in dux-repo dms; do
    url="https://download.opensuse.org/repositories/home:/duxlabs-dev:/$name/Debian_13/"
    curl -fsSL "${url}Release.key" | sudo tee "/etc/apt/keyrings/duxlabs-$name.asc" >/dev/null || return
    echo "deb [signed-by=/etc/apt/keyrings/duxlabs-$name.asc] $url /" | sudo tee "/etc/apt/sources.list.d/duxlabs-$name.list" >/dev/null || return
  done
  sudo apt-get update
}

if [[ $mode != --config-only ]]; then
  sudo -v || die "$(id -un) cannot use sudo. On Debian, run as root: apt install sudo && /usr/sbin/adduser $(id -un) sudo. Then log out and back in."
  sudo apt-get update
  if [[ $ID == debian ]]; then enable_backports; fi
  pkg_install hyprland kitty waybar wofi python3
  for p in hyprlock hypridle xdg-desktop-portal-hyprland tmux nautilus mako-notifier jq grim slurp wl-clipboard brightnessctl wireplumber network-manager pavucontrol blueman hyprpolkitagent ghostty papirus-icon-theme fonts-inter; do
    pkg_install "$p" || echo "Optional package unavailable: $p"
  done
  if [[ $mode != --fallback ]]; then
    { add_dms_repos && pkg_install dms dux-gop git; } || echo 'DMS unavailable; using Waybar/Wofi.'
    # Debian has no Ghostty of its own: it comes from the repositories just added.
    if [[ $ID == debian ]]; then pkg_install ghostty || echo 'Optional package unavailable: ghostty'; fi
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
