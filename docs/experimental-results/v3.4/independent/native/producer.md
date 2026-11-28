## Reproduce the native measurements

Run the public five-stage experiment on the measured revision, then use its completed run manifest, augmenter index and JAR. The file `bind_scores.py` reconstructs the paid native inputs from both score arrays in that index. It resolves each reference to its source and predicate, reads each original and measured source file, restores the original reference-ID order and compares all eight fields of each reconstructed row with the historical job. The verifier checks every shard digest and the digest of the concatenated inputs.

The following commands require Python 3.10 or newer and JDK 17. Set `repo` to the measured checkout, `artifacts` to the completed five-stage output, `original` to the restored original input workspace and `fresh` to an unused output path. The original input restoration command is in the exhaustive-ranking-replay README.

```sh
python3 -B bind_scores.py --repo "$repo" --artifacts "$artifacts" \
    --baseline "$original" --output "$fresh-score-binding.json"

driver="$repo/docs/experimental-results/exhaustive-ranking-replay/reproduce/repaired-runner"
commit=$(git -C "$repo" rev-parse HEAD)
python3 -B "$driver/prepare.py" --baseline-root "$original" --run-root "$fresh" \
    --engine-jar "$artifacts/build/acgn-experiments.jar" \
    --build-receipt "$artifacts/run-manifest.json" --engine-commit "$commit" \
    --workers 29 --collector parallel-one --initial-heap-mib 160 --max-heap-mib 400 \
    --min-heap-free-ratio 40 --max-heap-free-ratio 70
python3 -B "$fresh/runner/supervise.py"
```

The public preparer assigns each new run a UUID. For the recorded v3.4 run, the admission script assigned its preregistered UUID, placed the fresh score and five-stage completion bindings in the native runner identity, then started the supervisor. The Java driver and Python supervisor are the public versions. Each native worker validates the selected predicate's source digest while preparing the endpoint. Every raw shard receipt binds its rows, execution plan, measured JAR, original input and registered runner identity. The score-authority record links that identity to the fresh augmenter output and final five-stage completion.
