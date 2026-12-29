#!/usr/bin/env python3
"""Replay independent reference scores, oracle links, and temporal controls on the measured JAR."""
import argparse
import collections
import concurrent.futures
import gzip
import hashlib
import itertools
import json
import os
from pathlib import Path
import subprocess


ROOT = Path(__file__).resolve().parents[3]
READERS = ROOT / "docs/experimental-results/v3.8"


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def require(test, why):
    if not test:
        raise ValueError(why)


def lines(path):
    with gzip.open(path, "rt") as stream:
        yield from map(json.loads, stream)


def groups(references, target):
    by_group = collections.defaultdict(list)
    with target.open("x") as out:
        print("referenceId", "questionSet", "invariantId", "name", "kind",
              "source", "predicate", "sourceSha256", sep="\t", file=out)
        for i, item in enumerate(lines(references)):
            pool = tuple(item["group"])
            require(item["id"] == i and (item["kind"] == "oracle") == (not by_group[pool]), item)
            by_group[pool].append(i)
            print(i, *pool, item["name"], item["kind"], item["source"],
                  item["operator"], item["sha"], sep="\t", file=out)
    require(len(by_group) == 181 and sum(map(len, by_group.values())) == 4323, "Reference enrollment")
    return by_group


def partition(pools, workers):
    # Each tile touches at most 32 independently prepared references.
    # Only the execution schedule changes. Recount the exact set before use.
    blocks = []
    all_pairs = set()
    for ids in pools.values():
        all_pairs.update(itertools.combinations(ids, 2))
        for i in range(0, len(ids), 16):
            for j in range(i, len(ids), 16):
                block = [(a, b) for a in ids[i:i+16] for b in ids[j:j+16] if a < b]
                if block:
                    blocks.append(block)
    work = [[] for _ in range(workers)]
    for block in sorted(blocks, key=len, reverse=True):
        min(work, key=len).extend(block)
    require(len(all_pairs) == sum(map(len, work)) == 124207 and
            set(itertools.chain.from_iterable(work)) == all_pairs, "Reference pair partition")
    return work, all_pairs


