#!/usr/bin/env bash
set -euo pipefail

repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)
version=${1:-}
case $version in
  v3.4|v3.5|v3.6-preview|v3.6|v3.7|v3.8|v3.8.2|v3.8.3|v3.8.4|v3.8.5) ;;
  *) printf 'Usage: %s {v3.4|v3.5|v3.6-preview|v3.6|v3.7|v3.8|v3.8.2|v3.8.3|v3.8.4|v3.8.5} [measured-jar]\n' "$0" >&2; exit 2 ;;
esac
source "$repo/scripts/pipelines/$version.env"
sparse_paths=(
  '/src/' '/lib/' '/classified-data/'
  '/scripts/run_egraph_ablation.sh' '/scripts/run_capability_benchmark.sh'
  '/scripts/testdata/natural-slotted-zero-paths.txt'
)
if [[ $version != v3.4 ]]; then
  sparse_paths+=('/scripts/restore_java_artifacts.py')
fi

fail() {
  printf 'Cannot prepare CanDis %s runtime: %s\n' "$version" "$*" >&2
  exit 1
}

check_jar() {
  local file=$1 digest
  [[ -f "$file" && ! -L "$file" ]] || fail "missing measured JAR at $file"
  digest=$(sha256sum < "$file")
  [[ ${digest%% *} == "$jar_sha256" ]] || fail "measured JAR checksum differs at $file"
}

has_local_objects() {
  # With --missing=print Git reports missing objects as ?<oid> without fetching them.
  GIT_NO_LAZY_FETCH=1 git -C "$repo" rev-list --objects --no-object-names --missing=print "$@" 2>/dev/null |
    awk '/^[?]/ { missing = 1 } END { exit missing }'
}

check_runtime() {
  local root=$1 source=$1/source state head scope
  check_jar "$root/acgn-experiments.jar"
  [[ -d "$source/.git" ]] || fail "missing cached Git checkout at $source"
  head=$(git -C "$source" rev-parse --verify HEAD)
  [[ $head == "$producer_commit" ]] || fail "cached checkout at $source has revision $head"
  if git -C "$source" symbolic-ref -q HEAD >/dev/null; then
    fail "cached checkout must be detached at $producer_commit"
  fi
  scope=$(git -C "$source" sparse-checkout list | LC_ALL=C sort)
  [[ $scope == "$(printf '%s\n' "${sparse_paths[@]}" | LC_ALL=C sort)" ]] ||
    fail "cached checkout has different sparse paths at $source"
  [[ -d "$source/src" && -d "$source/classified-data" &&
     -x "$source/scripts/run_egraph_ablation.sh" && -x "$source/scripts/run_capability_benchmark.sh" &&
     -s "$source/scripts/testdata/natural-slotted-zero-paths.txt" ]] || fail "incomplete cached checkout at $source"
  [[ $version == v3.4 || -f "$source/scripts/restore_java_artifacts.py" ]] || fail "missing dependency verifier at $source"
  state=$(git -C "$source" status --porcelain=v1 --untracked-files=all --ignored=matching)
  [[ -z "$state" ]] || fail "cached checkout contains changes at $source"$'\n'"$state"
  python3 - "$source/lib" "$dependency_manifest_sha256" "$version" <<'PY'
import hashlib
import json
from pathlib import Path
import sys

lib = Path(sys.argv[1])
manifest = (lib / "dependencies.json").read_bytes()
if hashlib.sha256(manifest).hexdigest() != sys.argv[2]:
    sys.exit(f"CanDis {sys.argv[3]} dependency manifest checksum differs at {lib}")
expected = json.loads(manifest)
if {p.name for p in lib.glob("*.jar")} != set(expected):
    sys.exit(f"CanDis {sys.argv[3]} runtime library set differs at {lib}")
for name, record in expected.items():
    jar = lib / name
    if jar.is_symlink() or hashlib.sha256(jar.read_bytes()).hexdigest() != record["sha256"]:
        sys.exit(f"CanDis {sys.argv[3]} dependency checksum differs at {jar}")
PY
}

[[ $# -le 2 ]] || fail "usage: $0 {v3.4|v3.5|v3.6-preview|v3.6|v3.7|v3.8|v3.8.2|v3.8.3|v3.8.4|v3.8.5} [measured-jar]"
if [[ $# == 2 ]]; then
  local_jar=$(realpath -e -- "$2") || fail "missing measured JAR at $2"
  check_jar "$local_jar"
fi
cache_parent=${XDG_CACHE_HOME:-"$HOME/.cache"}/acgn
mkdir -p -- "$cache_parent"
cache_parent=$(cd "$cache_parent" && pwd -P)
runtime="$cache_parent/$version-$producer_commit"

# A simultaneous launch either creates the complete runtime or reuses it.
exec 9>"$runtime.lock"
flock -x 9
if [[ -e "$runtime" || -L "$runtime" ]]; then
  check_runtime "$runtime"
else
  temporary=$(mktemp -d -- "$cache_parent/.$version-build.XXXXXXXX")
  trap 'rm -rf -- "$temporary"' EXIT
  trap 'exit 130' INT
  trap 'exit 143' TERM
  if [[ $# == 2 ]]; then
    cp -- "$local_jar" "$temporary/acgn-experiments.jar"
  else
    asset="https://github.com/AlexandervonWu/ACGN/releases/download/$version/acgn-experiments.jar"
    options=(--fail --location --silent --show-error --proto '=https' --retry 3
             --output "$temporary/acgn-experiments.jar")
    # GitHub can cache an expired signed asset redirect (HTTP 618).
    if ! code=$(curl "${options[@]}" --write-out '%{http_code}' "$asset"); then
      [[ $code == 618 ]] || fail "release asset download failed (HTTP $code)"
      curl "${options[@]}" "$asset?refresh=$(date +%s%N)"
    fi
  fi
  check_jar "$temporary/acgn-experiments.jar"
  source="$temporary/source"
  git init -q "$source"
  git -C "$source" config core.autocrlf false
  # The fetch needs all trees. Sparse checkout and status also read Git metadata
  # above the selected files, even when those metadata files stay out of the worktree.
  producer_tree="$producer_commit^{tree}"
  if has_local_objects --filter=blob:none "$producer_tree" -- &&
     has_local_objects "$producer_tree" -- "${sparse_paths[@]#/}" .gitattributes .gitignore .gitmodules \
       ':(glob)scripts/**/.gitattributes' ':(glob)scripts/**/.gitignore'; then
    git -C "$source" remote add origin "$repo"
    git -C "$source" config remote.origin.uploadpack 'git -c uploadpack.allowFilter=true upload-pack'
  else
    git -C "$source" remote add origin https://github.com/AlexandervonWu/ACGN.git
  fi
  git -C "$source" sparse-checkout set --no-cone "${sparse_paths[@]}" >&2
  git -C "$source" fetch --quiet --no-tags --depth=1 --filter=blob:none origin "$producer_commit" >&2
  git -C "$source" checkout --quiet --detach "$producer_commit" >&2
  check_runtime "$temporary"
  mv -T -- "$temporary" "$runtime"
  trap - EXIT INT TERM
fi
printf '%s\n' "$runtime"
