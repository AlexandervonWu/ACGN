"""Recount source-matched natural decisions against a frozen v3.7 baseline."""

import argparse
import csv
import gzip
import hashlib
import json
from itertools import zip_longest
from pathlib import Path


BASELINES = {
    "4c472e5b4b7e58bc9a10dcf69fb8d039902598aa": (
        "projected", "07ffdf65-df5f-44d5-bba0-9811cf0e309b",
        "7ba80c7e05dd831b4ebaed0b6c57d0e3821bbe7f5da273499c996bafd3d04da8",
    ),
    "26fca8c6ce90f2090c7338e7acf9085431d1396c": (
        "replay", "bff13833-44ff-4f9e-882b-dd196400b838",
        "dc5fd5e904dbd22c151b6aab801c42d98e5504e3d65b87ac8686769f9583250b",
    ),
}

FILES = {
    "paired-comparisons.jsonl.gz": 61_598,
    "correct-pool-pairs.jsonl.gz": 132_032,
    "correct-pools.csv": 181,
    "ranking-scores.jsonl.gz": 42_386,
    "slotted-reference-pairs.csv.gz": 132_032,
    "nearest-distances.csv.gz": 42_386,
    "ablation-distances.csv.gz": 61_598,
    "historical-native-controls.jsonl": 1_339,
    "paid-rank-witnesses-measured.jsonl": 469,
    "paid-rank-witnesses-replays.jsonl": 938,
    "paired-native-replays.csv.gz": 61_598,
}


def require(ok, message):
    if not ok:
        raise ValueError(message)


def file_hash(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def compact_rows(path):
    with (gzip.open(path, "rt") if path.suffix == ".gz" else path.open()) as stream:
        yield from (csv.DictReader(stream) if ".csv" in path.name else map(json.loads, stream))


def compare(old, new, arm_report, out):
    before, after = [json.loads((folder / "run-receipt.json").read_bytes()) for folder in (old, new)]
    baseline = before["git"]["commit"]
    require(baseline in BASELINES, "Unregistered v3.7 natural baseline")
    label, run_id, jar = BASELINES[baseline]
    require(before["runId"] == run_id and before["experimentJar"]["sha256"] == jar
            and before["runId"] != after["runId"] and baseline != after["git"]["commit"]
            and before["fullManifestVerified"] and after["fullManifestVerified"]
            and all(before["dataset"][k] == after["dataset"][k] for k in ("sha256", "byteCount", "fileCount")),
            "Unexpected baseline, run identity or corpus")
    review = json.loads(arm_report.read_bytes())[label]
    arm_scores = sum(study["rows"] for study in review["studies"].values())
    require(review["before"]["runId"] == run_id and review["after"]["runId"] == after["runId"]
            and len(review["studies"]) == 16 and arm_scores == 592_882 and review["slottedReference"]["rows"] == 132_032,
            "Unexpected arm enrollment or run identity")

    counts, differences, sources = {}, {}, {}
    for name, expected in FILES.items():
        count = changed = ranking = 0
        examples = []
        for i, (a, b) in enumerate(zip_longest(compact_rows(old / name), compact_rows(new / name))):
            count += 1
            if name == "ranking-scores.jsonl.gz" and a is not None:
                ranking += len(a[1])
            if a != b:
                changed += 1
                if len(examples) < 3:
                    examples.append(i)
        require(count == expected and (name != "ranking-scores.jsonl.gz" or ranking == 1_894_168),
                f"Unexpected enrollment in {name} ({count} rows)")
        counts[name] = count
        if changed:
            differences[name] = {"rows": changed, "firstIndices": examples}
        sources[name] = {"beforeSha256": file_hash(old / name), "afterSha256": file_hash(new / name)}

    arm_changes = {k: v["changedScores"] for k, v in review["studies"].items() if v.get("changedScores", 0)}
    if arm_changes:
        differences["rawArms"] = arm_changes
    if review["slottedReference"]["changedScores"]:
        differences["slottedReferences"] = review["slottedReference"]["changedScores"]
    synth = review["synthetic"]
    changed_repr = sum(v for k, v in synth.items() if k.endswith("/changedRepresentation"))
    if changed_repr:
        differences["syntheticJointSuccessRepresentationChanges"] = changed_repr

    result = dict(status="DIFFERENT" if differences else "VERIFIED", before=baseline, after=after["git"]["commit"],
                  beforeRunId=run_id, afterRunId=after["runId"], rankingPairs=1_894_168, armScores=arm_scores,
                  counts=counts, sources=sources, syntheticOutcomeTransitions=synth,
                  allArmReviewSha256=file_hash(arm_report), differences=differences)
    if out.exists():
        require(json.loads(out.read_bytes()) == result, "Conflicting prior natural comparison")
    else:
        out.write_text(json.dumps(result, indent=2, sort_keys=True) + "\n")
    require(not differences, f"Natural outcomes changed. See {out}")
    return result


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    for arg in ("old", "new", "arm_report", "out"):
        parser.add_argument(arg, type=Path)
    args = parser.parse_args()
    print(json.dumps(compare(args.old, args.new, args.arm_report, args.out), sort_keys=True))
