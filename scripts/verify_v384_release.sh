#!/usr/bin/env bash
# Run from a checkout with the published corpus. No network or Java build required.
set -euo pipefail
cd "$(dirname "$0")/.."
study=docs/experimental-results/v3.8.4
export PYTHONDONTWRITEBYTECODE=1
(cd "$study" && sha256sum --check --strict --quiet SHA256SUMS)
# A historical inventory must be checked against the measured producer.
# A source-only v3.8.4 archive still supplies those same files directly.
producer=$(python3 -c 'import json,sys; print(json.load(sys.stdin)["git"]["commit"])' \
    < "$study/headline/run-receipt.json")
repo=.
tables=paper/tables
release=ae941f1a1c2a4a136adfc4763da3da742788c4cc
if git cat-file -e "$producer:src" 2>/dev/null; then
    repo=$(mktemp -d)
    trap 'rm -rf -- "$repo"' EXIT
    git archive "$producer" src | tar -x -C "$repo"
    # The paper now reports a later run. Check the readers and tables published together.
    if git cat-file -e "$release:paper/tables" 2>/dev/null; then
        git archive "$release" paper/tables | tar -x -C "$repo"
        tables="$repo/paper/tables"
    fi
    for input in classified-data synthetic-data docs; do
        ln -s "$PWD/$input" "$repo/$input"
    done
fi
python3 "$study/headline/reproduction/portable_export.py" --check "$study/headline" --repo "$repo"
python3 "$study/verify.py"
python3 "$study/load_report.py"
for table in study_reuse render_study render_evaluation; do
    python3 "$tables/$table.py" "$study/headline" --check
done
