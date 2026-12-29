#!/usr/bin/env python3
"""Compare original, unmodified five-stage artifacts from two completed runs."""
import argparse
import csv
import gzip
import json
import statistics
from collections import Counter
from itertools import zip_longest
from pathlib import Path


def require(ok, why):
    if not ok:
        raise ValueError(why)


def load(path):
    return json.loads(path.read_bytes())


def records(path):
    with (gzip.open if path.suffix == ".gz" else open)(path, "rt") as stream:
        for line in stream:
            yield json.loads(line)


def objects(path, section):
    """Read the study's pretty-printed arrays without loading the ranking index into RAM."""
    with path.open() as stream:
        for line in stream:
            if line.strip() == f'"{section}": [':
                break
        else:
            raise ValueError(f"Missing {section}")
        for line in stream:
            if line.strip() in ("]", "],"):
                return
            require(line.strip() == "{", line[:90])
            parts = [line]
            for field in stream:
                parts.append(field)
                if field.startswith("    }"):
                    break
            yield json.loads("".join(parts).strip().rstrip(","))
        raise ValueError(f"Truncated {section}")


def table(path):
    with path.open(newline="") as stream:
        yield from csv.DictReader(stream)


def unique(pairs):
    require(len(dict(pairs)) == len(pairs), "Duplicate type-count key")
    return dict(pairs)


def compare(old, new, expected, kind):
    count = order = total = zeros = command_only = 0
    seen = set()
    status = Counter()
    for a, b in zip_longest(old, new):
        require(a and b and a["relativePath"] == b["relativePath"], "Row identity or order")
        path = a["relativePath"]
        require(path not in seen, path)
        seen.add(path)
        require(a.keys() == b.keys(), path)
        for key in a:
            if key.endswith("Nanos") or a[key] == b[key]:
                continue
            if key in ("interfaceSlotsByType", "leftSourceSlotsByType", "rightSourceSlotsByType"):
                maps = [json.loads(row[key], object_pairs_hook=unique) for row in (a, b)]
                require(maps[0] == maps[1] and isinstance(maps[0], dict)
                        and all(type(v) is int for m in maps for v in m.values()), (path, key))
                order += 1
                continue
            raise ValueError(f"{path} changed field {key}")
        if kind == "rank":
            ranking = b["canonicalRanking"]
            require(ranking and ranking == b["legacyCanonicalRanking"] and not b.get("rewardErrorMessage"), path)
            count += len(ranking)
            total += ranking[0]["distance"]
        else:
            require(b["success"] in (True, "true"), path)
            total += int(b["distance"])
            zeros += int(b["distance"]) == 0
            if kind == "pair":
                status[b["nativeOperationStatus"]] += 1
                require(b["distance"] == b["legacyCanonicalDistance"], path)
                require((b["distance"] == 0) == (b["statusFolder"] == "CORRECT"), path)
                command_only += b["distance"] != 0 and b["commandComparisons"][0]["comparisonDistance"] == 0
    require(len(seen) == expected, (kind, len(seen)))
    result = dict(rows=len(seen), changedValues=0, reorderedMapFields=order)
    if kind == "rank":
        require(count == 1849678, count)
        result.update(orderedScores=count, nearestDistanceSum=total)
    else:
        result.update(zeros=zeros, distanceSum=total)
        if kind == "pair":
            require(status == {"MATCHED": 61598} and command_only == 303, status)
            result.update(native=status, commandOnlyZeros=command_only)
    return result


