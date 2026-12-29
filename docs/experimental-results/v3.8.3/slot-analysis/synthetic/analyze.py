"""Recount CanDis synthetic slot timings. Python 3.10+, standard library only."""
import argparse
import csv
import gzip
import hashlib
import json
from collections import Counter
from pathlib import Path
from statistics import geometric_mean as geo, median

# Exact measured inventories including the portable export for 3.8.3.
INVENTORIES = {
    "v3.8.3": "7fac3cf6b33118ebdb261df25f0e1e72c550942acae59ea6adf57d9d4e5849e5",
    "v3.8.2": "cf3eea932cd58603c6b13ee2705a5fb16c9d95cd0c3aea38c61ce869523145a7",
}
U, T = "untyped", "typed"
STAGES = ("adapt", "representation", "engine", "parse", "output", "outside", "wall")


def require(condition, message):
    if not condition:
        raise ValueError(message)


def digest(data):
    return hashlib.sha256(data).hexdigest()


def load(root, version):
    data = (root / "HEADLINE-SHA256SUMS").read_bytes()
    require(digest(data) == INVENTORIES[version], "Different inventory " + version)
    hashes = dict(line.split(None, 1)[::-1] for line in data.decode().splitlines())

    def read(name):
        raw = (root / name).read_bytes()
        require(digest(raw) == hashes[name], "Digest mismatch " + name)
        return gzip.decompress(raw) if name.endswith(".gz") else raw

    h = json.loads(read("five-stage-headlines.json"))
    s = h["synthetic"]
    raw = {name: read("synthetic/" + name + ".gz") for name in ("manifest.json", "trials.jsonl")}
    require(all(digest(b) == s["inputHashes"][name] for name, b in raw.items()), "Trial binding")
    m = json.loads(raw["manifest.json"])
    require(h["edition"] == version and h["publicationStatus"] == "FIVE_STAGE_VERIFIED" and
            h["source"]["commit"] == s["sourceCommit"] == m["gitSha"] and
            m["runId"] == s["runId"] and m["complete"] and not m["dirtyTree"], "Study identity")
    require((m["workers"], m["heap"], m["timeoutSeconds"], m["limits"], m["seed"]) ==
            (8, "768m", 300, "synthetic-uncapped-v1", 20261107), "Unexpected budget")
    source = read("synthetic/source-manifest.json")
    require(digest(source) == m["datasetManifestSha256"], "Source manifest")
    files = {r["path"]: r for r in json.loads(source)["pairs"]}
    schedule = {r["id"]: r for r in m["trials"]}
    require(len(files) == 270 and len(m["trials"]) == len(schedule) == 1080, "Cohort")
    rows = {}
    for line in raw["trials.jsonl"].splitlines():
        r = json.loads(line)
        require(all(r[k] == v for k, v in schedule.pop(r["id"]).items()), "Trial identity")
        f = files[r["path"]]
        key = r["predicateKey"]
        require(key == r["path"] + "#" + r["predicate"] and r["predicate"] in (f["predicate"], f["reference"])
                and (r["sourceSha256"], r["bindings"], r["types"], r["family"]) ==
                (f["sha256"], f["outerBindingsPerPredicate"], f["outerTypeCount"], f["family"]), key)
        arms = rows.setdefault(key, {})
        require(r["arm"] in (U, T) and r["arm"] not in arms, key)
        arms[r["arm"]] = r
        if r["status"] == "TIMEOUT":
            require(version == "v3.8.2" and r["lastPhase"] == "representation" and r["bindings"] == 10, key)
            continue
        require(r["status"] == "SUCCESS" and r["exitCode"] == 0 and
                r["engineNanos"] == r["adaptNanos"] + r["representationNanos"], key)
        for stage in STAGES[:4]:
            r[stage] = r[stage + "Nanos"] / 1e6
        r["wall"] = r["runtimeSeconds"] * 1000
        r["output"] = (r["totalNanos"] - r["parseNanos"] - r["engineNanos"]) / 1e6
        r["outside"] = r["wall"] - r["totalNanos"] / 1e6
        require(all(r[stage] > 0 for stage in STAGES), "Invalid time " + key)
    require(not schedule and len(rows) == 540 and all(set(a) == {U, T} for a in rows.values()), "Pair census")
    identity = dict(edition=version, runId=h["runId"], syntheticRunId=m["runId"], commit=m["gitSha"],
                    sourceManifest=m["datasetManifestSha256"], trials=s["inputHashes"]["trials.jsonl"],
                    supervisor=m["supervisorSha256"], inventory=INVENTORIES[version])
    return identity, {k: (rows[k][U], rows[k][T]) for k in sorted(rows)}


