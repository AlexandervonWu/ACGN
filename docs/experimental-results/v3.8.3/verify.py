"""Check runtime pins, cross-run totals, and the independent control receipts."""
import hashlib
import json
import statistics
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]


def check(condition, why):
    if not condition:
        raise ValueError(why)


def load(path):
    return json.loads((HERE / path).read_bytes())


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def pins(version):
    path = ROOT / f"scripts/pipelines/{version}.env"
    return dict(line.split("=", 1) for line in path.read_text().splitlines() if "=" in line)


def verify():
    before, after = pins("v3.8.2"), pins("v3.8.3")
    audit = load("regression.json")
    receipt = load("headline/run-receipt.json")
    natural = load("headline/independent/natural.json")
    grid = load("headline/independent/grid.json")
    ranking = load("headline/independent/ranking.json")
    scalar = load("reference-scalars/summary.json")
    versions = load("headline/reproduction/plan.json")["versionPins"]["candidate"]
    old, new = audit["runs"]
    for identity, release in [(old, before), (new, after)]:
        check(identity["commit"] == release["producer_commit"] and identity["jar"] == release["jar_sha256"],
              "Wrong comparison producer")
    check(receipt["git"]["commit"] == new["commit"] and receipt["experimentJar"]["sha256"] == new["jar"]
          and receipt["runId"] == new["runId"] == scalar["producer"]["runId"]
          and receipt["dataset"]["sha256"] == audit["datasetSha256"]
          and receipt["source"]["sha256"] == after["source_sha256"]
          and sha(ROOT / "lib/dependencies.json") == after["dependency_manifest_sha256"], "Receipt identity")
    check(versions == dict(canonicalPipelineVersion=after["canonical_pipeline_version"],
                           quotientMetricVersion=after["certified_metric_version"],
                           fastRewriteMetricVersion=after["fast_metric_version"],
                           comparisonVersion=after["comparison_version"], ruleSetVersion=after["rule_set_version"]),
          "Version mismatch")
    for name, key, source in (("egraph_ablation", "ablation", "natural-seven-arm"),
                              ("capability_benchmark/arms", "capability", "capability-seven-arm"),
                              ("slot-typing-natural", "naturalSlottedTyping", "natural-slot-typing")):
        runs = {r["engine"]: r for r in load(f"headline/{source}.json")["runs"]}
        check(audit[name].keys() == natural[key].keys() == runs.keys(), name)
        for arm, rec in audit[name].items():
            check(rec["changedValues"] == 0
                  and natural[key][arm] == dict(pairs=rec["rows"], correctZeros=rec["zeros"],
                                                distanceSum=rec["distanceSum"])
                  and rec["wallSeconds"][1] == runs[arm]["processElapsedSeconds"]
                  and rec["engineCpuSeconds"][1] == runs[arm]["engineCpuNanos"] / 1e9, (name, arm))
    paired = audit["paired"]
    check(paired["native"] == {"MATCHED": natural["pairedNativeMatched"]}
          and paired["rows"] == natural["pairedNativeMatched"] == 61598
          and paired["distanceSum"] == natural["ablation"]["canonical"]["distanceSum"]
          and paired["zeros"] == natural["pairedByStatus"]["CORRECT"]
          and paired["changedValues"] == audit["ranking"]["changedValues"] == 0
          and audit["ranking"]["orderedScores"] == ranking["referenceScores"]
          and audit["ranking"]["nearestDistanceSum"] == load("comparison-reduction/summary.json")["comparisons"]["nearestSum"],
          "Changed paired or ranking totals")
    synthetic = audit["synthetic"]
    check(sum(synthetic.get("recovered_" + arm, 0) for arm in grid["current"]) + synthetic["retained"]
          == grid["observations"] == 1080 and synthetic["companionPairs"] == 540, "Grid totals")
    for arm, counts in grid["current"].items():
        check(counts["successes"] == synthetic[arm] == 540, arm)
    for path, digest in scalar["readers"].items():
        check(sha(ROOT / path) == digest, path)
    for path, key in (("temporal-controls/outcomes.tsv", "temporalSha256"),
                      ("reference-scalars/reference-catalog.tsv", "catalogSha256"),
                      ("reference-scalars/scores.tsv.gz", "scoresSha256"),
                      ("comparison-reduction/oracle.tsv", "oracleSha256")):
        check(sha(HERE / path) == scalar[key], path)
    check(scalar["status"] == "VERIFIED" and scalar["disagreements"] == 0
          and scalar["directZeros"] == ranking["structuralRefZeros"]
          and scalar["scalarPairs"] == ranking["refPairs"]
          and sha(HERE / "temporal-controls/outcomes.tsv") ==
          sha(HERE.parent / "v3.8/temporal-controls/outcomes.tsv"), "Reference or temporal controls")
    rep = load("fast-repeats.json")
    trials = rep["runs"]
    check(rep["corpusTree"] == load("headline/reproduction/cohort.json")["tree"]
          and rep["workers"] == 16 and rep["heap"] == "6g"
          and [r["jar"] for r in trials] == [i["jar"] for i in (old, new, new, old)], "Repeat schedule")
    for trial in trials:
        check(all(trial[key] == paired[key] for key in ("rows", "zeros", "distanceSum", "changedValues"))
              and trial["processSeconds"] > 0 and trial["engineCpuSeconds"] > 0, "Fast control")
    check(rep["means"] == [{key: statistics.mean(trials[i][key] for i in group)
                            for key in ("processSeconds", "engineCpuSeconds")}
                           for group in ((0, 3), (1, 2))], "Fast means")
    slots = load("slot-analysis/repeats.json")
    check(len(slots) == 8, "Missing slot repeats")
    for index, (trial, arm) in enumerate(zip(slots, "UTTUTUUT")):
        name = "slotted-egraph" + ("-typed" if arm == "T" else "")
        ref = audit["slot-typing-natural"][name]
        check(trial["arm"] == name and trial["i"] == index and trial["jar"] == new["jar"]
              and trial["tree"] == rep["corpusTree"] and trial["wall"] > 0
              and all(trial[k] == ref[k] for k in ("rows", "zeros", "distanceSum", "changedValues")),
              "Natural slot repeat mismatch")
    print("Verified v3.8.3 runtime pins, comparison totals and supplementary controls.")


if __name__ == "__main__":
    verify()
