#!/usr/bin/env bash
set -euo pipefail

# The v3.4 run receipt records this producer revision and measured JAR.
commit=9fadcfbc974813d947cd1a4991b407d6d638116e
jar_sha=3a6d8a1c2bcb385d859acdc8dcc3ef293ddcb437032b823480561f4a5146ddec
repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)
sparse_paths=(
  '/src/' '/lib/' '/classified-data/'
  '/scripts/run_egraph_ablation.sh' '/scripts/run_capability_benchmark.sh'
  '/scripts/testdata/natural-slotted-zero-paths.txt'
)

fail() {
  printf 'Cannot prepare CanDis v3.4 runtime: %s\n' "$*" >&2
  exit 1
}

check_jar() {
  local file=$1 digest
  [[ -f "$file" && ! -L "$file" ]] || fail "missing measured JAR at $file"
  digest=$(sha256sum < "$file")
  [[ ${digest%% *} == "$jar_sha" ]] || fail "measured JAR checksum differs at $file"
}

check_runtime() {
  local root=$1 source=$1/source state head scope
  [[ -d "$source/.git" ]] || fail "missing cached Git checkout at $source"
  head=$(git -C "$source" rev-parse --verify HEAD)
  [[ $head == "$commit" ]] || fail "cached checkout at $source has revision $head"
  if git -C "$source" symbolic-ref -q HEAD >/dev/null; then
    fail "cached checkout must be detached at $commit"
  fi
  scope=$(git -C "$source" sparse-checkout list | LC_ALL=C sort)
  [[ $scope == "$(printf '%s\n' "${sparse_paths[@]}" | LC_ALL=C sort)" ]] ||
    fail "cached checkout has different sparse paths at $source"
  [[ -d "$source/src" && -d "$source/classified-data" &&
     -x "$source/scripts/run_egraph_ablation.sh" && -x "$source/scripts/run_capability_benchmark.sh" &&
     -s "$source/scripts/testdata/natural-slotted-zero-paths.txt" ]] || fail "incomplete cached checkout at $source"
  state=$(git -C "$source" status --porcelain=v1 --untracked-files=all --ignored=matching)
  [[ -z "$state" ]] || fail "cached checkout contains changes at $source"$'\n'"$state"
  check_jar "$root/acgn-experiments.jar"
  python3 - "$source/lib" <<'PY'
import hashlib
import json
from pathlib import Path
import sys

lib = Path(sys.argv[1])
manifest = (lib / "dependencies.json").read_bytes()
if hashlib.sha256(manifest).hexdigest() != "f322366cf73dcd8ba1b65fe585c5748ae2007e65b893a75ee830bcf03be0a4a8":
    sys.exit(f"CanDis v3.4 dependency manifest checksum differs at {lib}")
expected = json.loads(manifest)
if {p.name for p in lib.glob("*.jar")} != set(expected):
    sys.exit(f"CanDis v3.4 runtime library set differs at {lib}")
for name, record in expected.items():
    jar = lib / name
    if jar.is_symlink() or hashlib.sha256(jar.read_bytes()).hexdigest() != record["sha256"]:
        sys.exit(f"CanDis v3.4 dependency checksum differs at {jar}")
PY
}

[[ $# == 0 ]] || fail "usage: $0"
cache_parent=${XDG_CACHE_HOME:-"$HOME/.cache"}/acgn
mkdir -p -- "$cache_parent"
cache_parent=$(cd "$cache_parent" && pwd -P)
runtime="$cache_parent/v3.4-$commit"

# A simultaneous launch either creates the complete runtime or reuses it.
exec 9>"$runtime.lock"
flock -x 9
if [[ -e "$runtime" || -L "$runtime" ]]; then
  check_runtime "$runtime"
else
  temporary=$(mktemp -d -- "$cache_parent/.v3.4-build.XXXXXXXX")
  trap 'rm -rf -- "$temporary"' EXIT
  trap 'exit 130' INT
  trap 'exit 143' TERM
  curl --fail --location --silent --show-error --proto '=https' --retry 3 \
    --output "$temporary/acgn-experiments.jar" \
    'https://github.com/AlexandervonWu/ACGN/releases/download/v3.4/acgn-experiments.jar'
  check_jar "$temporary/acgn-experiments.jar"
  source="$temporary/source"
  git init -q "$source"
  git -C "$source" config core.autocrlf false
  if git -C "$repo" cat-file -e "$commit^{commit}" 2>/dev/null; then
    git -C "$source" remote add origin "$repo"
    git -C "$source" config remote.origin.uploadpack 'git -c uploadpack.allowFilter=true upload-pack'
  else
    git -C "$source" remote add origin https://github.com/AlexandervonWu/ACGN.git
  fi
  git -C "$source" sparse-checkout set --no-cone "${sparse_paths[@]}" >&2
  git -C "$source" fetch --quiet --no-tags --depth=1 --filter=blob:none origin "$commit" >&2
  git -C "$source" checkout --quiet --detach "$commit" >&2
  check_runtime "$temporary"
  mv -T -- "$temporary" "$runtime"
  trap - EXIT INT TERM
fi
printf '%s\n' "$runtime"