def replay(args):
    study = args.headline.resolve()
    directory = args.output.resolve()
    directory.mkdir()
    work = directory / "work"
    work.mkdir()
    for part in ("comparison-reduction", "reference-scalars", "temporal-controls"):
        (directory / part).mkdir()
    receipt = json.loads((study / "run-receipt.json").read_bytes())
    require(receipt["status"] == "complete" and receipt["experimentJar"]["sha256"] == sha(args.jar), "JAR mismatch")
    libs = [ROOT / r["path"] for r in json.loads((study / "reproduction/dependencies.json").read_text())]
    measured = {ROOT / x["path"]: x["sha256"] for x in receipt["dependencies"]}
    require(len(libs) == len(measured) == 8 and {p: sha(p) for p in libs} == measured, "Classpath mismatch")
    cp = os.pathsep.join(map(str, [args.jar.resolve(), *libs]))
    readers = [READERS / x for x in ["reference-scalars/PoolScalars.java",
                                    "comparison-reduction/OracleFirst.java",
                                    "temporal-controls/CheckStaticTemporal.java"]]
    subprocess.run(["javac", "--release", "17", "-proc:none", "-encoding", "UTF-8",
                    "-d", work, "-cp", cp, *readers], check=True, cwd=ROOT)
    java = ["java", "-ea", "-XX:+UseParallelGC", "-XX:ParallelGCThreads=1",
            "-XX:ActiveProcessorCount=1", "-Dorg.slf4j.simpleLogger.defaultLogLevel=warn",
            "-cp", str(work) + os.pathsep + cp]
    references = study / "inputs/references.jsonl.gz"
    decisions = study / "correct-pool-pairs.jsonl.gz"
    parity = study / "ranking-score-parity.json"
    catalog = directory / "reference-scalars/reference-catalog.tsv"
    pools = groups(references, catalog)
    plans, expected = partition(pools, args.workers)
    oracle = directory / "comparison-reduction/oracle.tsv"
    temporal = directory / "temporal-controls/outcomes.tsv"

    def scalar(i):
        path = work / f"pairs-{i}.tsv"
        result = work / f"scores-{i}.tsv"
        path.write_text("".join(f"{a}\t{b}\n" for a, b in plans[i]))
        ack = subprocess.run([*java, "-Xms120m", "-Xmx1300m", "-Dacgn.pool.cache=32",
                              "is.fivefivefive.CanDis.PoolScalars", ROOT / "classified-data", catalog],
                             input=f"{path}\t{result}\n", text=True, stdout=subprocess.PIPE,
                             check=True, cwd=ROOT)
        require(int(ack.stdout.strip()) == len(plans[i]), f"Truncated scalar shard {i}")
        print("Completed scalar shard", i, len(plans[i]), flush=True)
        return result

    with concurrent.futures.ThreadPoolExecutor(max_workers=args.workers) as pool:
        jobs = [pool.submit(scalar, i) for i in range(args.workers)]
        with temporal.open("xb") as f:
            # The archived replay uses the solver's default JVM assertion settings.
            # Keep project assertions enabled. Global -ea trips PardinusSolver.solveAll
            # on static translations of temporal constants, before either solver result.
            temporal_java = ["-ea:is.fivefivefive..." if flag == "-ea" else flag for flag in java]
            subprocess.run([*temporal_java, "-Xmx384m", "is.fivefivefive.CanDis.CheckStaticTemporal",
                            READERS / "temporal-controls/paths.txt"], stdout=f, check=True, cwd=ROOT)
        require(temporal.read_bytes() == (READERS / "temporal-controls/outcomes.tsv").read_bytes(),
                "Changed temporal controls")
        subprocess.run([*java, "-Xmx3g", "is.fivefivefive.CanDis.augmentation.OracleFirst", references,
                        oracle], check=True, cwd=ROOT)
        scores = {}
        for job in jobs:
            for row in job.result().read_text().splitlines():
                a, b, fast, certified = map(int, row.split("\t"))
                require(fast == certified >= 0 and (a, b) not in scores, row)
                scores[a, b] = fast
    require(scores.keys() == expected, "Missing reference pair")
    links = {}
    for row in oracle.read_text().splitlines():
        a, b, fast, certified, proof = map(int, row.split("\t"))
        require(fast == certified == scores[a, b] and (a, b) not in links and proof == int(fast > 0), row)
        links[a, b] = bool(proof)
    require(links.keys() == {(ids[0], b) for ids in pools.values() for b in ids[1:]}, "Oracle membership")
    ids = {(*r["group"], r["source"], r["name"]): r["id"] for r in lines(references)}
    for r in lines(decisions):
        pair = tuple(sorted(ids[r["questionSet"], r["invariantId"], r[k+"Source"], r[k]]
                            for k in ("left", "right")))
        expected.remove(pair)
        zero = scores[pair] == 0
        require(zero is r["structuralZero"], pair)
        if pair in links:
            require(links[pair] == (not zero and bool(r["structuralRules"])), pair)
    require(not expected, "Missing reference decisions")
    ledger = directory / "reference-scalars/scores.tsv.gz"
    data = "".join(f"{a}\t{b}\t{s}\t{s}\n" for (a, b), s in sorted(scores.items()))
    ledger.write_bytes(gzip.compress(data.encode(), mtime=0))
    report = dict(status="VERIFIED", producer=dict(runId=receipt["runId"], commit=receipt["git"]["commit"],
                  jarSha256=sha(args.jar), decisions=sha(decisions), parity=sha(parity), references=sha(references)),
                  scalarPairs=len(scores), disagreements=0, directZeros=sum(n == 0 for n in scores.values()),
                  oracleLinks=len(links), additionalProofs=sum(links.values()), staticTemporalCases=17,
                  scoresSha256=sha(ledger), catalogSha256=sha(catalog), oracleSha256=sha(oracle),
                  temporalSha256=sha(temporal), readers={str(p.relative_to(ROOT)): sha(p) for p in readers})
    (directory / "reference-scalars/summary.json").write_text(json.dumps(report, indent=2, sort_keys=True)+"\n")
    print(json.dumps(report, sort_keys=True))


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--headline", type=Path, default=Path(__file__).resolve().parent / "headline")
    cli.add_argument("--jar", type=Path, required=True)
    cli.add_argument("--output", type=Path, required=True)
    cli.add_argument("--workers", type=int, choices=range(1, 9), default=6)
    replay(cli.parse_args())
