"""Recount the two natural slot treatments in a CanDis five-stage compact. Python 3.10+."""
import argparse
import csv
import hashlib
import io
import json
import math
import statistics
import zipfile
from collections import Counter, defaultdict
from itertools import zip_longest
from pathlib import Path

ARMS = ("slotted-egraph", "slotted-egraph-typed")
BILLION = 10**9
COLUMNS = ("parseCpuNanos", "adapterCpuNanos", "comparisonCpuNanos", "engineCpuNanos",
           "totalCpuNanos", "parseNanos", "engineNanos", "totalNanos", "distance",
           "eclasses", "enodes", "slots", "slotMappings", "estimatedBytes")


def check(condition, reason):
    if not condition:
        raise ValueError(reason)


def median_ns(rows):
    return round(statistics.median(rows) / 1000, 3)


def summarize(rows, runs=None):
    acc = {}
    for i, arm in enumerate(("untyped", "typed")):
        series = [row[i] for row in rows]
        totals = {key: sum(r[key] for r in series) for key in COLUMNS}
        cpu = sorted(r["engineCpuNanos"] for r in series)
        out = dict(cpuSeconds={k.removesuffix("CpuNanos"): v/BILLION for k, v in totals.items()
                               if k.endswith("CpuNanos")},
                   taskElapsedSeconds={k.removesuffix("Nanos"): totals[k]/BILLION
                                       for k in ("parseNanos", "engineNanos", "totalNanos")},
                   engineCpuMedianUs=median_ns(cpu),
                   engineCpuP95Us=cpu[math.ceil(0.95*len(cpu))-1]/1000,
                   engineCpuP99Us=cpu[math.ceil(0.99*len(cpu))-1]/1000,
                   engineCpuMaxUs=cpu[-1]/1000,
                   totalDistance=totals["distance"],
                   zeros=sum(r["distance"] == 0 for r in series),
                   means={k: round(totals[k]/len(rows), 4)
                          for k in ("enodes", "eclasses", "slots", "slotMappings", "estimatedBytes")})
        if runs is not None:
            r = runs[i]
            check(r["engineCpuNanos"] == totals["engineCpuNanos"]
                  and r["engineTaskNanos"] == totals["engineNanos"]
                  and r["totalDistance"] == out["totalDistance"]
                  and r["distancePairs"] == len(rows) and r["equivalentPairs"] == out["zeros"],
                  "Summary differs from pairs")
            out["wallSeconds"] = r["processElapsedSeconds"]
            out["processCpuSeconds"] = round(r["processSystemSeconds"]+r["processUserSeconds"], 3)
            out["wallLoopSeconds"] = r["wallNanos"]/BILLION
            out["concurrentTaskCount"] = totals["totalNanos"]/r["wallNanos"]
        acc[arm] = out
    delta = [u["engineCpuNanos"] - t["engineCpuNanos"] for u, t, _ in rows]
    acc.update(n=len(rows), typedEngineFaster=sum(x>0 for x in delta),
               typedEngineSlower=sum(x<0 for x in delta),
               typedEngineSavingsSeconds=sum(delta)/BILLION,
               medianCpuChangeUs=median_ns([-x for x in delta]),
               lowerDistance=sum(t["distance"] < u["distance"] for u, t, _ in rows),
               higherDistance=sum(t["distance"] > u["distance"] for u, t, _ in rows))
    return acc


def stream(raw):
    return csv.DictReader(io.StringIO(raw.decode(), newline=""))


