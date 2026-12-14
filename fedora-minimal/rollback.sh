#!/usr/bin/env bash
set -euo pipefail
[[ $EUID != 0 ]] || exit 1
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
python3 bin/deploy.py rollback