def summarize(pairs):
    d = dict(pairs=len(pairs))
    for name in ("engine", "wall"):
        d[name + "TypedSlower"] = sum(u[name] < t[name] for u, t in pairs)
        d[name + "TypedSlowerOver5pct"] = sum(t[name] > 1.05 * u[name] for u, t in pairs)
        d[name + "GeomeanRatio"] = geo(u[name] / t[name] for u, t in pairs)
        d[name + "RatioOfMedians"] = median(u[name] for u, _ in pairs) / median(t[name] for _, t in pairs)
    d["adaptationErasesGain"] = sum(t["representation"] < u["representation"] and t["engine"] > u["engine"]
                                    for u, t in pairs)
    d["wallWithin1ms"] = sum(abs(u["wall"] - t["wall"]) < 1 for u, t in pairs)
    d["wallReversesEngine"] = sum((u["wall"] - t["wall"]) * (u["engine"] - t["engine"]) < 0 for u, t in pairs)
    for field in STAGES:
        d[field + "UntypedMs"] = median(u[field] for u, _ in pairs)
        d[field + "TypedMs"] = median(t[field] for _, t in pairs)
        d[field + "SavingMs"] = median(u[field] - t[field] for u, t in pairs)
    return {k: round(v, 6) if isinstance(v, float) else v for k, v in d.items()}


def groups(rows):
    for u, t in rows.values():
        n, m = u["bindings"], u["types"]
        size = "2-5" if n <= 5 else "6-7" if n <= 7 else "8-10"
        labels = ["all", f"bindings/{n}", f"size/{size}", f"types/{m}", f"cell/{n}/{m}",
                  "family/" + u["family"], f"sizeFamily/{size}/" + u["family"],
                  "firstScheduled/" + (U if u["id"] < t["id"] else T)]
        if m >= 3:
            labels.extend(["types/3+", f"size/{size}/types3+"])
        yield labels, (u, t)


def compare(old, new):
    require(old.keys() == new.keys(), "Version cohort mismatch")
    timeouts = Counter()
    shared = []
    for k in old:
        for a, b in zip(old[k], new[k]):
            require(all(a[f] == b[f] for f in ("id", "arm", "sourceSha256", "family", "bindings", "types")), k)
            if a["status"] == "TIMEOUT":
                timeouts[a["arm"]] += 1
            else:
                require(all(a[f] == b[f] for f in ("representationSha256", "iterations", "rebuilds",
                            "rewriteApplications", "slotMappings", "eclasses", "enodes")), k)
        if all(a["status"] == "SUCCESS" for a in old[k]):
            shared.append(k)
    require(timeouts == {U: 98, T: 10} and len(shared) == 442, "Unexpected censoring")
    for group in ("all", *(f"bindings/{n}" for n in range(2, 11)),
                  *(f"cell/{n}/2" for n in range(2, 11))):
        keys = [k for k in shared if group in ("all", "bindings/" + str(new[k][0]["bindings"]),
                "cell/%s/%s" % (new[k][0]["bindings"], new[k][0]["types"]))]
        row = {"group": group, "pairs": len(keys)}
        for timer in ("engine", "representation", "wall"):
            for label, dataset in (("old", old), ("new", new)):
                row[timer + "Ratio_" + label] = geo(dataset[k][0][timer] / dataset[k][1][timer] for k in keys)
            for i, arm in enumerate((U, T)):
                row[timer + "OldOverNew_" + arm] = geo(old[k][i][timer] / new[k][i][timer] for k in keys)
        for before in (U, T):
            for after in (U, T):
                def winner(dataset, k):
                    u, t = dataset[k]
                    return T if u["engine"] > t["engine"] else U
                row[before + "To" + after.title()] = sum(winner(old, k) == before and
                                                        winner(new, k) == after for k in keys)
        yield {k: round(v, 6) if isinstance(v, float) else v for k, v in row.items()}


