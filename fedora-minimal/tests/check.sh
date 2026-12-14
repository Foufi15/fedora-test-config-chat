#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
for f in *.sh bin/session bin/action tests/check.sh; do bash -n "$f"; done
python3 -c 'import ast,pathlib,json; ast.parse(pathlib.Path("bin/deploy.py").read_text()); json.loads(pathlib.Path("config/waybar/config").read_text())'
# Exercise deployment and rollback in an isolated temporary home.
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
export HOME="$t" XDG_CONFIG_HOME="$t/config" XDG_STATE_HOME="$t/state" FM_MINOR=54 FM_MODE=--fallback
mkdir -p "$XDG_CONFIG_HOME/hypr"; echo original > "$XDG_CONFIG_HOME/hypr/original"
python3 bin/deploy.py install
[[ -f $XDG_CONFIG_HOME/hypr/hyprland.conf && ! -e $XDG_CONFIG_HOME/hypr/hyprland.lua ]]
python3 bin/deploy.py rollback
[[ $(cat "$XDG_CONFIG_HOME/hypr/original") == original && ! -e $XDG_CONFIG_HOME/waybar ]]
export FM_MINOR=55
python3 bin/deploy.py install
[[ -f $XDG_CONFIG_HOME/hypr/hyprland.lua && ! -e $XDG_CONFIG_HOME/hypr/hyprland.conf ]]
python3 bin/deploy.py rollback
printf 'Static checks and isolated rollback passed.\n'
