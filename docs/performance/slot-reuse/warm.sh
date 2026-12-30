#!/usr/bin/env bash
set -euo pipefail
: "${RESULTS:?}" "${BASE:?}" "${NESTED:?}" "${CANDIDATE:?}" "${DRIVERS:?}"
orders=(abc bca cab acb cba bac)
for i in {0..11}; do
    order=${orders[i%6]}
    for j in 0 1 2; do
        side=${order:j:1}
        case "$side" in a) jar=$BASE ;; b) jar=$NESTED ;; c) jar=$CANDIDATE ;; esac
        echo "Block $i $side $(date -u)"
        python3 -B "$DRIVERS/$side/run.py" . "$jar" "$RESULTS/$side$i" warm --workers 5 --replicate "$i" > "$RESULTS/$side$i.log" 2>&1
    done
done
