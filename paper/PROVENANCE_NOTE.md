# CanDis v3.4 Paper Provenance Note

Every measurement, table, figure, and formal-verification reference in this
manuscript is pinned to **CanDis v3.4**.

## 1. Authoritative Revision and Run Identifiers

| Artifact | Identifier / Digest |
| --- | --- |
| **Measured source revision** | `9fadcfbc974813d947cd1a4991b407d6d638116e` (clean checkout, canonical pipeline v42) |
| **Experiment JAR (`acgn-experiments.jar`)** | SHA-256 `3a6d8a1c2bcb385d859acdc8dcc3ef293ddcb437032b823480561f4a5146ddec` (5,069,617 bytes) |
| **Published v3.4 evidence archive** | Commit `9551f35d0f011ef1ac2c6382eaf32574d1322ff8` (`docs/experimental-results/v3.4/`) |
| **Distribution snapshot cited by the manuscript** | Commit `dd68b772320260104f8f8c82fba7142c14dede93`. The `v3.4` tag tracks subsequent distribution fixes. |
| **Pinned `headlines.json`** | SHA-256 `a910595268bf22589cc55e8dbceb36a066fb8e831534dcdab1c4038be656155f` (`docs/experimental-results/v3.4/headlines.json`) |
| **Alloy4Fun classified corpus** | 66,080 files (30,141,317 bytes), SHA-256 `d6741fbf4c4a9b3714d012d068f84cc918052f1f55211bf4d0443b990736a689` |
| **Five-stage natural & controlled run** | UUID `b9346c8a-e9f1-49b6-a752-4cf87d686533` (OpenJDK 17.0.21.1, 16 workers, 8 GiB heap, reward pool 100, seed `55520260811`) |
| **Matched natural slot-typing run** | UUID `45683477-9f1f-463e-ba3b-3516ba21ebe9` (16 workers, 8 GiB heap) |
| **Synthetic slot-typing grid run** | UUID `1ded0756-4e92-4245-8560-8df6b23e7d88` (8 isolated JVMs × 768 MiB, 300 s deadline, seed `20261107`; 1,080-trial ledger SHA-256 `59315211f0922ee475120b6f5841da503711b7ab7d4e4a7f6d40bdbcf883f044`) |
| **Exhaustive native ranking supplement** | UUID `6429ed50-05e8-488b-a460-413a204b237e` (1,894,168 ordered witnesses; input-manifest SHA-256 `074fbe5573ccf33de100f85cc14a7d0f33c297271b933401ee061d066da99ff5`) |
| **Excluded stopped attempt** | UUID `a0a44ec5-a11f-478c-be66-367370e56ff4` (halted at 69 paired rows prior to the Pardinus concurrency fix in `9fadcfbc`; excluded from all paper metrics) |

## 2. Table and Figure Provenance Map

Archive paths below live under `docs/experimental-results/v3.4/` at commit
`9551f35d0f011ef1ac2c6382eaf32574d1322ff8`. `headlines.json` is also copied
byte-for-byte in this checkout at `docs/experimental-results/v3.4/headlines.json`.

