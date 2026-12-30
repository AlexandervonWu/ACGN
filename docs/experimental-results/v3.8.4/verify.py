"""Check runtime pins, cross-run totals, and the independent control receipts."""
import hashlib
import json
import csv
import gzip
import shutil
import subprocess
import sys
import tempfile

from compare_runs import records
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
    before, after = pins("v3.8.3"), pins("v3.8.4")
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
    check(synthetic["retained"]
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

    prior = HERE.parent / "v3.8.3/headline"
    current = HERE / "headline"
    for study, expected in ((prior, old), (current, new)):
        schedule = load(study / "ranking-schedule.json")
        check(schedule["runId"] == expected["runId"] and not schedule["split"]
              and len(schedule["stages"]) == len(schedule["commands"]) == 1
              and schedule["files"] == 66080 and "-Xmx12g" in schedule["commands"][0],
              "Ranking cohort or JVM changed")
    for name in ("paired-comparisons.jsonl", "paired-native-replays.csv", "inputs/references.jsonl",
                 "correct-pool-forms.jsonl", "ranking-scores.jsonl", "nearest-distances.csv",
                 "ablation-distances.csv", "slotted-reference-pairs.csv"):
        with gzip.open(prior / (name + ".gz")) as a, gzip.open(current / (name + ".gz")) as b:
            check(all(x == y for x, y in zip(a, b, strict=True)), name)
    # Map iteration can change JSON member order. Compare the decoded decisions.
    decisions = "correct-pool-pairs.jsonl.gz"
    pairs = zip(records(prior / decisions), records(current / decisions), strict=True)
    check(all(a == b for a, b in pairs), decisions)
    for name in ("comparison-reduction/oracle.tsv", "reference-scalars/reference-catalog.tsv",
                 "reference-scalars/scores.tsv.gz", "temporal-controls/outcomes.tsv"):
        check(sha(HERE / name) == sha(prior.parent / name), name)
    verify_slots(prior, current, new, paired["rows"])
    print("Verified v3.8.4 pins, cross-release ledgers, synthetic representations and timing controls.")


def verify_slots(prior, current, new, pair_count):
    performance = ROOT / "docs/performance"
    control = performance / "slot-reuse"
    binaries = load(control / "binaries.json")
    check(binaries[-1] == dict(id="c", commit=new["commit"], jar=new["jar"]), "Control producer")
    def collect(path):
        trials = list(records(path))
        index = {(r["path"], r["predicate"], r["arm"]): r for r in trials}
        check(len(index) == len(trials) == 1080 and all(t["status"] == "SUCCESS" for t in trials),
              "Incomplete or duplicate trials")
        return index
    grid = "synthetic/trials.jsonl.gz"
    a, b, c = map(collect, (prior / grid, current / grid, control / "trials.jsonl.gz"))
    check(a.keys() == b.keys() == c.keys(), "Changed grid population")
    for key, row in b.items():
        check({k: v for k, v in row.items() if k != "source"} == c[key], key)
        check(all(row[k] == a[key][k] for k in ("representationSha256", "sourceSha256", "eclasses",
                  "enodes", "iterations", "rebuilds", "slotMappings", "rewriteApplications")), key)
    with gzip.open(performance / "nested-prefix/trace.csv.gz", "rt") as f:
        for trace in csv.DictReader(f):
            key = trace["source"], trace["predicate"], trace["arm"]
            check(b.pop(key)["representationSha256"] == trace["digest"], key)
    check(not b, "Missing traced trial")
    data = load(control / "natural.json")
    check(len(data["order"]) == len(set(data["order"])) == 6 and sum(data["groups"].values()) == pair_count,
          "Natural control coverage")
    check(len(load(control / "warm.json")) == 12, "Missing synthetic timing block")
    with tempfile.TemporaryDirectory() as tmp:
        for name in ("summary.py", "warm.json", "natural.json"):
            shutil.copyfile(control / name, Path(tmp) / name)
        subprocess.run([sys.executable, "-B", "summary.py"], check=True, cwd=tmp, stdout=subprocess.PIPE)
        check(load(Path(tmp) / "summary.json") == load(control / "summary.json"), "Slot timings")


if __name__ == "__main__":
    verify()
