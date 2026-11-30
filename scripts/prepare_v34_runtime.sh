#!/usr/bin/env bash
set -euo pipefail
[[ $# == 0 ]] || { printf 'Usage: %s\n' "$0" >&2; exit 2; }
exec "$(dirname "${BASH_SOURCE[0]}")/prepare_measured_runtime.sh" v3.4
