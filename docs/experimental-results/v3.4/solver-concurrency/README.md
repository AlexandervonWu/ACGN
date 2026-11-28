# Reward computation in the first v3.4 attempt

The first candidate, `01cf669c`, stopped during CanonicalBatchTest. The preserved ledger contains 69 complete rows and part of the next row. One reward calculation threw a Java exception on a classroom predicate. The two structural paths had already agreed on its distance of 21. All published measurements come from the new run, starting with a fresh output directory.

Pardinus 6.2.0 shared one mutable root variable set among Boolean translators. Multiple reward workers could therefore write to the same set while solving independent Alloy models. In the repaired build, `9fadcfbc`, each translator owns its root. Child scopes still enumerate their own variables and refer back to their parent. The repair preserves all six public method signatures. The existing 16-worker test now also checks that variables never cross from one translator into another. Its 32 reward assertions passed.

The compressed partial ledger preserves the interrupted producer's original bytes. The source-bound result from the new 16-worker CanonicalBatchTest includes both rewards, the native operation verdict, the measured distance and the hash of the full batch output. [Resolved comparison](resolved-row.json) · [Independent recount](summary.json)

From this directory, the following command checks the archived records against the repository's measured Git objects.

```sh
python3 -B verify.py --repo /path/to/ACGN
```

Add `--fresh-batch /path/to/diagnostic-operations-distances.json` to recheck the selected row directly in the original complete batch.
