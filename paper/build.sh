#!/usr/bin/env sh
set -eu
cd "$(dirname "$0")"
TECTONIC_BIN=""
if command -v tectonic >/dev/null 2>&1; then
  TECTONIC_BIN="$(command -v tectonic)"
fi

if [ -n "$TECTONIC_BIN" ]; then
  # Tectonic 0.17 can crash when it restarts TeX after BibTeX in the
  # same process. Keep the auxiliary files and start each pass afresh.
  scratch="$(mktemp -d)"
  trap 'rm -rf -- "$scratch"' EXIT
  for entry in main_compressed supplement main_compressed full_draft; do
    for pass in 1 2 3 4 5; do
      "$TECTONIC_BIN" --reruns 0 -k --keep-logs "$entry.tex"
      if [ "$pass" -gt 1 ] && cmp -s "$entry.aux" "$scratch/previous.aux" &&
         { [ ! -f "$entry.bbl" ] || cmp -s "$entry.bbl" "$scratch/previous.bbl"; }; then
        break
      fi
      if [ "$pass" -eq 5 ]; then
        echo "References did not stabilize for $entry" >&2
        exit 1
      fi
      cp "$entry.aux" "$scratch/previous.aux"
      if [ -f "$entry.bbl" ]; then cp "$entry.bbl" "$scratch/previous.bbl"; fi
    done
  done
  for entry in main_compressed supplement full_draft; do
    if grep -E 'LaTeX Warning: (Reference |Citation |There were undefined)' "$entry.log" >&2; then
      exit 1
    fi
  done
elif command -v latexmk >/dev/null 2>&1; then
  for entry in main_compressed supplement main_compressed full_draft; do
    latexmk -pdf -bibtex -interaction=nonstopmode -halt-on-error -file-line-error "$entry.tex"
  done
else
  echo "Install Tectonic or TeX Live with latexmk, then rerun this script." >&2
  exit 1
fi