def write_csv(path, rows):
    rows = list(rows)
    with path.open("w", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=list(rows[0]), lineterminator="\n")
        writer.writeheader()
        writer.writerows(rows)


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("study", type=Path, help="v3.8.3 portable headline directory")
    cli.add_argument("--baseline", type=Path, help="v3.8.2 idle measured compact")
    cli.add_argument("--out", type=Path, required=True)
    args = cli.parse_args()
    args.out.mkdir(parents=True, exist_ok=True)
    producer, rows = load(args.study, "v3.8.3")
    groups_by_key = {}
    for labels, pair in groups(rows):
        for label in labels:
            groups_by_key.setdefault(label, []).append(pair)
    cells = [v for k, v in groups_by_key.items() if k.startswith("cell/")]
    require(len(cells) == 54 and all(len(v) == 10 for v in cells), "Missing grid cells")
    write_csv(args.out / "groups.csv", (dict(group=k, **summarize(v)) for k, v in sorted(groups_by_key.items())))
    stats = dict(producer=producer, pairs=summarize(list(rows.values())))
    stats["counts"] = dict(
        slowerTypedAdapters=sum(u["adapt"] < t["adapt"] for u, t in rows.values()),
        slowerTypedRepresentation=sum(u["representation"] < t["representation"] for u, t in rows.values()),
        typedSlowerInBoth=sum(u["adapt"] < t["adapt"] and u["representation"] < t["representation"]
                              for u, t in rows.values()),
        slowerTypedCells=sum(geo(u["engine"] / t["engine"] for u, t in cell) < 1 for cell in cells),
        processTimesNear164or200ms=sum(round(r["wall"]) in (164, 200) for p in rows.values() for r in p),
        sameRewriteCounters=sum(all(u[k] == t[k] for k in ("iterations", "rebuilds", "rewriteApplications"))
                                for u, t in rows.values()),
        moreTypedRecordsOnMultiType=sum(u["types"] > 1 and all(u[k] < t[k] for k in
                                         ("slotMappings", "eclasses", "enodes")) for u, t in rows.values()),
        sameRecordCountsOnOneType=sum(u["types"] == 1 and all(u[k] == t[k] for k in
                                       ("slotMappings", "eclasses", "enodes")) for u, t in rows.values()))
    if args.baseline:
        prior, old = load(args.baseline, "v3.8.2")
        require(all(prior[k] == producer[k] for k in ("sourceManifest", "supervisor")), "Changed protocol")
        comparison = list(compare(old, rows))
        write_csv(args.out / "common.csv", comparison)
        # Observed cost floor under the launcher's deadline, only if typed finished.
        censored = [(u, t) for u, t in old.values() if u["status"] == "TIMEOUT" and t["status"] == "SUCCESS"]
        require(len(censored) == 88 and all(u["runtimeSeconds"] >= 300 for u, t in censored), "Censoring")
        stats["oneSidedTimeouts"] = {"count": len(censored),
            "oldBudgetFloorWallRatio": round(geo(300 / t["runtimeSeconds"] for u, t in censored), 6),
            "newWallRatio": round(geo(rows[u["predicateKey"]][0]["wall"] / rows[u["predicateKey"]][1]["wall"]
                                             for u, t in censored), 6)}
        stats["baseline"] = prior
        stats["shared"] = comparison[0]
        stats["priorTimeouts"] = dict(Counter(r["arm"] for p in old.values() for r in p if r["status"] == "TIMEOUT"))
    (args.out / "summary.json").write_text(json.dumps(stats, indent=2, sort_keys=True) + "\n")


if __name__ == "__main__":
    main()
