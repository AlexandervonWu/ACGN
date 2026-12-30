"""Recount all mixed prefix results against the released ledgers. Uses only Python 3.12."""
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
        assert r["status"] == "SUCCESS" and r["representationSha256"] == trace[k]["digest"]
        for c in ("id", "predicateKey", "family", "sourceSha256", "representationSha256",
                  "eclasses", "enodes", "iterations", "rebuilds", "slotMappings", "rewriteApplications"):
            assert r[c] == old[k][c], (k, c)
    return {v: {k: r["engineNanos"] for k, r in rows.items()}
            for v, rows in zip(VARIANTS, (old, new), strict=True)}


def warm(trace, blocks):
    values = defaultdict(dict)
    with gzip.open(HERE / "warm.csv.gz", "rt") as f:
        for r in csv.DictReader(f):
            k = int(r["bindings"]), int(r["types"]), r["predicate"], r["arm"]
            assert trace[k]["digest"] == r["digest"]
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
            if n > 8 or (n > 5 and m not in (1, 2, 3, n)):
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
    assert len(values) == 1040 and sum(map(len, values.values())) == 10240 * len(blocks)
    return cpu, allocated


def ratios(data, group):
    u, t = ARMS
    sets = [[row[*k, u] / row[*k, t] for k in group] for row in data.values()]
    old, new = (data[v] for v in VARIANTS)
    return [round(geometric_mean(xs), 3) for xs in sets] + [
        round(geometric_mean(old[*k, arm] / new[*k, arm] for k in group), 3) for arm in ARMS
    ] + [sum(x > 1 for x in xs) for xs in sets]


def main():
    old, new = traces()
    grid = cold(new)
    cpu, allocated = warm(new, range(4))
    followup, alloc_extra = warm(new, range(4, 12))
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
    for name, data in (("cold", grid), ("warm", cpu), ("repeat", followup)):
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
    assert regression["paired"]["native"] == {"MATCHED": 61598}
    assert regression["ranking"]["orderedScores"] == 1849678 and regression["synthetic"]["retained"] == 1080
    controls = json.loads((HERE / "reference-checks.json").read_bytes())
    assert controls["status"] == "VERIFIED" and controls["disagreements"] == 0
    assert controls["producer"]["runId"] == regression["runs"][1]["runId"]
    assert (controls["scalarPairs"], controls["oracleLinks"], controls["staticTemporalCases"]) == (124207, 4142, 17)
    expected = json.loads((BASE / "reference-scalars/summary.json").read_bytes())
    for field in ("scoresSha256", "catalogSha256", "oracleSha256", "temporalSha256"):
        assert controls[field] == expected[field], field
    for suite, size, arms in (("egraph_ablation", 61598, 7), ("capability_benchmark/arms", 5500, 7),
                              ("slot-typing-natural", 61598, 2)):
        assert len(regression[suite]) == arms
        assert all(r["changedValues"] == 0 and r["rows"] == size for r in regression[suite].values())
    natural = json.loads((HERE / "repeats.json").read_bytes())
    assert len(natural) == 16
    for v, run in zip(VARIANTS, regression["runs"], strict=True):
        for arm in ("slotted-egraph", "slotted-egraph-typed"):
            rows = [r for r in natural if r["arm"] == arm and r["jar"] == run["jar"]]
            assert len(rows) == 4
            assert all(r["rows"] == 61598 and r["changedValues"] == 0 and r["zeros"] == 2228
                       and r["distanceSum"] == regression["slot-typing-natural"][arm]["distanceSum"] for r in rows)
            print(v, arm, "engine CPU, wall, estimated other CPUs",
                  *(round(mean(r[f] for r in rows), 3) for f in ("engineCpuSeconds", "wall", "otherCPUs")))


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Run with assertions enabled")
    main()
