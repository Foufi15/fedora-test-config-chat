#!/usr/bin/env bash
set -u
source /etc/os-release
printf 'OS: %s\nDesktop: %s\n' "$PRETTY_NAME" "${XDG_CURRENT_DESKTOP:-unknown}"
for p in Hyprland hyprctl waybar wofi qs quickshell hyprlock hypridle; do command -v "$p" || echo "Missing: $p"; done
if command -v Hyprland >/dev/null; then Hyprland --version; fi
if [[ -n ${HYPRLAND_INSTANCE_SIGNATURE:-} ]]; then hyprctl configerrors; fi
state=${XDG_STATE_HOME:-$HOME/.local/state}/fedora-minimal
latest=$(find "$state" -maxdepth 1 -name 'install-*.log' -type f 2>/dev/null | sort | tail -1)
if [[ -n $latest ]]; then echo 'Last install log:'; tail -60 "$latest"; fi
if [[ -f ${XDG_RUNTIME_DIR:-/nonexistent}/fedora-minimal-shell.log ]]; then tail -60 "$XDG_RUNTIME_DIR/fedora-minimal-shell.log"; fi
