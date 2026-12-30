"""Run the v3.8.3 warm observer on single-type inputs alone, with a full warmup pass."""
import argparse
import csv
import gzip
import hashlib
import json
import os
import subprocess
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parents[2]
BASE = REPO / "docs/experimental-results/v3.8.3"


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("work", type=Path, help="Directory containing the baseline warm input schedules")
    parser.add_argument("baseline", type=Path)
    parser.add_argument("candidate", type=Path)
    args = parser.parse_args()
    jars = [args.baseline.resolve(), args.candidate.resolve()]
    runs = json.loads((HERE / "regression.json").read_bytes())["runs"]
    assert [sha(j) for j in jars] == [r["jar"] for r in runs]
    libs = json.loads((BASE / "headline/reproduction/dependencies.json").read_bytes())
    assert all(sha(REPO / lib["path"]) == lib["sha256"] for lib in libs)
    out = args.work.resolve() / "uniform"
    out.mkdir()
    cp = os.pathsep.join(str(REPO / lib["path"]) for lib in libs)
    subprocess.run(["javac", "--release", "17", "-proc:none", "-cp", f"{jars[0]}{os.pathsep}{cp}",
                    "-d", out, BASE / "slot-analysis/probe/SlotAudit.java"], check=True)
    with gzip.open(BASE / "headline/synthetic/trials.jsonl.gz", "rt") as f:
        trials = {(r["path"], r["predicate"]): r for r in map(json.loads, f)
                  if r["types"] == 1 and r["bindings"] <= 8 and r["arm"] == "typed"}
    assert len(trials) == 70

    def worker(shard):
        schedule = args.work / f"warm-baseline{block}/inputs-{shard}.tsv"
        rows = [line for line in schedule.read_text().splitlines()
                if tuple(line.split("\t")[:2]) in trials]
        path = out / f"{block}-{shard}.tsv"
        path.write_text("\n".join(rows + rows) + "\n")
        result = subprocess.run(
            ["java", "-XX:ActiveProcessorCount=1", "-Xmx768m", "-XX:+UseSerialGC",
             "-Dorg.slf4j.simpleLogger.defaultLogLevel=warn", "-cp",
             os.pathsep.join((str(jars[version]), cp, str(out))), "is.fivefivefive.CanDis.core.egraph.SlotAudit",
             REPO / "synthetic-data/slot-typing-grid", path, str((shard + block) % 2)],
            capture_output=True, text=True, timeout=300, check=True)
        samples = list(csv.reader(result.stdout.splitlines(), delimiter="\t"))
        length = sum(2 * int(x.split("\t")[7]) for x in rows)
        assert length and len(samples) == 2 * length
        assert all(a[:5] == b[:5] and a[-1] == b[-1] for a, b in zip(samples[:length], samples[length:]))
        return samples[length:]

    with gzip.open(out / "uniform.csv.gz", "xt") as f, ThreadPoolExecutor(5) as pool:
        writer = csv.writer(f, lineterminator="\n")
        writer.writerow(["version", "block", "source", "predicate", "arm", "round", "order",
                         "adaptCpuNs", "reprCpuNs", "adaptBytes", "reprBytes", "digest"])
        for block in range(8):
            for version in ((0, 1) if block % 4 in (0, 3) else (1, 0)):
                print("block", block, "version", version, flush=True)
                for samples in pool.map(worker, range(5)):
                    for path, pred, arm, *rest in samples:
                        writer.writerow([("baseline", "candidate")[version], block, path, pred,
                                         ("untyped", "typed")[int(arm)], *rest])


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Run with assertions enabled")
    main()
