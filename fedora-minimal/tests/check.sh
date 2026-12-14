#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
for f in *.sh bin/session bin/action tests/*.sh; do bash -n "$f"; done
python3 -c 'import ast,pathlib,json; ast.parse(pathlib.Path("bin/deploy.py").read_text()); [json.loads(pathlib.Path(f).read_text()) for f in ("config/waybar/config","config/dms/settings.json","config/dms/session.json","config/dms/plugins.lock.json","config/dms/plugin_settings.json")]'

# Exercise deployment and rollback in an isolated temporary home, with a stand-in for Hyprland's config check.
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
mkdir "$t/bin"
# shellcheck disable=SC2016 # the stand-in expands it, not this script
printf '#!/bin/sh\necho "${FAKE_VERDICT:-config ok}"\n' >"$t/bin/Hyprland"
chmod +x "$t/bin/Hyprland"
export PATH="$t/bin:$PATH" HOME="$t" XDG_CONFIG_HOME="$t/.config" XDG_STATE_HOME="$t/state" FM_MINOR=53 FM_MODE=fallback
c=$XDG_CONFIG_HOME
mkdir -p "$c/hypr"
echo original >"$c/hypr/original"

python3 bin/deploy.py install
[[ -f $c/hypr/hyprland.conf && ! -e $c/hypr/hyprland.lua && ! -e $c/dms ]]
python3 bin/deploy.py rollback
[[ $(cat "$c/hypr/original") == original && ! -e $c/waybar ]]

export FM_MINOR=56 FM_MODE=dms
python3 bin/deploy.py install
[[ -f $c/hypr/hyprland.lua && ! -e $c/hypr/hyprland.conf && $(cat "$c/hypr/shell-mode") == dms ]]
[[ -f $c/dms/settings.json && -f $XDG_STATE_HOME/dms/session.json ]]

# Personal settings survive a reinstall and a rollback.
echo mine >"$c/fedora-minimal/user.conf"
echo mine >"$c/dms/settings.json"
python3 bin/deploy.py install
python3 bin/deploy.py rollback
python3 bin/deploy.py rollback
[[ $(cat "$c/fedora-minimal/user.conf") == mine && $(cat "$c/dms/settings.json") == mine ]]
[[ $(cat "$c/hypr/original") == original ]]

# A configuration Hyprland rejects is undone.
if FAKE_VERDICT='Config error at line 1' python3 bin/deploy.py install 2>/dev/null; then
  echo 'A rejected configuration was installed.'
  exit 1
fi
[[ $(cat "$c/hypr/original") == original && ! -e $c/waybar ]]
printf 'Static checks, deployment and rollback passed.\n'
