#!/usr/bin/env bash
# The measured Java digest includes regression fixtures under src/. Check the
# archived producer even when a newer test is being exercised in this checkout.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd -P)
release=253b5042b4d2cc4f494fa6cbacaf1c13e8f24f36
evidence=docs/experimental-results/v3.8
git -C "$root" diff --exit-code --stat "$release" -- "$evidence"
temp=$(mktemp -d)
trap 'rm -rf -- "$temp"' EXIT

# A local clone keeps the full commit history for the corpus move checks.
# Materialize only the release paths used by the offline verifier.
git clone --quiet --shared --no-checkout "$root" "$temp/repo"
git -C "$temp/repo" checkout --quiet "$release" -- "$evidence" \
    docs/predicate-rules scripts/predicate_rules scripts/pipelines/v3.8.env \
    src lib classified-data synthetic-data/slot-typing-grid
python3 -B "$temp/repo/$evidence/verify.py" --repo "$temp/repo" "$@"
