"""Isolate the Fast arm in four fresh JVMs. Use the same corpus and ordered library set."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import statistics
import subprocess
import time

from compare_runs import compare, load, require, table

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def execute(args):
    receipt = load(HERE / "headline/run-receipt.json")
    study = load(HERE / "regression.json")
    libs = load(HERE / "headline/reproduction/dependencies.json")
    for lib in libs:
        require(digest(ROOT / lib["path"]) == lib["sha256"], lib["path"])
    jars = [p.resolve() for p in args.jars]
    require([digest(jar) for jar in jars] == [r["jar"] for r in study["runs"]], "Unexpected JARs")
    corpus = ROOT / "classified-data"
    paths = sorted(corpus.rglob("*.als"))
    require(len(paths) == receipt["dataset"]["fileCount"] and
            sum(p.stat().st_size for p in paths) == receipt["dataset"]["byteCount"], "Unexpected corpus")
    tree = subprocess.check_output(["git", "rev-parse", "HEAD:classified-data"], text=True, cwd=ROOT).strip()
    require(tree == load(HERE / "headline/reproduction/cohort.json")["tree"]
            and not subprocess.check_output(["git", "status", "--porcelain", "--", "classified-data"], cwd=ROOT),
            "Corpus tree mismatch")
    report = dict(corpusTree=tree, workers=16, heap="6g", runs=[])
    target = args.out.resolve()
    target.mkdir()
    for i, j in enumerate([0, 1, 1, 0]):
        identity = study["runs"][j]
        folder = target / str(i)
        folder.mkdir()
        cp = os.pathsep.join(map(str, [jars[j], *(ROOT / lib["path"] for lib in libs)]))
        cmd = ["java", "-XX:ActiveProcessorCount=16", "-Xms32m", "-Xmx6g", "-cp", cp,
               "is.fivefivefive.CanDis.EGraphAblationStudy", "--input", corpus, "--output", folder,
               "--engine", "canonical", "--threads", "16"]
        with (folder / "run.log").open("xb") as log:
            start = time.monotonic()
            subprocess.run(cmd, cwd=ROOT, stdout=log, stderr=subprocess.STDOUT, check=True)
            wall = time.monotonic() - start
        metrics = dict(line.split("=", 1) for line in (folder / "metrics.properties").read_text().splitlines()
                       if "=" in line and not line.startswith("#"))
        result = dict(jar=identity["jar"], processSeconds=round(wall, 3),
                      engineCpuSeconds=int(metrics["engineCpuNanos"])/1e9,
                      pairSha256=digest(folder / "pairs.csv"))
        require(metrics["successes"] == "61598" and metrics["failures"] == "0", result)
        report["runs"].append(result)
        print(i, result, flush=True)
    for i, result in enumerate(report["runs"]):
        values = compare(table(args.pairs), table(target / str(i) / "pairs.csv"), 61598, "arm")
        result.update(values)
        require(values["distanceSum"] == study["paired"]["distanceSum"], values)
    report["means"] = [{key: statistics.mean(report["runs"][i][key] for i in group)
                        for key in ["processSeconds", "engineCpuSeconds"]} for group in [(0, 3), (1, 2)]]
    print(report["means"], flush=True)
    (target / "repeat.json").write_text(json.dumps(report, indent=2, sort_keys=True)+"\n")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--jars", type=Path, nargs=2, required=True, metavar=("OLD", "NEW"))
    parser.add_argument("--pairs", type=Path, required=True, help="Original Fast arm pairs.csv")
    parser.add_argument("--out", type=Path, required=True)
    execute(parser.parse_args())
