# Reproduce the full native ranking replay

From the root of a full release checkout, prepare a fresh directory and run both Java engines on all 1,894,168 directed student-to-reference comparisons.

```sh
script=docs/experimental-results/v3.6/native/reproduce/replay.py
runtime=$(./scripts/prepare_measured_runtime.sh v3.6)
out=${XDG_STATE_HOME:-$HOME/.local/state}/acgn-experiments/v36-reproduction
python3 -B "$script" prepare "$out" --jar "$runtime/acgn-experiments.jar"
gh release download v3.6 --pattern acgn-v3.6-temporal-witnesses.zip --dir "$out"
python3 -B "$script" run "$out" --temporal-witnesses "$out/acgn-v3.6-temporal-witnesses.zip"
```

Use an unused output path for `prepare`. The preparation step reads the published v3.6-preview ranking, checks all selected Alloy source hashes and the 21 AST-identical exclusions, rebuilds all 1,059 input shards and execution plans, and compares every resulting hash with the measured registration. The measured flat and temporal controls also run. A deliberately wrong Certified score must be rejected. The command uses the tracked v3.5 source and reference catalogs, Java driver and replay supervisor. Their hashes are checked against the v3.6 registration.

The measured producer is `8361da8fe97a4efcc0d932bf553b43f8466f7a26`. Its JAR SHA-256 is `4e02133f91e5ad398a3f4f2a411e5f514f3faaa8512325a39fc82492855c0fea`. Use Linux, Git, Python 3.11 or newer, a POSIX filesystem and matching OpenJDK 17 tools. The measured driver bytecode was built with Ubuntu OpenJDK 17.0.21.1. The original run used 29 workers with 160 MiB initial and 400 MiB maximum heaps per worker. To use fewer workers, add `--workers N` to `prepare`. The original supervisor checks for 7 GiB available host memory before starting workers and 12 GiB free disk before assigning work.

`run` launches the measured native comparator for each directed pair and writes full per-shard ledgers and receipts under `$out/run/results`. It compares both numerical scores, replay flags, action or block counts and ordered commitments with the released raw ledgers. Each temporal capture is bound by its SHA-256. The checker reconstructs both ordered component/effect sequences from the new capture. A warm JVM allocates occurrence labels as it processes earlier pairs. When the literal temporal commitments differ between runs, the verifier checks the release asset SHA-256, the two source-bound captures and the commitments in both arms. It accepts a nonzero label shift only when both endpoint owner tables and every scoped local use admit the same offset, all other structure agrees, and translating each ordered program reconstructs the other program’s recorded hash. The resulting receipt at `$out/verification.json` reports literal matches and verified occurrence translations separately. Recheck an already completed run with the command below.

```sh
python3 -B "$script" verify "$out" --temporal-witnesses "$out/acgn-v3.6-temporal-witnesses.zip"
```

To exercise a genuine change in occurrence numbering, run `python3 -B "$(dirname "$script")/check_coordinates.py" "$out"`. The fixture executes the same measured pair in two fresh JVMs, warms one JVM with another natural pair, reconstructs both directions, and checks rejection of an altered temporal component. [Measured fixture](coordinate-control.json) · [Temporal capture download](https://github.com/AlexandervonWu/ACGN/releases/download/v3.6/acgn-v3.6-temporal-witnesses.zip)

The original launch timestamps, frozen inputs, application controls and producer stage outputs are preserved in [the timing receipt](../timing.json) and [its evidence archive](../timing-evidence.zip).
