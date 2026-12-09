"""Recount the paired slot-typing grid from its registered source and trial identities."""
import collections
import hashlib
import json
import math
import statistics
from pathlib import Path

ARMS = ("untyped", "typed")
def require(condition, message):
    if not condition:
        raise ValueError(message)

def read(path):
    return json.loads(Path(path).read_bytes())

def sha(path):
    h = hashlib.sha256()
    with Path(path).open("rb") as stream:
        for block in iter(lambda: stream.read(1 << 20), b""):
            h.update(block)
    return h.hexdigest()

def summarize_grid(grid, source_root):
    m = read(grid / "manifest.json")
    measured = read(grid / "summary.json")
    validation = read(grid / "validation.json")
    require(m["complete"] and measured["complete"] and m.get("finished") and m.get("allChildrenReaped", True), "Synthetic grid is incomplete")
    require(m["runId"] == measured["runId"] and m["timeoutSeconds"] == measured["timeoutSeconds"] == 300, "Wrong grid or deadline")
    require(m["seed"] == 20261107 and m["workers"] == 8 and m["heap"] == "768m", "Unexpected synthetic protocol")
    require(validation["checkedPairs"] == 270 and not validation["failures"] and validation["repositoryAstAdapterChecked"], "Synthetic parser input validation failed")
    plan = {r["id"]: r for r in m["trials"]}
    with (grid / "trials.jsonl").open() as f:
        observations = [json.loads(line) for line in f]
    require(len(plan) == len(m["trials"]) == len(observations) == 1080, "Duplicate, missing or extra trial")
    by_pred = collections.defaultdict(dict)
    cells = collections.defaultdict(set)
    seen = set()
    source_hashes = {}
    for row in observations:
        key = row["id"]
        require(key in plan and key not in seen, "Unknown or duplicated trial ID")
        seen.add(key)
        fields = ("path", "sourceSha256", "predicate", "predicateKey", "arm", "bindings", "types", "family")
        require(all(row[k] == plan[key][k] for k in fields), "Original synthetic input changed")
        path, name = row["path"], row["predicate"]
        if path not in source_hashes:
            source_hashes[path] = sha(source_root / path)
        require(row["sourceSha256"] == source_hashes[path], "Original synthetic source bytes changed")
        identity = (row["sourceSha256"], name)
        require(row["arm"] in ARMS and row["arm"] not in by_pred[identity], "Duplicate arm or predicate")
        require(row["status"] in ("SUCCESS", "TIMEOUT"), "Synthetic trial failed outside the deadline policy")
        if row["status"] == "SUCCESS":
            require(row["engineNanos"] > 0 and math.isfinite(row["runtimeSeconds"]) and row["runtimeSeconds"] > 0, "Invalid successful trial time")
        by_pred[identity][row["arm"]] = row
        cells[row["bindings"], row["types"]].add(identity)
    require(len(by_pred) == 540 and len(source_hashes) == 270 and all(set(x) == set(ARMS) for x in by_pred.values()), "Unpaired synthetic inputs")
    require(set(cells) == {(n, m) for n in range(2, 11) for m in range(1, n + 1)} and all(len(c) == 10 for c in cells.values()), "Wrong grid shape")
    allowed = set.intersection(*[{p for p, claims in by_pred.items() if claims[arm]["status"] == "SUCCESS"} for arm in ARMS])
    def one(arm, ids):
        selected = [by_pred[i][arm] for i in ids]
        good = [r for r in selected if r["status"] == "SUCCESS"]
        return dict(trials=len(selected), completed=len(good), timeouts=len(selected) - len(good),
                    medianEngineSeconds=statistics.median(r["engineNanos"] / 1e9 for r in good) if good else None,
                    medianWallSeconds=statistics.median(r["runtimeSeconds"] for r in good) if good else None)
    all_arms = {a:one(a, by_pred) for a in ARMS}
    matched = {a:one(a, allowed) for a in ARMS}
    for a in ARMS:
        require(all_arms[a]["completed"] == measured["all"][a]["successes"] and
                matched[a]["medianEngineSeconds"] == measured["matchedSuccessful"][a]["engineSecondsSuccessful"]["median"] and
                matched[a]["medianWallSeconds"] == measured["matchedSuccessful"][a]["runtimeSecondsSuccessful"]["median"], "Synthetic summary disagrees with its trial ledger")
    return dict(runId=m["runId"], sourceCommit=m["gitSha"], sourceManifestSha256=m["datasetManifestSha256"], seed=m["seed"], heap=m["heap"], workers=m["workers"],
                timeoutSeconds=int(m["timeoutSeconds"]), trials=len(plan), sourceModels=len(source_hashes), predicates=len(by_pred), cells=len(cells),
                all=all_arms, jointlyCompleted=len(allowed), matched=matched, completeCells=sum(c <= allowed for c in cells.values()),
                ratioOfMatchedMedians={k:matched["untyped"][k]/matched["typed"][k] for k in ("medianEngineSeconds", "medianWallSeconds")},
                multiType={a:one(a,{p for (n,t),ps in cells.items() if t>1 for p in ps}) for a in ARMS},
                byBinding={str(n):{a:one(a,{p for (v,t), ps in cells.items() if n==v for p in ps}) for a in ARMS} for n in range(2,11)},
                timeoutCells={a:[dict(bindings=n,types=t,count=one(a,ps)["timeouts"]) for (n,t),ps in sorted(cells.items()) if one(a,ps)["timeouts"]] for a in ARMS},
                inputHashes={p:sha(grid/p) for p in ("manifest.json","summary.json","validation.json","trials.jsonl")})
