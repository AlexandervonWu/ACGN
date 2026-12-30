"""Recount all mixed prefix results against the released ledgers. Uses only Python 3.12."""
import argparse
import csv
import gzip
import json
from collections import defaultdict
from pathlib import Path
from statistics import geometric_mean, mean, median

HERE = Path(__file__).resolve().parent
BASE = HERE.parents[1] / "experimental-results/v3.8.3"
ARMS = ("untyped", "typed")
VARIANTS = ("baseline", "candidate")


def index(rows):
    records = {}
    for row in rows:
        key = int(row["bindings"]), int(row["types"]), row["predicate"], row["arm"]
        assert key not in records
        records[key] = row
    assert len(records) == 1080
    return records


def traces():
    with (BASE / "slot-analysis/probe/trace.csv").open() as f:
        old = index(csv.DictReader(f))
    with gzip.open(HERE / "trace.csv.gz", "rt") as f:
        new = index(csv.DictReader(f))
    assert old.keys() == new.keys()
    for k, r in new.items():
        mixed = k[1] > 1 and k[-1] == "typed"
        allowed = {"eligible", "rejectedDomain", "rejectedBody", "materialized"} if mixed else set()
        assert all(r[c] == v for c, v in old[k].items() if c not in allowed), k
        assert int(r["eligible"]) == int(r["passes"]) > 0
        losses = int(r["rejectedDomain"]) + int(r["rejectedBody"])
        assert int(r["checked"]) == (losses if mixed else 0)
        assert int(r["visited"]) == losses + int(r["materialized"])
        assert int(r["materialized"]) >= int(r["newBest"]) >= int(r["passes"])
    mixed = [k for k in new if k[1] > 1 and k[-1] == "typed"]
    assert len(mixed) == 450
    print("Mixed typed predicates", len(mixed))
    for field in ("visited", "checked", "materialized", "rejectedDomain", "rejectedBody"):
        print(field, sum(int(new[k][field]) for k in mixed))
    return old, new


def cold(trace):
    with gzip.open(BASE / "headline/synthetic/trials.jsonl.gz", "rt") as f:
        old = index(map(json.loads, f))
    with gzip.open(HERE / "trials.jsonl.gz", "rt") as f:
        new = index(map(json.loads, f))
    assert old.keys() == new.keys() == trace.keys()
    for k, r in new.items():
        assert old[k]["status"] == r["status"] == "SUCCESS" and r["representationSha256"] == trace[k]["digest"]
        assert r["path"] == trace[k]["source"] and r["family"] == trace[k]["family"]
        for c in ("id", "path", "predicateKey", "family", "sourceSha256", "representationSha256",
                  "eclasses", "enodes", "iterations", "rebuilds", "slotMappings", "rewriteApplications"):
            assert r[c] == old[k][c], (k, c)
    def times(field):
        return {v: {k: r[field] for k, r in rows.items()}
                for v, rows in zip(VARIANTS, (old, new), strict=True)}
    return times("engineNanos"), times("runtimeSeconds")


def warm(trace, blocks, uniform=False):
    values = defaultdict(dict)
    identity = {(v["source"], k[2], k[3]): k for k, v in trace.items()}
    assert len(identity) == len(trace)
    with gzip.open(HERE / ("uniform.csv.gz" if uniform else "warm.csv.gz"), "rt") as f:
        for r in csv.DictReader(f):
            k = identity[r["source"], r["predicate"], r["arm"]]
            assert trace[k]["digest"] == r["digest"]
            if uniform:
                assert k[1] == 1 and int(r["block"]) in blocks
            else:
                assert k[:2] == (int(r["bindings"]), int(r["types"])) and trace[k]["family"] == r["family"]
            assert r["order"] in ("0", "1") and r["version"] in VARIANTS
            assert 0 <= int(r["block"]) < 12
            if int(r["block"]) not in blocks:
                continue
            trial = int(r["block"]), int(r["round"])
            sample = values[r["version"], k]
            assert trial not in sample
            sample[trial] = (int(r["order"]), int(r["adaptCpuNs"]) + int(r["reprCpuNs"]),
                             int(r["reprBytes"]))
    cpu, allocated = {}, {}
    for version in VARIANTS:
        cpu[version], allocated[version] = {}, {}
        for k in trace:
            n, m = k[:2]
            if n > 8 or (n > 5 and m not in (1, 2, 3, n)) or (uniform and m != 1):
                continue
            rows = values[version, k]
            rounds = 12 if n <= 6 else 6 if n == 7 else 4
            assert set(rows) == {(i, j) for i in blocks for j in range(rounds)}
            for trial, (order, _, _) in rows.items():
                assert values["baseline", k][trial][0] == order
                assert order + values[version, (*k[:-1], "typed" if k[-1] == "untyped" else "untyped")][trial][0] == 1
            assert sum(r[0] for r in rows.values()) * 2 == len(rows)
            cpu[version][k] = median(r[1] for r in rows.values())
            allocated[version][k] = median(r[2] for r in rows.values())
    keys, calls = (280, 2800) if uniform else (1040, 10240)
    assert len(values) == keys and sum(map(len, values.values())) == calls * len(blocks)
    return cpu, allocated


