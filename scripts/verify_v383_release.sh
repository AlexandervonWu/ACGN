#!/usr/bin/env bash
# Run from a checkout with the published corpus. No network or Java build required.
set -euo pipefail
cd "$(dirname "$0")/.."
study=docs/experimental-results/v3.8.3
export PYTHONDONTWRITEBYTECODE=1
(cd "$study" && sha256sum --check --strict --quiet SHA256SUMS)
python3 "$study/headline/reproduction/portable_export.py" --check "$study/headline" --repo .
python3 "$study/verify.py"
python3 "$study/load_report.py"
python3 "$study/slot-analysis/probe/summarize.py" --check "$study/headline"
for table in study_reuse render_study render_evaluation; do
    python3 "paper/tables/$table.py" "$study/headline" --check
done
