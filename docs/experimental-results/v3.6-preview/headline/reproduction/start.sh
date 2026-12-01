#!/usr/bin/env bash
set -euo pipefail
here=$(cd -- "$(dirname -- "$0")" && pwd)
/usr/bin/python3 -B "$here/run-once.py" "$1" "$2"
/usr/bin/python3 -B "$here/postrun.py"
/usr/bin/python3 -B "$here/export/stage_headline.py" --headline "$here" --output "$here/compact" --edition v3.6-preview
/usr/bin/python3 -B "$here/compare_v35.py" "$here"
