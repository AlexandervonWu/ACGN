#!/usr/bin/env bash
set -euo pipefail
here=$(cd -- "$(dirname -- "$0")" && pwd)
commit=$(cat "$here/preflight/candidate.commit")
digest=$(cat "$here/preflight/candidate.jar.sha256")
if [[ -e "$here/run" || -e "$here/preflight/freeze.json" ]]; then
  echo "The run directory already contains a frozen attempt." >&2
  exit 1
fi
unit="acgn-v36-preview-headline-${commit:0:12}-$(basename "$(dirname "$here")" | sha256sum | cut -c 1-8)"
systemd-run --user --unit="$unit" --description="CanDis v3.6-preview five-stage headline" \
  --working-directory="$here" --service-type=exec \
  --property=MemoryHigh=10G --property=MemoryMax=12G --property=MemorySwapMax=0 \
  --property=OOMPolicy=stop --property=KillMode=control-group --property=TimeoutStopSec=30s \
  "$here/start.sh" "$commit" "$digest"
echo "$unit.service"
