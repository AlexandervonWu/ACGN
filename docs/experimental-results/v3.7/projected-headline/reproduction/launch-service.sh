#!/usr/bin/env bash
set -euo pipefail
here=$(cd -- "$(dirname -- "$0")" && pwd)
if [[ $# != 2 || ! $1 =~ ^[0-9a-f]{40}$ || ! $2 =~ ^[0-9a-f]{64}$ ]]; then
  echo "Usage: launch-service.sh FULL_COMMIT APPROVED_JAR_SHA256" >&2; exit 2
fi
cd "$here"
/usr/bin/python3 -B admit.py "$1" "$2"
unit="acgn-v37-headline-${1:0:12}-projected-20261208t025839z"
systemd-run --user --unit="$unit" --description="CanDis v3.7 five-stage corpus" \
 --working-directory="$here" --service-type=exec --property=MemoryHigh=10G --property=MemoryMax=12G \
 --property=MemorySwapMax=0 --property=OOMPolicy=stop --property=KillMode=control-group \
 --property=TimeoutStopSec=40s --property=Restart=no --property=CPUWeight=80 --property=IOWeight=50 \
 "$here/start.sh" "$1" "$2"
echo "$unit.service"
