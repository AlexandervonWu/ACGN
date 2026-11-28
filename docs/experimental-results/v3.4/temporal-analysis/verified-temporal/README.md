# Temporal commitments across releases

Of 1,894,168 ordered native comparisons, 1,893,972 commitments matched the prior archive byte for byte. 196 differed. The source-bound temporal verifier reconstructed both archived digests for 196 changed comparisons. The number of unexplained differences was 0.

Each reconstruction starts with a fresh cold-JVM observation of the measured v3.4 JAR. The verifier checks both edit programs, their distances and block counts, each source-owner table, and the corresponding historical cold observation. It changes only the recorded local variable occurrence numbers and verifies the literal commitment for each arm.

Run the evidence checker from this directory with the repository, fresh native archive and cross-release comparison directories.

```sh
python3 -B verify.py --repo "$repo" --archive "$archive" --comparison "$comparison" --package .
```