def analyze(study):
    checksums = {k:v for v,k in (line.split("  ",1) for line in (study/"HEADLINE-SHA256SUMS").read_text().splitlines())}
    for name in ("arms/inputs.zip","run-receipt.json","natural-slot-typing.json"):
        check(hashlib.sha256((study/name).read_bytes()).hexdigest() == checksums[name], name)
    run = json.loads((study/"run-receipt.json").read_bytes())
    comp = json.loads((study/"natural-slot-typing.json").read_bytes())
    manifest = comp["runManifest"]
    check(run["status"] == "complete" and run["git"] == {"commit":manifest["gitSha"], "dirty":False}
          and run["dataset"]["sha256"] == manifest["datasetSha256"] and not manifest["dirtyTree"]
          and comp["threadCount"] == 16 and comp["maxHeap"] == "6g", "Wrong producer")
    with zipfile.ZipFile(study/"arms/inputs.zip") as archive:
        data = [archive.read(f"slot-typing-natural/{arm}/pairs.csv") for arm in ARMS]
    result = dict(runId=run["runId"], producer=manifest["gitSha"], dataset=manifest["datasetSha256"],
                  armOrder=[arm["engine"] for arm in comp["runs"]],
                  pairFileHashes={arm:hashlib.sha256(b).hexdigest() for arm,b in zip(ARMS,data)})
    rows = []
    bySize, byTypes, byBlock = defaultdict(list), defaultdict(list), defaultdict(list)
    seen = set()
    structural = hashlib.sha256()
    events = Counter()
    runs = [next(r for r in comp["runs"] if r["engine"] == arm) for arm in ARMS]
    for pos, pair in enumerate(zip_longest(*map(stream,data))):
        u,t = pair
        check(u and t and u["relativePath"] == t["relativePath"] and u["relativePath"] not in seen, "Pair identity")
        path = u["relativePath"]
        seen.add(path)
        check(all(row["success"]=="true" and (row["distance"]=="0") == (row["equivalent"]=="true") for row in pair)
              and t["equivalent"]==u["equivalent"] and u["status"] == t["status"], path)
        types = []
        for side in ("left","right"):
            field = side+"SourceSlotsByType"
            counts = json.loads(u[field])
            check(counts == json.loads(t[field]) and sum(counts.values()) == int(u[side+"SourceSlots"])
                  == int(t[side+"SourceSlots"]) and "<unknown>" not in counts, path)
            types.append(counts)
        for row in pair:
            item = {k:json.loads(v) if k.endswith("ByType") else v for k,v in row.items() if not k.endswith("Nanos")}
            structural.update((json.dumps(item,sort_keys=True,separators=(",",":"))+"\n").encode())
        a,b = ({k:int(row[k]) for k in COLUMNS} for row in pair)
        check(min(a["engineCpuNanos"],b["engineCpuNanos"])>0, path)
        row = (a,b,path)
        rows.append(row)
        n = max(sum(c.values()) for c in types)
        eligibility = ("mixed" if max(map(len,types))>1 else "single" if n else "noBinders")
        bySize[str(n)].append(row)
        byTypes[eligibility].append(row)
        byBlock[eligibility + (" 0-2" if n<=2 else " 3-5" if n<=5 else " 6+")].append(row)
        events["noSideWithTwoBinders"] += n < 2
        events["noSideWithThreeBinders"] += n < 3
        events["noSideWithFiveBinders"] += n < 5
        events["noSideWithSixBinders"] += n < 6
        events["noSideWithSevenBinders"] += n < 7
    check(len(rows)==61598 and len(seen)==61598, "Missing pair")
    result["rowHashExcludingTiming"] = structural.hexdigest()
    result["all"] = summarize(rows,runs)
    result["bindingCounts"] = events
    for key, groups in (("byMaxSourceSlots",bySize),("bySourceTypeMix",byTypes),("byMixAndSize",byBlock)):
        result[key] = {group: summarize(subset) for group,subset in groups.items()}
    def saved(row):
        return row[0]["engineCpuNanos"] - row[1]["engineCpuNanos"]
    byCost = sorted(rows,key=lambda row:row[0]["engineCpuNanos"],reverse=True)
    result["byUntypedCost"] = {str(n): summarize(byCost[:n]) for n in (10,100,616)}
    result["excludeFirstRows"] = {str(n): summarize(rows[n:]) for n in (1000,5000)}
    sorted_savings = sorted(rows,key=saved,reverse=True)
    result["excludingTwoLargestSavings"] = summarize(sorted_savings[2:])
    result["topSavings"] = [dict(path=p, untypedCpuMs=u["engineCpuNanos"]/1e6, typedCpuMs=t["engineCpuNanos"]/1e6)
                            for u,t,p in sorted_savings[:10]]
    return result


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("headline", type=Path, help="Directory containing HEADLINE-SHA256SUMS")
    cli.add_argument("--output", type=Path)
    args = cli.parse_args()
    output = json.dumps(analyze(args.headline),indent=2,sort_keys=True)+"\n"
    if args.output:
        args.output.write_text(output)
    else:
        print(output,end="")
