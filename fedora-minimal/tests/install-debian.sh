#!/usr/bin/env bash
# Runs the real installer on Debian 13. It changes the system: use a disposable container only.
#   docker run --rm --cap-add SYS_NICE -v "$PWD":/src:ro debian:trixie /src/tests/install-debian.sh [--fallback]
# SYS_NICE is needed because the Hyprland binary carries that file capability.
set -euo pipefail
[[ $EUID == 0 && (-e /.dockerenv || -n ${CI:-}) ]] || {
  echo 'Run as root in a disposable container.' >&2
  exit 2
}
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
mode=${1:-}
expected=dms
if [[ $mode == --fallback ]]; then expected=fallback; fi

export DEBIAN_FRONTEND=noninteractive
# Only for speed: this container is thrown away, and nothing here checks the icons.
printf '%s\n' force-unsafe-io 'path-exclude=/usr/share/icons/Papirus*' >/etc/dpkg/dpkg.cfg.d/fast-test
apt-get update -qq
apt-get install -y -qq sudo >/dev/null
useradd -m tester
echo 'tester ALL=(ALL) NOPASSWD:ALL' >/etc/sudoers.d/tester
cp -R "$repo" /home/tester/repo
chown -R tester: /home/tester/repo
as_tester() { sudo -u tester -H env XDG_RUNTIME_DIR=/tmp "$@"; }

as_tester /home/tester/repo/install.sh ${mode:+"$mode"}
[[ $(cat /home/tester/.config/hypr/shell-mode) == "$expected" ]]
[[ -f /home/tester/.config/hypr/hyprland.lua ]]
if [[ $expected == dms ]]; then
  command -v dms ghostty
  [[ -d /home/tester/.config/dms/plugins ]]
elif compgen -G '/etc/apt/sources.list.d/*dux*' >/dev/null; then
  echo 'Fallback mode added a third-party repository.'
  exit 1
fi

# A second run neither fails nor declares a repository twice.
as_tester /home/tester/repo/install.sh ${mode:+"$mode"} >/dev/null
if apt-get update 2>&1 | grep 'configured multiple times'; then exit 1; fi
printf 'Debian installation passed (%s).\n' "$expected"
