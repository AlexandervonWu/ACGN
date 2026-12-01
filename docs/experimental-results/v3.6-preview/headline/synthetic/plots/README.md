# Final Synthetic Typed/Untyped Grid

Run: `ee5c55b4-1974-4b8c-b0bc-a6d64567c019`. Complete matched cells: 44/54.

The primary z-axis is mean log10(untyped/typed engine elapsed time) for the same predicate. Positive means typed faster; z=1 means 10x. Engine timing includes adaptation and representation, not startup/parsing. The secondary figure includes startup/parsing/output. These are concurrent elapsed times, not worker CPU times.

Five generated paired shapes per cell are input replicates, not five independent reruns. All ten predicate measurements must succeed in both arms for a cell to enter the surface. Only adjacent measured cells are joined; no fabricated curves cross missing cells. Success-only median/P95, success rates, and censored statuses remain in cells.csv.

![Engine speedup surface](engine-speedup-surface.png)

![Completion grid](completion-grid.png)

Raw evidence: `/home/augustus/.local/state/acgn-experiments/v3.6-preview-headline-8361da8fe97a/headline/run/artifacts/slot-typing-synthetic`. Source hashes are in surface-data.json.
