#!/usr/bin/env bash
set -euo pipefail
here=$(cd -- "$(dirname -- "$0")" && pwd)
cd "$here"
exec /usr/bin/python3 -B service.py "$1" "$2"
