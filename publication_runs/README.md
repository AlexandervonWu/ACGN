# Historical publication runs

The run directories retain the original reports, command plans and checksum
inventories. To reproduce a historical run with the exact producer JAR or
compiled Lean objects named in its records, run this from the repository root.

```sh
python3 scripts/restore_java_artifacts.py --historical
```

The helper restores the six archived producer JARs, the two archived Lean
objects and the archived certificate-verifier build. It checks the restored
files against the artifacts recorded in the [preserved revision](https://github.com/AlexandervonWu/ACGN/tree/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25).
For a fresh build of the standalone verifier, run `scripts/build_certificate_verifier.sh`.
