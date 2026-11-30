"""Check the measured JAR and the workspace build on a ranking whose v40 Fast score was 16."""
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
CANONICAL_VERSION = "canonical-alloy-pipeline-v42-guarded-image-membership"


def verify(run, pipeline, commit):
    batch = json.loads((run / "distance_results/diagnostic-operations-distances.json").read_text())
    assert batch["canonicalPipelineVersion"] == CANONICAL_VERSION, batch["canonicalPipelineVersion"]
    replay = batch["summary"]["nativeOperationReplay"]
    assert replay["matched"] == replay["attempted"] == 2, replay

    index = json.loads((run / "alloy4fun-augmented/index.json").read_text())
    assert index["canonicalPipelineVersion"] == CANONICAL_VERSION, index["canonicalPipelineVersion"]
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
            assert manifest["gitSha"] == commit, (path, manifest["gitSha"])
            if pipeline == "v3.4":
                assert manifest["javaSourceSha256"] == MEASURED_SOURCES, (path, manifest["javaSourceSha256"])
                assert manifest["dirtyTree"] is False, path
            if path.parent.name == "typed-slotted-port-egraph":
                assert manifest["engine"]["canonicalPipelineVersion"] == CANONICAL_VERSION, path
    summary = (run / "experiment_results_summary.md").read_text()
    assert f"- Pipeline: `{pipeline}`" in summary and CANONICAL_VERSION in summary
    if pipeline == "v3.4":
        assert MEASURED_JAR in summary


def main(work):
    work.mkdir(parents=True, exist_ok=False)
    dataset = work / "classified-data"
    for relative in (STUDENT, REFERENCE):
        target = dataset / relative
        target.parent.mkdir(parents=True)
        shutil.copyfile(ROOT / "classified-data" / relative, target)

    env = os.environ.copy()
    for override in ("ACGN_PIPELINE", "ACGN_EXPERIMENT_JAR", "DISTANCE_OUTPUT", "AUGMENTED_OUTPUT",
                     "ABLATION_OUTPUT", "CAPABILITY_OUTPUT", "SERIAL_SUMMARY", "LIMIT", "SEED", "REWARD_POOL"):
        env.pop(override, None)
    env.update(DATASET=str(dataset), THREADS="2", MAX_HEAP="2g", CAPABILITY_TARGET="1")
    workspace_commit = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=ROOT, text=True).strip()
    for pipeline, run, commit in (("v3.4", work / "run", MEASURED_COMMIT),
                                  ("workspace", work / "workspace", workspace_commit)):
        env["ACGN_RUN_ROOT"] = str(run)
        if pipeline == "workspace":
            env["ACGN_PIPELINE"] = pipeline
        subprocess.run([ROOT / "scripts/run_experiments_serial.sh"], cwd=ROOT, env=env, check=True)
        verify(run, pipeline, commit)
    print("Both the measured JAR and the workspace build used v42 in all four stages and ranked the witness 14/14.")


if __name__ == "__main__":
    main(Path(sys.argv[1]).resolve())
