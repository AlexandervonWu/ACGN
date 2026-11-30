"""Exercise the default serial runtime on a ranking whose old Fast score was 16."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys


ROOT = Path(__file__).resolve().parents[1]
STUDENT = "coursesOld/both/4Na3Kyrvzbptnqhhu_inv10.als"
REFERENCE = "coursesOld/correct/AngG4RJCPYrN4n4kr_inv10.als"
MEASURED_COMMIT = "9fadcfbc974813d947cd1a4991b407d6d638116e"
MEASURED_SOURCES = "12c816d426f56cd7f9515d5bd7273e3ac203c720b1b481f84859beb6056e0e8f"
MEASURED_JAR = "3a6d8a1c2bcb385d859acdc8dcc3ef293ddcb437032b823480561f4a5146ddec"


def verify(run):
    batch = json.loads((run / "distance_results/diagnostic-operations-distances.json").read_text())
    replay = batch["summary"]["nativeOperationReplay"]
    assert replay["matched"] == replay["attempted"] == 2, replay

    index = json.loads((run / "alloy4fun-augmented/index.json").read_text())
    student, = index["incorrectNearest"]
    assert student["relativePath"] == STUDENT, student["relativePath"]
    for engine in ("legacyCanonicalRanking", "canonicalRanking"):
        # The oracle and correct student can both be attributed to the same file.
        scores = [row["distance"] for row in student[engine]
                  if row["referenceSource"] == REFERENCE and row["referenceKind"] == "correct-student"]
        assert scores == [14], (engine, scores)

    for suite in (run / "egraph_ablation", run / "capability_benchmark/arms"):
        arms = sorted(suite.glob("*/manifest.json"))
        assert len(arms) == 7, (suite, arms)
        for path in [suite / "run-manifest.json", *arms]:
            manifest = json.loads(path.read_text())
            assert manifest["gitSha"] == MEASURED_COMMIT, (path, manifest["gitSha"])
            assert manifest["javaSourceSha256"] == MEASURED_SOURCES, (path, manifest["javaSourceSha256"])
            assert manifest["dirtyTree"] is False, path
    assert MEASURED_JAR in (run / "experiment_results_summary.md").read_text()


def main(work):
    work.mkdir(parents=True, exist_ok=False)
    dataset = work / "classified-data"
    for relative in (STUDENT, REFERENCE):
        target = dataset / relative
        target.parent.mkdir(parents=True)
        shutil.copyfile(ROOT / "classified-data" / relative, target)

    run = work / "run"
    env = os.environ.copy()
    for override in ("ACGN_PIPELINE", "ACGN_EXPERIMENT_JAR", "DISTANCE_OUTPUT", "AUGMENTED_OUTPUT",
                     "ABLATION_OUTPUT", "CAPABILITY_OUTPUT", "SERIAL_SUMMARY", "LIMIT", "SEED", "REWARD_POOL"):
        env.pop(override, None)
    env.update(DATASET=str(dataset), ACGN_RUN_ROOT=str(run), THREADS="2",
               MAX_HEAP="2g", CAPABILITY_TARGET="1")
    subprocess.run([ROOT / "scripts/run_experiments_serial.sh"], cwd=ROOT, env=env, check=True)
    verify(run)
    print("Verified the default v3.4 serial run, the 14/14 ranking and both seven-arm ablations.")


if __name__ == "__main__":
    main(Path(sys.argv[1]).resolve())
