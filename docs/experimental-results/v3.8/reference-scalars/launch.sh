#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
export PATH=/usr/bin:/bin
if [[ $# != 2 || ! $1 =~ ^[0-9a-f]{40}$ || ! $2 =~ ^[0-9a-f]{64}$ ]]; then
    echo 'Usage: launch.sh FULL_COMMIT APPROVED_JAR_SHA256' >&2
    exit 2
fi
test ! -f identity.json
/usr/bin/python3 -B -c 'from audit import validate; import sys; validate(*sys.argv[1:])' "$1" "$2"
exec systemd-run --user --collect --service-type=exec --unit="acgn-v38-resume-reference-scalars-${1:0:12}" \
    --working-directory="$PWD" --property=MemoryHigh=11G --property=MemoryMax=13G --property=MemorySwapMax=0 \
    --property=OOMPolicy=stop --property=KillMode=control-group --property=Nice=8 --property=Restart=no \
    /usr/bin/python3 -B "$PWD/audit.py" "$1" "$2"