def grid(roots):
    def read(root):
        data = {}
        for row in records(root / "slot-typing-synthetic/trials.jsonl"):
            key = row["predicateKey"], row["arm"]
            require(key not in data, key)
            data[key] = row
        return data
    a, b = map(read, roots)
    require(len(a) == 1080 and a.keys() == b.keys(), "Grid cohort")
    stats = Counter()
    recovered = []
    outputs = {}
    for k, x in a.items():
        y = b[k]
        for field in ("id", "path", "predicate", "family", "types", "bindings", "sourceSha256"):
            require(x[field] == y[field], (k, field))
        require(y["status"] == "SUCCESS", k)
        stats[y["arm"]] += 1
        if x["status"] == "SUCCESS":
            for field in ("representationSha256", "eclasses", "enodes", "iterations", "rebuilds",
                          "slotMappings", "rewriteApplications"):
                require(x[field] == y[field], (k, field))
            stats["retained"] += 1
        else:
            require(x["status"] == "TIMEOUT", k)
            stats["recovered_" + y["arm"]] += 1
            recovered.append(y["runtimeSeconds"])
        outputs.setdefault((y["path"], y["arm"]), []).append(y["representationSha256"])
    require(len(outputs) == 540 and all(len(x) == 2 and x[0] == x[1] for x in outputs.values()),
            "Companion representations")
    stats["companionPairs"] = len(outputs)
    if recovered:
        stats.update(dict(recoveryMedianSeconds=statistics.median(recovered),
                          recoveryMaxSeconds=max(recovered)))
    return stats


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("before", type=Path)
    cli.add_argument("after", type=Path)
    cli.add_argument("report", type=Path)
    args = cli.parse_args()
    roots = (args.before, args.after)
    manifests = [load(root / "run-manifest.json") for root in roots]
    for m in manifests:
        require(m["status"] == "complete" and not m["git"]["dirty"], "Run was not sealed")
    for k in ("configuration", "dependencies"):
        require(manifests[0][k] == manifests[1][k], k)
    require(manifests[0]["dataset"]["sha256"] == manifests[1]["dataset"]["sha256"], "Corpus hash")
    report = {"runs": [dict(runId=m["runId"], commit=m["git"]["commit"],
                    jar=m["experimentJar"]["sha256"]) for m in manifests]}
    for name, path, key, n, kind in [
            ("paired", "distance_results/diagnostic-operations-distances.json", "results", 61598, "pair"),
            ("ranking", "alloy4fun-augmented/index.json", "incorrectNearest", 42820, "rank")]:
        report[name] = compare(*(objects(root / path, key) for root in roots), n, kind)
    evidence = report["referenceLedgers"] = {}
    for path in ("alloy4fun-augmented/ast_identical_predicate_pairs.csv",
                 "alloy4fun-augmented/ast_identical_cross_file_comparisons.csv",
                 "alloy4fun-augmented/canonical_reward_points.csv",
                 "alloy4fun-augmented/default_correct_pool_counts.json",
                 "alloy4fun-augmented/default_correct_pool_forms.jsonl",
                 "alloy4fun-augmented/default_correct_pool_equivalences.jsonl",
                 "ranking-score-parity/references.jsonl.gz", "ranking-score-parity/ranking-scores.jsonl.gz"):
        reader = table if path.endswith(".csv") else records
        if path.endswith(".json"):
            require(load(roots[0] / path) == load(roots[1] / path), path)
            evidence[path] = 1
        else:
            evidence[path] = 0
            for a, b in zip_longest(*(reader(root / path) for root in roots)):
                require(a == b, (path, evidence[path]))
                evidence[path] += 1
    for suite, expected, arms in (("egraph_ablation", 61598, 7), ("capability_benchmark/arms", 5500, 7),
                                  ("slot-typing-natural", 61598, 2)):
        runs = [{r["engine"]: r for r in load(root / suite / "comparison.json")["runs"]} for root in roots]
        require(runs[0].keys() == runs[1].keys() and len(runs[0]) == arms, suite)
        report[suite] = {}
        for arm in runs[0]:
            values = compare(*(table(root / suite / arm / "pairs.csv") for root in roots), expected, "arm")
            values["wallSeconds"] = [r[arm]["processElapsedSeconds"] for r in runs]
            values["engineCpuSeconds"] = [r[arm]["engineCpuNanos"] / 1e9 for r in runs]
            report[suite][arm] = values
    report["synthetic"] = grid(roots)
    report["datasetSha256"] = manifests[0]["dataset"]["sha256"]
    args.report.write_text(json.dumps(report, indent=2, sort_keys=True) + "\n")


if __name__ == "__main__":
    main()
