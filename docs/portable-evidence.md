# Reading the portable v3.8.2 evidence

The experiments used commit `82fe2c72`. The earlier v3.8.2 checkout
`cca0f33c` contains the original records and compiler checks. The relative
paths in this checkout describe the layout of the recorded runs. Some inputs
and working directories were external to the repository.

- Repository files use paths from the checkout root.
- `worktrees/<name>/ACGN` identifies another checkout. Distinct names keep
  historical producer revisions separate.
- `runs/`, `storage/ACGN/` and `storage/experiments/` distinguish run state,
  the older experiment volume and the later bulk store. Other paths such as
  tool environments and run directories are relative to the original workspace.
- `workstation` denotes the local host. Archive owner names were cleared.
  Platform information, execution limits and historical volume checks remain
  part of the record.

The software ZIP and results ZIP have their own inventories. This repository
also contains eight historical archives managed by Git LFS. Run `git lfs pull`
to materialize those archives before validating their contents.

## Checking the records

SHA-256 delivery inventories describe the portable files. References to original
executions, approvals and inputs in the historical receipts still refer to the
bytes used at that time. Use the original revision to reproduce those checks.
No measurements were repeated to make this copy.

For v3.7 and v3.8, CI pins the Git trees of both the original evidence and the
portable copy. It verifies the current inventory and then performs the scientific
recount at the original producer revision. In a full Git checkout, run

```bash
bash scripts/verify_portable_evidence.sh v3.7 02184e95d7617013dcdc5fd1823f91715d44f8c6
bash scripts/verify_v38_release.sh
```

The first command checks the two v3.7 trees and the portable inventory.
The second also runs the v3.8 recount. For the v3.7 recount, run
`python3 -B docs/experimental-results/v3.7/verify.py --repo .` in a separate
checkout of `02184e95d7617013dcdc5fd1823f91715d44f8c6`.

## Local tools and external inputs

The archived v3.7 and v3.8 run settings accept `ACGN_HISTORY_REPO` and
`ACGN_HISTORY_MOUNT`. The defaults are the repository and a sibling
`storage` directory. These historical supervisors still check the recorded
mount identity. The offline verifiers above require no experiment drive.

For repair studies, `ACGN_AIX_ROOT` and `ACGN_TAR_ROOT` select the external
AIx and TAR projects. Their defaults are `../AIx` and `../lp_baselines/TAR`
relative to the checkout. Use `ACGN_RL_PYTHON` for a specific Python environment.
For Section 3 assurance, supply `ARTIFACT_REPAIR_PROMPT.md` in the repository
root or set `SECTION3_GOVERNING_PROMPT` to the external file.
