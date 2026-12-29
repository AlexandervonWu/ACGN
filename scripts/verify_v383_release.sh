#!/usr/bin/env bash
# Run from a checkout with the published corpus. No network or Java build required.
set -euo pipefail
cd "$(dirname "$0")/.."
study=docs/experimental-results/v3.8.3
export PYTHONDONTWRITEBYTECODE=1
(cd "$study" && sha256sum --check --strict --quiet SHA256SUMS)
# The release inventory includes every Java file, even regression fixtures.
# Later checkouts must supply the measured producer to the historical audit.
# A source-only release can still verify its own files without Git history.
producer=$(python3 -c 'import json,sys; print(json.load(sys.stdin)["git"]["commit"])' \
    < "$study/headline/run-receipt.json")
repo=.
if git cat-file -e "$producer:src" 2>/dev/null; then
    repo=$(mktemp -d)
    trap 'rm -rf -- "$repo"' EXIT
    git archive "$producer" src | tar -x -C "$repo"
    for input in classified-data synthetic-data docs; do
        ln -s "$PWD/$input" "$repo/$input"
    done
fi
python3 "$study/headline/reproduction/portable_export.py" --check "$study/headline" --repo "$repo"
python3 "$study/verify.py"
python3 "$study/load_report.py"
python3 "$study/slot-analysis/probe/summarize.py" --check "$study/headline"
for table in study_reuse render_study render_evaluation; do
    python3 "paper/tables/$table.py" "$study/headline" --check
done