def ratios(data, group):
    u, t = ARMS
    sets = [[row[*k, u] / row[*k, t] for k in group] for row in data.values()]
    old, new = (data[v] for v in VARIANTS)
    return [round(geometric_mean(xs), 3) for xs in sets] + [
        round(geometric_mean(old[*k, arm] / new[*k, arm] for k in group), 3) for arm in ARMS
    ] + [sum(x > 1 for x in xs) for xs in sets]


def check_compact(compact, candidate, release):
    """Compare the retained compact directly when the complete run is available."""
    receipt = json.loads((compact / "run-receipt.json").read_bytes())
    assert receipt["status"] == "complete" and receipt["fullManifestVerified"]
    assert candidate == dict(commit=receipt["git"]["commit"], jar=receipt["experimentJar"]["sha256"],
                             runId=receipt["runId"])
    assert receipt["configuration"] == release["configuration"]
    assert receipt["dependencies"] == release["dependencies"]
    assert receipt["dataset"]["sha256"] == release["dataset"]["sha256"]
    with gzip.open(compact / "synthetic/trials.jsonl.gz", "rt") as f:
        actual = index(map(json.loads, f))
    for row in actual.values():
        row.pop("source", None)
    with gzip.open(HERE / "trials.jsonl.gz", "rt") as f:
        assert actual == index(map(json.loads, f))
    original = BASE / "headline"
    replay = "paired-native-replays.csv.gz"
    with gzip.open(original / replay) as left, gzip.open(compact / replay) as right:
        assert left.read() == right.read()
    for ledger, count in (("bounded-capability-checks.json", 29), ("bounded-natural-checks.json.gz", 18778)):
        reader = gzip.open if ledger.endswith(".gz") else open
        with reader(original / ledger) as left, reader(compact / ledger) as right:
            before, after = json.load(left)["checks"], json.load(right)["checks"]
        for row in before + after:
            row.pop("solveNanos", None)
        assert len(after) == count and before == after
        print(ledger, count, "matched")


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--compact", type=Path, help="Optional full compact directory of the measured candidate")
    args = cli.parse_args()
    old, new = traces()
    grid, wall = cold(new)
    cpu, allocated = warm(new, range(4))
    followup, alloc_extra = warm(new, range(4, 12))
    isolated, _ = warm(new, range(8), uniform=True)
    single_type = [k[:-1] for k in isolated["baseline"] if k[-1] == "typed"]
    print("Isolated uniform", len(single_type), *ratios(isolated, single_type))
    groups = defaultdict(list)
    for n, m, pred, arm in sorted(new):
        if arm == "typed":
            groups[n, m].append((n, m, pred))
    assert len(groups) == 54 and all(len(g) == 10 for g in groups.values())
    print("n m  treesBefore treesAfter | cold then warm, each with U/T before and after,"
          " U and T speedup, typed wins before and after | typed warm allocation MB before and after")
    for (n, m), g in groups.items():
        trees = [sum(int(rows[*k, "typed"]["materialized"]) for k in g) for rows in (old, new)]
        extra = []
        if (*g[0], "typed") in cpu["candidate"]:
            extra = ratios(cpu, g) + [round(median(r[*k, "typed"] for k in g) / 1e6, 3)
                                      for r in allocated.values()]
        print(n, m, *trees, *ratios(grid, g), *extra)
    for name, data in (("cold", grid), ("wall", wall), ("warm", cpu), ("repeat", followup)):
        cohort = sorted(k[:-1] for k in data["baseline"] if k[-1] == "typed")
        for label, select in (("all", lambda n, m: True), ("uniform", lambda n, m: m == 1),
                              ("mixed", lambda n, m: m > 1),
                              ("all distinct", lambda n, m: m == n),
                              ("mixed with repeat", lambda n, m: 1 < m < n), ("small", lambda n, m: n <= 5),
                              ("large two-type", lambda n, m: n >= 7 and m == 2)):
            g = [k for k in cohort if select(*k[:2])]
            print(name, label, len(g), *ratios(data, g))
    for label, data, sizes in (("warm", cpu, allocated), ("repeat", followup, alloc_extra)):
        g = [k[:-1] for k in data["baseline"] if k[0] == k[1] and k[-1] == "typed"]
        extra = [sizes["candidate"][*k, "typed"] - sizes["baseline"][*k, "typed"] for k in g]
        print(label, "all distinct median extra bytes", median(extra))
        for n in range(2, 9):
            selected = [k for k in g if k[0] == n]
            print(label, n, "distinct types", *ratios(data, selected))
        print(label, "8 binders 2 types", *ratios(data, [k[:-1] for k in data["baseline"]
                                                         if k[:2] == (8, 2) and k[-1] == "typed"]))
    regression = json.loads((HERE / "regression.json").read_bytes())
    release = json.loads((BASE / "headline/run-receipt.json").read_bytes())
    baseline, candidate = regression["runs"]
    if args.compact:
        check_compact(args.compact, candidate, release)
    assert baseline == dict(commit=release["git"]["commit"], jar=release["experimentJar"]["sha256"],
                            runId=release["runId"])
    load = json.loads((HERE / "load.json").read_bytes())
    assert [s["runId"] for s in load] == [baseline["runId"], candidate["runId"]]
    assert all(s["full"]["serviceOomKills"] == 0 for s in load)
    assert regression["paired"]["native"] == {"MATCHED": 61598}
    assert regression["paired"]["changedValues"] == regression["ranking"]["changedValues"] == 0
    assert regression["ranking"]["orderedScores"] == 1849678 and regression["synthetic"]["retained"] == 1080
    controls = json.loads((HERE / "reference-checks.json").read_bytes())
    assert controls["status"] == "VERIFIED" and controls["disagreements"] == 0
    producer = controls["producer"]
    assert candidate == dict(commit=producer["commit"], jar=producer["jarSha256"], runId=producer["runId"])
    assert (controls["scalarPairs"], controls["oracleLinks"], controls["staticTemporalCases"]) == (124207, 4142, 17)
    expected = json.loads((BASE / "reference-scalars/summary.json").read_bytes())
    for field in ("scoresSha256", "catalogSha256", "oracleSha256", "temporalSha256"):
        assert controls[field] == expected[field], field
    for suite, size, arms in (("egraph_ablation", 61598, 7), ("capability_benchmark/arms", 5500, 7),
                              ("slot-typing-natural", 61598, 2)):
        assert len(regression[suite]) == arms
        assert all(r["changedValues"] == 0 and r["rows"] == size for r in regression[suite].values())
    cohort = json.loads((BASE / "headline/reproduction/cohort.json").read_bytes())
    combined = []
    for ledger in ("repeats.json", "replication.json"):
        natural = json.loads((HERE / ledger).read_bytes())
        for i, (r, arm, binary) in enumerate(zip(natural, "UUTTTTUUTTUUUUTT", "0110011010011001", strict=True)):
            assert r["i"] == i and r["tree"] == cohort["tree"]
            assert r["arm"] == ("slotted-egraph-typed" if arm == "T" else "slotted-egraph")
            assert r["jar"] == regression["runs"][int(binary)]["jar"]
            assert r["rows"] == 61598 and r["changedValues"] == 0 and r["zeros"] == 2228
            assert r["distanceSum"] == regression["slot-typing-natural"][r["arm"]]["distanceSum"]
        combined.extend(natural)
    assert len({r["digest"] for r in combined}) == len(combined)
    assert all(a["started"] < b["started"] for a, b in zip(combined, combined[1:]))
    for label, records in (("initial", combined[:16]), ("replication", combined[16:]), ("both", combined)):
        for v, run in zip(VARIANTS, regression["runs"], strict=True):
            for arm in ("slotted-egraph", "slotted-egraph-typed"):
                rows = [r for r in records if r["arm"] == arm and r["jar"] == run["jar"]]
                print(label, v, arm, "mean wall, engine CPU, parse CPU, estimated other CPUs, median wall",
                      *(round(mean(r[f] for r in rows), 3)
                        for f in ("wall", "engineCpuSeconds", "parseCpuSeconds", "otherCPUs")),
                      round(median(r["wall"] for r in rows), 3))


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Run with assertions enabled")
    main()