| Paper Artifact | Section / File | Primary v3.4 Source(s) |
| --- | --- | --- |
| **Table 1** (`tab:eval-effectiveness`): Natural effectiveness & controlled capabilities | §5.5 (`eval_compressed.tex`) | `headlines.json` (`armStats`, `armZeroCounts`, `capabilityPairs`); `seven-arm-run.md`; `capability-run.md`; `capability.json` |
| **Table 2** (`tab:eval-runtime`): Natural-ablation runtime & memory (7 arms) | §5.7 (`eval_compressed.tex`) | `headlines.json` (`armStats`); `seven-arm-run.md` |
| **Figure 3** (`fig:distance-coverage`): Nearest-reference coverage | §5.3 (`figures/repair-coverage.pdf`) | Byte-identical copy of `repair-coverage.pdf` (SHA-256 `918b9588978f357b6f5488f01f602dbc5b05f4f1546266dd29a177668e0ad2fb`); tabulated in `repair-coverage.csv` and `headlines.json` (`nearest`) |
| **Figure 4** (`fig:synthetic-grid`): Synthetic completions & engine speedup | §5.6 (`figures/completion-grid.pdf`, `figures/engine-speedup-surface.pdf`) | Byte-identical copies of `synthetic/plots/completion-grid.pdf` (`7f5baf2af065...`) and `synthetic/plots/engine-speedup-surface.pdf` (`48608dd1967d...`); backed by `synthetic/trials.jsonl.gz` and `synthetic/summary.json` |
| **Tables A.1–A.2** (`tab:lean-correspondence`, `tab:lean-remaining`): Lean 4.33.0 theorem maps | Appendix A (`appendix_formal.tex`) | `paper-claims/formal/TypedSlottedEGraphsPaper/` (146 active units, `tcb-manifest.json`), `docs/slot-typing-ablation/`, `docs/distance-parity-20261107/`, `docs/section3-repair-audit/formal/` at `9fadcfbc` / `v3.4` |
| **Table B.1** (`tab:engine-boundary`): Pipeline variant definitions | Appendix B.1 (`appendix_eval.tex`) | `seven-arm-run.md`; `canonical-run.md` |
| **Figures B.1–B.3** (`fig:scoped-by-invariant*`): Per-invariant pool reduction | Appendix B.2 (`figures/forms-by-invariant.pdf`) | Byte-identical copy of `forms-by-invariant.pdf` (SHA-256 `272456e58d8f3df3a41190444c3908388383890ce7cfa4b0325b065e1b950f2b`); backed by `correct-pools.csv` |
| **Table B.2** (`tab:compact`): Larger-endpoint representation sizes | Appendix B.3 (`tables/tab_representation_sizes.tex`) | `headlines.json` (`pairedSummary`); `canonical-run.md` |
| **Table B.3** (`tab:truth_metrics`): 17-problem truth-pool consolidation | Appendix B.3 (`tables/tab_truth_pools.tex`) | `correct-pools.csv`; `headlines.json` (`correctPools`) |
| **Table B.4** (`tab:distance-summary`): Paired/nearest means & radius coverage | Appendix B.3 (`tables/tab_distance_summary.tex`) | `headlines.json` (`pairedSummary`, `nearest`); `canonical-run.md`; `augmenter-run.md`; `repair-coverage.csv` |
| **Table B.5** (`tab:ablation-natural`): Complete seven-arm natural ablation | Appendix B.4 (`tables/tab_natural_ablation.tex`) | `headlines.json` (`armStats`); `seven-arm-run.md` |
| **Table B.6** (`tab:capability-benchmark`): 11-family controlled capability suite | Appendix B.4 (`tables/tab_capability_benchmark.tex`) | `capability-run.md`; `capability.json` |
| **Table B.7** (`tab:typing-ablation`): Natural slot typing & synthetic grid by $N$ | Appendix B.5 (`tables/tab_slot_typing.tex`) | `slot-typing-run.md`; `headlines.json` (`synthetic`); `synthetic/summary.json` |
| **Figure B.4** (`fig:synthetic-wall-surface`): Synthetic wall-time speedup | Appendix B.5 (`figures/wall-speedup-surface.pdf`) | Byte-identical copy of `synthetic/plots/wall-speedup-surface.pdf` (`1527804c4e7c...`) |
| **Classroom `inv6` fixed-command example** | §5.4 (`eval_compressed.tex`) | `classroom-example.json` (refs `192` / `193`, structural distance 7 in both arms, `fiber` rule, native `UNSAT`) |
| **Exhaustive native replay & cross-run check** | §5.3, Appendix A & B (`eval_compressed.tex`, `appendix_formal.tex`, `appendix_eval.tex`) | `independent/native/README.md`, `independent/native-comparison/summary.json`, `temporal-analysis/verified-temporal/summary.json`, and `headlines.json` (`freshNativeRanking`, `acrossNativeReleases`, `historicalNativeReplay`, `freshHistoricalPaidGate`) |

## 3. Verification

- **Archive integrity (from a checkout of `9551f35d`):**
  `python3 -B docs/experimental-results/v3.4/verify.py --repo .`
- **Repository headline consistency (from this checkout):**
  `python3 scripts/render_v34_headlines.py`
- **Paper build:**
  `sh paper/build.sh`
