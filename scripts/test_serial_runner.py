"""Check runtime pins, paired normalization and the ranking of a two-file fixture."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess


ROOT = Path(__file__).resolve().parents[1]
DEFAULT_PIPELINE = "v3.8.5"
ORDERED_RELEASES = (DEFAULT_PIPELINE, "v3.8.4", "v3.8.3", "v3.8.2", "v3.8")
CANONICAL_VERSION = "canonical-alloy-pipeline-v46-predicate-rules"
FAST_VERSION = "typed-fast-distance-v54-predicate-rules"
CERTIFIED_VERSION = "certified-fast-rewrite-repair-distance-v37-predicate-rules"
COMPARISON_VERSION = "fixed-command-source-v2-predicate-rules"
REFERENCE_PROOF = "RESIDUAL:cca8428f8ed621010518f87ae0e3e43856b4c0e60cd9d5c07a0879aab0a1fecb"
STUDENT_KEY = "87b9a19866c63d22af260629bddb786b3f88e590ec9e5323c9e36d2dbaa8a1f6"
SHARED_KEY = "8827a53fca6b9501407b2b70dacc8703d27f9228d454d85732e98498d9d60bd1"
MEASURED_LIBS = ("AlloyASG-Release.jar", "slf4j-simple-2.0.20.jar", "commons-cli-1.11.0.jar",
                 "json-java.jar", "slf4j-api-2.0.20.jar", "AlloyParser.jar", "AlloyASG.jar", "alloy.jar")
STUDENT = "coursesOld/both/4Na3Kyrvzbptnqhhu_inv10.als"
REFERENCE = "coursesOld/correct/AngG4RJCPYrN4n4kr_inv10.als"


def pins(version):
    manifest = ROOT / "scripts/pipelines" / f"{version}.env"
    lines = manifest.read_text().splitlines()
    return dict(line.split("=", 1) for line in lines if line and not line.startswith("#"))


def verify_normalized_fixture(run, batch):
    """The correct student and oracle must share a structural form before command comparison."""
    scores = {STUDENT: 14, REFERENCE: 0}
    seen = set()
    for row in batch["results"]:
        path = row["relativePath"]
        assert path in scores and path not in seen, path
        seen.add(path)
        correct = path == REFERENCE
        left_key = SHARED_KEY if correct else STUDENT_KEY
        expected_rules = [REFERENCE_PROOF] if correct else []
        assert row["distance"] == row["legacyCanonicalDistance"] == scores[path], path
        assert row["leftRootRules"] == row["jointRootRules"] == expected_rules and not row["rightRootRules"], path
        assert (row["leftStructuralKey"], row["rightStructuralKey"]) == (left_key, SHARED_KEY), path
        decision, = row["commandComparisons"]
        assert decision["comparisonVersion"] == COMPARISON_VERSION and decision["rules"] == expected_rules, decision
        assert decision["comparisonDistance"] == scores[path] and decision["equivalent"] is correct, decision
        assert decision["native"] == ("UNSAT" if correct else "NOT_RUN"), decision
        assert decision["basis"] == ("FIXED_COMMAND_RULE" if correct else "STRUCTURAL_DISTANCE"), decision
        assert (decision["leftCanonicalKey"], decision["rightCanonicalKey"]) == (left_key, SHARED_KEY), decision
    assert seen == scores.keys(), seen

    directory = run / "alloy4fun-augmented"
    pooled, = map(json.loads, (directory / "default_correct_pool_equivalences.jsonl").read_text().splitlines())
    assert pooled["comparisonVersion"] == COMPARISON_VERSION, pooled
    assert pooled["structuralZero"] and pooled["equivalent"] and pooled["native"] == "UNSAT", pooled
    assert pooled["rules"] == pooled["structuralRules"] == [REFERENCE_PROOF], pooled
    assert all(pooled[side + kind + "Key"] == SHARED_KEY
               for side in ("left", "right") for kind in ("Structural", "Canonical")), pooled
    counts = json.loads((directory / "default_correct_pool_counts.json").read_bytes())
    pool, = counts["pools"]
    assert pool["references"] == 2 and pool["pairs"] == pool["ruleMatches"] == 1, pool
    for field in ("structuralClasses", "normalizedStructuralClasses", "commandScopedComponents"):
        assert counts[field] == pool[field] == 1, field
    form, = map(json.loads, (directory / "default_correct_pool_forms.jsonl").read_text().splitlines())
    assert hashlib.sha256(form["stableForm"].encode("utf-8")).hexdigest() == form["digest"] == SHARED_KEY
    for field in ("structuralMembers", "canonicalMembers"):
        assert len(form[field]) == 2 and {r["name"] for r in form[field]} == {"inv10_oracle", "inv10_correct_0"}
        assert all(r["source"] == REFERENCE and r["digest"] == SHARED_KEY for r in form[field])


def verify(run, pipeline, commit, release):
    expected_version = release["canonical_pipeline_version"] if release else CANONICAL_VERSION
    expected_fast = release["fast_metric_version"] if release else FAST_VERSION
    expected_certified = release["certified_metric_version"] if release else CERTIFIED_VERSION
    batch = json.loads((run / "distance_results/diagnostic-operations-distances.json").read_text())
    assert batch["canonicalPipelineVersion"] == expected_version, batch["canonicalPipelineVersion"]
    assert batch["fastRewriteMetricVersion"] == expected_fast, batch["fastRewriteMetricVersion"]
    assert batch["quotientMetricVersion"] == expected_certified, batch["quotientMetricVersion"]
    replay = batch["summary"]["nativeOperationReplay"]
    assert replay["matched"] == replay["attempted"] == 2, replay

    if pipeline in (*ORDERED_RELEASES, "workspace"):
        if release:
            assert release["comparison_version"] == COMPARISON_VERSION
        verify_normalized_fixture(run, batch)

    index = json.loads((run / "alloy4fun-augmented/index.json").read_text())
    if pipeline in ORDERED_RELEASES:
        assert index["maximumHeapBytes"] == 896 * 1024**2, index["maximumHeapBytes"]
    assert index["canonicalPipelineVersion"] == expected_version, index["canonicalPipelineVersion"]
    assert index["quotientMetricVersion"] == expected_certified, index["quotientMetricVersion"]
    student, = index["incorrectNearest"]
    assert student["relativePath"] == STUDENT, student["relativePath"]
    for engine in ("legacyCanonicalRanking", "canonicalRanking"):
        # The oracle and correct student can both be attributed to the same file.
        scores = [row["distance"] for row in student[engine]
                  if row["referenceSource"] == REFERENCE and row["referenceKind"] == "correct-student"]
        assert scores == [14], (engine, scores)
        if pipeline in (*ORDERED_RELEASES, "workspace"):
            assert len(student[engine]) == 2 and {r["referenceKind"] for r in student[engine]} == {"correct-student", "oracle"}
            assert all(r["referenceSource"] == REFERENCE and r["distance"] == 14 for r in student[engine]), student[engine]

    for suite in (run / "egraph_ablation", run / "capability_benchmark/arms"):
        arms = sorted(suite.glob("*/manifest.json"))
        assert len(arms) == 7, (suite, arms)
        if pipeline in ORDERED_RELEASES:
            for arm in arms:
                command = arm.with_name("process.time").read_text().split(" -cp ", 1)[1]
                cp = command.split(" is.fivefivefive.CanDis.EGraphAblationStudy ", 1)[0]
                names = [Path(item).name for item in cp.split(os.pathsep)]
                assert names == ["acgn-experiments.jar", *MEASURED_LIBS], (arm, names)
        if release and "rule_set_version" in release:
            comparison = json.loads((suite / "comparison.json").read_bytes())
            assert comparison["sharedBaselineRuleSet"] == release["rule_set_version"], suite
        for path in [suite / "run-manifest.json", *arms]:
            manifest = json.loads(path.read_text())
            assert manifest["gitSha"] == commit, (path, manifest["gitSha"])
            if release:
                assert manifest["javaSourceSha256"] == release["source_sha256"], (path, manifest["javaSourceSha256"])
                assert manifest["dirtyTree"] is False, path
            if release and "rule_set_version" in release:
                assert manifest["ruleSetVersion"] == release["rule_set_version"], path
            if path.parent.name == "typed-slotted-port-egraph":
                assert manifest["engine"]["canonicalPipelineVersion"] == expected_version, path
    summary = (run / "experiment_results_summary.md").read_text()
    assert f"- Pipeline: `{pipeline}`" in summary and expected_version in summary
    assert expected_fast in summary and expected_certified in summary
    assert "- Ranking heap cap: `896m`" in summary
    if release:
        for key in ("producer_commit", "jar_sha256"):
            assert release[key] in summary, (pipeline, key, summary)
        for key in ("rule_set_version", "comparison_version"):
            if key in release:
                assert release[key] in summary, (pipeline, key, summary)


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


def reject_invalid_version_pins(work, env):
    # Change only a scratch copy of the pin. The launcher still verifies the real cached release.
    scripts = work / "rule-pin-control" / "scripts"
    manifests = scripts / "pipelines"
    manifests.mkdir(parents=True)
    for name in ("prepare_measured_runtime.sh", "run_experiments_serial.sh"):
        shutil.copy2(ROOT / "scripts" / name, scripts / name)
    release = pins(DEFAULT_PIPELINE)
    labels = {
        "canonical_pipeline_version": ("canonical_pipeline_version", "engine versions"),
        "fast_metric_version": ("fast_metric_version", "engine versions"),
        "certified_metric_version": ("certified_metric_version", "engine versions"),
        "rule_set_version": ("shared ablation rule set", "shared ablation rule set"),
        "comparison_version": ("command comparison", "command comparison"),
    }
    for key, (missing, different) in labels.items():
        for label, value in (("missing", None), ("empty", ""), ("different", "incorrect-version")):
            values = dict(release)
            if value is None:
                del values[key]
            else:
                values[key] = value
            (manifests / f"{DEFAULT_PIPELINE}.env").write_text("".join(f"{k}={v}\n" for k, v in values.items()))
            run = work / f"rejected-{key}-{label}"
            checked = subprocess.run([scripts / "run_experiments_serial.sh"],
                                     env={**env, key: release[key], "ACGN_RUN_ROOT": str(run)},
                                     capture_output=True, text=True)
            reason = f"unexpected {different}" if value else f"missing {missing} pin"
            assert checked.returncode != 0 and reason in checked.stderr, (key, label, checked.stderr)
            assert "1/4 CanonicalBatchTest" not in checked.stdout, (key, label)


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
    env.update(DATASET=str(dataset), THREADS="1", MAX_HEAP="768m", AUGMENTER_HEAP="896m", CAPABILITY_TARGET="1")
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
            reject_invalid_version_pins(work, env)
    print("Verified paired normalization, ranking scores, native replay and both seven-arm studies for " + ", ".join(pipelines))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("work", type=Path)
    parser.add_argument("--prepublication", action="store_true",
                        help="run the default v3.8.5, historical v3.8.4, v3.8.3, v3.8.2, v3.8, v3.7 and v3.4, and workspace pipelines (optionally seeding v3.8.5 from ACGN_PREPUBLICATION_JAR)")
    args = parser.parse_args()
    pipelines = (*ORDERED_RELEASES, "v3.7", "v3.4", "workspace") if args.prepublication else (DEFAULT_PIPELINE,)
    main(args.work.resolve(), pipelines, check_pins=True, prepublication=args.prepublication)
