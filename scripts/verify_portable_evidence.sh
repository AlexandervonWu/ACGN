#!/usr/bin/env bash
# Check both sides of the path-only migration before replaying the original
# producer. A different Git tree, a local edit or an invalid inventory fails.
set -euo pipefail
cd "$(dirname "$0")/.."
case "$1" in
  v3.7)
    original=a3f4be01c900ff384ff3f087eead48cf70da3ae1
    portable=5bc53726af12c61ac6e81ffa35dc6eeed7215813
    ;;
  v3.8)
    original=6f2f15832cde4b2270de88030ccea36e8c4df29e
    portable=9341ebf970bc6d7c2750f85507eecfd45d53dacd
    ;;
  *) echo "Expected v3.7 or v3.8" >&2; exit 2 ;;
esac
evidence=docs/experimental-results/$1
if [[ $(git rev-parse "$2:$evidence") != "$original" ||
      $(git rev-parse "HEAD:$evidence") != "$portable" ]]; then
    echo "Unexpected $1 evidence tree at $2 or HEAD" >&2
    exit 1
fi
git diff --exit-code --stat HEAD -- "$evidence"
(cd "$evidence" && sha256sum --strict --check --quiet SHA256SUMS)
