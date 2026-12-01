# Reproduce the CanDis v3.6 preview

The five-stage run uses the 66,080-file Alloy4Fun tree, the synthetic slot-typing grid and the dependency JARs committed with the producer. It enrolls 61,598 student predicate pairs and measures Fast and Certified scores for 1,894,168 positive ranking comparisons. The ordered native ranking traces cover the separately enrolled controls and focused fixtures. The exhaustive native ranking census has status `NOT_RUN`.

## Verify the distributed evidence

Set `bundle` to the directory containing this release's `SHA256SUMS` and `reproduction/`. These commands read packaged rows and independently reconstruct the reported changes.

```sh
python3 -B "$bundle/reproduction/preview-evidence.py" verify --bundle "$bundle" --git-roundtrip
```

The verifier checks the complete scalar ledger against the six SHA-256-pinned v3.5 files. Each submission must have its original complete set of eligible reference IDs. It checks each Fast and Certified score, every changed-score row, changes to the best score and changes to the complete set of nearest references. The zero-change case has an empty delta ledger. It also reconstructs the three natural per-identity deltas from the compact source rows. The original headline's `prior-comparison/` uses v3.4 as its baseline. The new `comparison-v3.5/` uses the v3.5 release.

The published bundle includes both the overview and `ranking-timing.json`. Sealing and verification decompress the three full augmenter logs, check each reported timer, worker count and ranking workload against the original lines, and check the scalar parity receipts. The preview clock is also bound to the final run manifest and the archived supervisor interval. The earlier clocks use the SHA-256 commitments from their completed runs. The timing verifier’s negative controls can be rerun with `python3 -B "$bundle/reproduction/test_timing.py" --bundle "$bundle"`.

The focused verifier opens the actual ordered native programs, scores and check flags. For temporal rows it checks both ordered block lists and their effects. It preserves the aliases between occurrence counters when comparing programs from different JVMs. For the 954 supplemental directions it compares each previous v48 match with the corresponding current score vectors and ordered-program SHA-256. The graph holdout baselines come from `focused/supplement/reproduction/`, and the original 60-direction rigid capture and 512-direction off-grid baseline are in `reproduction/supplement-v48/`. The ten Lean sources, compiler version, proof logs and axiom reports are under `lean/`. To replay the proofs and check the complete headline against the producer checkout, use the following command after preparing that checkout.

```sh
python3 -B "$bundle/reproduction/preview-evidence.py" verify \
  --bundle "$bundle" --source "$producer" --lean --git-roundtrip
```

The `--source` check reads the complete corpus and invokes the pinned headline verifier. The optional proof run requires elan and the `leanprover/lean4:v4.35.0` toolchain. The Lean theorems concern the included formal models. The native rows record the two Java implementations on the enrolled examples. Cohorts overlap, so adding their denominators would overstate distinct native coverage.

## Rebuild and run on a Linux host

Use a full Git clone with the following commits available. The preview source is `8361da8fe97a4efcc0d932bf553b43f8466f7a26`. The historical input registry is in `e618529d7105c8bc0af148062a0972f0f46931e6`, and it points to 57 Git blobs from `9551f35d0f011ef1ac2c6382eaf32574d1322ff8`. Keep the evidence bundle outside the detached source checkout. The measured supervisor requires clean source and corpus trees, including untracked files.

The recorded Java build used Ubuntu OpenJDK 17.0.21.1. Use matching `javac`, `jar`, and `java` on PATH. The expected JAR SHA-256 is `4e02133f91e5ad398a3f4f2a411e5f514f3faaa8512325a39fc82492855c0fea`. A different compiler build or JAR tool can change bytecode or the embedded creator string. The experimental drivers require Linux, Bash, Git, the repository dependency JARs, a POSIX filesystem, GNU time, and Python 3.11 or newer both on PATH and at `/usr/bin/python3`. For figures, supply a Python executable with Matplotlib and NumPy installed. The measured plotting environment used Matplotlib 3.10.9 and NumPy 1.24.3.

