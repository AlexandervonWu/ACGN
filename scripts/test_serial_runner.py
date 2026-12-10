"""Check runner pinning and replay a ranking whose v40 Fast score was 16."""
import argparse
import json
import os
from pathlib import Path
import shutil
import subprocess


ROOT = Path(__file__).resolve().parents[1]
DEFAULT_PIPELINE = "v3.7"
STUDENT = "coursesOld/both/4Na3Kyrvzbptnqhhu_inv10.als"
REFERENCE = "coursesOld/correct/AngG4RJCPYrN4n4kr_inv10.als"


def pins(version):
    manifest = ROOT / "scripts/pipelines" / f"{version}.env"
    lines = manifest.read_text().splitlines()
    return dict(line.split("=", 1) for line in lines if line and not line.startswith("#"))


def verify(run, pipeline, commit, release):
    expected_version = release["canonical_pipeline_version"] if release else "canonical-alloy-pipeline-v45-projected-support"
    expected_fast = release["fast_metric_version"] if release else "typed-fast-distance-v53-local-target-block-order"
    expected_certified = release["certified_metric_version"] if release else "certified-fast-rewrite-repair-distance-v36-projected-support"
    batch = json.loads((run / "distance_results/diagnostic-operations-distances.json").read_text())
    assert batch["canonicalPipelineVersion"] == expected_version, batch["canonicalPipelineVersion"]
    assert batch["fastRewriteMetricVersion"] == expected_fast, batch["fastRewriteMetricVersion"]
    assert batch["quotientMetricVersion"] == expected_certified, batch["quotientMetricVersion"]
    replay = batch["summary"]["nativeOperationReplay"]
    assert replay["matched"] == replay["attempted"] == 2, replay

    index = json.loads((run / "alloy4fun-augmented/index.json").read_text())
    assert index["canonicalPipelineVersion"] == expected_version, index["canonicalPipelineVersion"]
    assert index["quotientMetricVersion"] == expected_certified, index["quotientMetricVersion"]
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
        if pipeline == DEFAULT_PIPELINE:
            comparison = json.loads((suite / "comparison.json").read_bytes())
            assert comparison["sharedBaselineRuleSet"] == release["rule_set_version"], suite
        for path in [suite / "run-manifest.json", *arms]:
            manifest = json.loads(path.read_text())
            assert manifest["gitSha"] == commit, (path, manifest["gitSha"])
            if release:
                assert manifest["javaSourceSha256"] == release["source_sha256"], (path, manifest["javaSourceSha256"])
                assert manifest["dirtyTree"] is False, path
            if pipeline == DEFAULT_PIPELINE:
                assert manifest["ruleSetVersion"] == release["rule_set_version"], path
            if path.parent.name == "typed-slotted-port-egraph":
                assert manifest["engine"]["canonicalPipelineVersion"] == expected_version, path
    summary = (run / "experiment_results_summary.md").read_text()
    assert f"- Pipeline: `{pipeline}`" in summary and expected_version in summary
    assert expected_fast in summary and expected_certified in summary
    if release:
        for key in ("producer_commit", "jar_sha256"):
            assert release[key] in summary, (pipeline, key, summary)
    if pipeline == DEFAULT_PIPELINE:
        assert release["rule_set_version"] in summary, summary


def reject_wrong_jar(work, env):
    forged = work / "wrong.jar"
    forged.write_bytes(b"incorrect artifact")
    prepared = subprocess.run([ROOT / "scripts/prepare_measured_runtime.sh", DEFAULT_PIPELINE, forged], env=env,
                              capture_output=True, text=True)
    assert prepared.returncode != 0 and "measured JAR checksum differs" in prepared.stderr, prepared.stderr

    # The ordinary launcher also checks the JAR when reusing the default release cache.
    cache = work / "invalid-cache"
    runtime = cache / "acgn" / f"{DEFAULT_PIPELINE}-{pins(DEFAULT_PIPELINE)['producer_commit']}"
    runtime.mkdir(parents=True)
    shutil.copyfile(forged, runtime / "acgn-experiments.jar")
    checked = subprocess.run([ROOT / "scripts/run_experiments_serial.sh"],
                             env={**env, "XDG_CACHE_HOME": str(cache)}, capture_output=True, text=True)
    error = f"Cannot prepare CanDis {DEFAULT_PIPELINE} runtime: measured JAR checksum differs"
    assert checked.returncode != 0 and error in checked.stderr, checked.stderr


def reject_invalid_rule_pins(work, env):
    # Change only a scratch copy of the pin. The launcher still verifies the real cached release.
    scripts = work / "rule-pin-control" / "scripts"
    manifests = scripts / "pipelines"
    manifests.mkdir(parents=True)
    for name in ("prepare_measured_runtime.sh", "run_experiments_serial.sh"):
        shutil.copy2(ROOT / "scripts" / name, scripts / name)
    release = pins(DEFAULT_PIPELINE)
    for label, value in (("missing", None), ("empty", ""), ("different", "incorrect-rule-set")):
        values = dict(release)
        if value is None:
            del values["rule_set_version"]
        else:
            values["rule_set_version"] = value
        (manifests / f"{DEFAULT_PIPELINE}.env").write_text("".join(f"{k}={v}\n" for k, v in values.items()))
        checked = subprocess.run([scripts / "run_experiments_serial.sh"],
                                 env={**env, "ACGN_RUN_ROOT": str(work / f"rejected-{label}")},
                                 capture_output=True, text=True)
        reason = "unexpected shared ablation rule set" if value else "missing shared ablation rule set pin"
        assert checked.returncode != 0 and reason in checked.stderr, (label, checked.stderr)
        assert "1/4 CanonicalBatchTest" not in checked.stdout, label


def main(work, pipelines=(DEFAULT_PIPELINE,), check_pins=False, prepublication=False):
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
    if check_pins:
        reject_wrong_jar(work, env)
    if prepublication:
        env["XDG_CACHE_HOME"] = str(work / "cache")
        prepare = ROOT / "scripts/prepare_measured_runtime.sh"
        local_jar = os.environ.get("ACGN_PREPUBLICATION_JAR")
        if local_jar:
            subprocess.run([prepare, DEFAULT_PIPELINE, local_jar], env=env, check=True)
    for pipeline in pipelines:
        release = None if pipeline == "workspace" else pins(pipeline)
        run = work / pipeline
        run_env = {**env, "ACGN_RUN_ROOT": str(run)}
        if pipeline != DEFAULT_PIPELINE:
            run_env["ACGN_PIPELINE"] = pipeline
        subprocess.run([ROOT / "scripts/run_experiments_serial.sh"], cwd=ROOT, env=run_env, check=True)
        verify(run, pipeline, release["producer_commit"] if release else workspace_commit, release)
        if check_pins and pipeline == DEFAULT_PIPELINE:
            reject_invalid_rule_pins(work, env)
    print("Verified both scores of 14, native replay and both seven-arm studies for " + ", ".join(pipelines))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("work", type=Path)
    parser.add_argument("--prepublication", action="store_true",
                        help="run the default v3.7, historical v3.4 and workspace pipelines (optionally seeding v3.7 from ACGN_PREPUBLICATION_JAR)")
    args = parser.parse_args()
    pipelines = (DEFAULT_PIPELINE, "v3.4", "workspace") if args.prepublication else (DEFAULT_PIPELINE,)
    main(args.work.resolve(), pipelines, check_pins=True, prepublication=args.prepublication)