First set `clone` to a full release clone, `producer` to a new checkout path, `run` to a new directory under an existing parent, and `plot_python` to the plotting interpreter. Then run the following commands.

```sh
git -C "$clone" worktree add --detach "$producer" 8361da8fe97a4efcc0d932bf553b43f8466f7a26
python3 -B "$bundle/reproduction/preview-evidence.py" prepare \
  --source "$producer" --output "$run" --plot-python "$plot_python"
```

Preparation retrieves and verifies the 57 historical controls, the six v3.5 comparison files, the three dataset/dependency trees, the original v3.5 supervision and audit scripts, and the preview launch/comparison drivers. It compiles 650 Java sources outside the checkout and checks the resulting JAR against the measured SHA-256. To use an existing byte-identical JAR, add `--jar /path/to/acgn-experiments.jar`. To check historical inputs alone, add `--check-inputs`.

The measured supervisor contains an absolute path for the plotting interpreter. The portable preparer substitutes the supplied executable in that single argument and records the measured and local script digests in `headline/preflight/portable-host.json`. It keeps the measured supervisor in the published `run/` evidence. Run IDs, manifest timestamps, absolute paths, plots and elapsed times can vary across hosts. The measured scalar and native coverage checks use the enrolled identities and scores.

The supervisor requires at least 18 GiB of available host memory at startup, 32 GiB free on the run volume and 10 GiB free on the source volume. The systemd launcher sets a 12 GiB service limit, 10 GiB high-water mark and zero swap for the service. The natural stages request 16 workers with an 8 GiB JVM heap. The synthetic grid uses 8 workers. On a host with a user systemd manager, run the packaged launcher and follow the unit it prints.

```sh
"$run/headline/launch-service.sh"
```

For a foreground run under equivalent resource limits, execute the same underlying driver.

```sh
"$run/headline/start.sh" \
  "$(cat "$run/headline/preflight/candidate.commit")" \
  "$(cat "$run/headline/preflight/candidate.jar.sha256")"
```

The completed outputs are `headline/completion.json`, `headline/verification/result.json`, `headline/compact/` and `headline/comparison-v3.5/`. The release records the complete generated scalar ledger, the measured v3.5 baseline, and the full set of release-specific changes. To rerun the nine focused Java tests and two focused Python suites from the registered source, use `scripts/run_focused_binder_regression.sh` in the producer checkout. The additional 382 graph holdouts have their own enrolled sources and replay command in `focused/supplement/reproduction/README.md`.

## Assemble a completed publication

The maintainer can collect completed native fixtures and their Lean receipts from the recorded laboratory layout before the five-stage study finishes. `capture-focused` writes an independent inventory and exact per-cohort counts. `pack` checks those bytes again and only accepts a completed, independently audited preview headline from the pinned producer. The existing files remain usable while a new capture or package is assembled in a temporary sibling directory.

```sh
python3 -B preview-evidence.py capture-focused \
  --experiment "$experiment" --source "$producer" --output "$focused"
python3 -B preview-evidence.py pack --headline "$run/headline" \
  --source "$producer" --focused "$focused" --output "$bundle"
```

The resulting directories are `headline/`, `comparison-v3.5/`, `baseline-v3.5/`, `focused/`, `lean/`, `run/` and `reproduction/`. The top-level `verification.json` contains the recount, `scope.json` identifies the excluded exhaustive native ranking census, and `SHA256SUMS` covers every other file recursively. Text conversion is disabled for these measured bytes. The Git check exercises a separate temporary index with automatic CRLF conversion enabled. The publisher adds the overview and timing receipt, then runs both commands below. Sealing rejects changes to already enrolled evidence.

```sh
python3 -B "$bundle/reproduction/preview-evidence.py" seal --bundle "$bundle"
python3 -B "$bundle/reproduction/preview-evidence.py" verify --bundle "$bundle" --git-roundtrip
```
