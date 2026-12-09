"""Rebuild a registered v3.7 shard plan and replay it in one fresh JVM."""
import argparse
from collections import Counter
from contextlib import ExitStack
import csv
import gzip
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys
from zipfile import ZipFile

import verify_comparison as check

NATIVE = Path(__file__).resolve().parent
RUNNER = check.HISTORY / "reproduce/runner"
sys.path.insert(0, str(RUNNER))
from plans import create_plan

LIBS = ("AlloyASG-Release.jar", "slf4j-simple-2.0.20.jar", "commons-cli-1.11.0.jar", "json-java.jar",
        "slf4j-api-2.0.20.jar", "AlloyParser.jar", "AlloyASG.jar", "alloy.jar")


def table(path):
    with path.open() as stream:
        yield from csv.DictReader(stream, delimiter="\t")


def paths_for(index):
    name = f"shard-{index:04d}"
    binding = check.read(check.BASE / "shard-bindings.json")[index]
    with ZipFile(check.BASE / "raw" / f"rows-{index//50:03d}.zip") as archive:
        raw = archive.read(name + ".jsonl")
    check.require(binding["shard"] == name and hashlib.sha256(raw).hexdigest() == binding["resultSha256"],
                  "Historical selectors changed")
    return name, [json.loads(line) for line in raw.splitlines()]


def prepare_plan(index, cohort, plans, scores, out):
    name, rows = paths_for(index)
    manifest = check.read(cohort / "manifest.json")
    spec = manifest["shards"][index]
    check.require((name, len(rows)) == (spec["id"], spec["rows"]), "Shard layout changed")
    sources = {r["source"]: r for r in table(cohort / "source-catalog.tsv")}
    refs = {(r["source"], r["predicate"]): r for r in table(cohort / "reference-catalog.tsv")}
    selected = {r["left"] for r in rows}
    selected_scores = {}
    for source, ids, fast, cert in check.records(scores):
        if source in selected:
            check.require(source not in selected_scores and ids == sorted(set(ids)) and len(ids) == len(fast) == len(cert),
                          "Missing or duplicate scalar endpoints")
            selected_scores[source] = dict(zip(ids, zip(fast, cert)))
        if len(selected_scores) == len(selected):
            break
    inputs = out / "input.tsv"
    endpoints = []
    with inputs.open("w", encoding="utf-8", newline="") as stream:
        for ordinal, row in enumerate(rows):
            source, predicate = row["left"], row["leftPredicate"]
            ref = refs[row["right"], row["rightPredicate"]]
            ref_id = int(ref["referenceId"])
            fast, cert = selected_scores[source][ref_id]
            check.require(row["ordinal"] == ordinal and row["kind"] == "paid"
                          and predicate == sources[source]["studentPredicate"], "Changed submission role")
            fields = ["paid", source, predicate, sources[source]["sourceSha256"], ref["source"], ref["predicate"],
                      ref["sourceSha256"], str(fast)]
            if fast != cert:
                fields.append(str(cert))
            stream.write("\t".join(fields) + "\n")
            endpoints.append((source, ref_id, fast, cert))
    check.require(check.sha(inputs) == spec["sha256"], "Recreated native input differs from measured shard")
    plan = out / "plan.tsv"
    check.require(create_plan(inputs, plan) == check.read(plans)[name], "Execution plan differs from measured order")
    return name, plan, endpoints


def run_worker(repo, jar, out, name, plan):
    classes = out / "classes"
    classes.mkdir()
    for sub in ("inflight", "incidents"):
        (out / sub).mkdir()
    cp = os.pathsep.join(map(str, (jar, *(repo / "lib" / filename for filename in LIBS))))
    subprocess.run(["javac", "--release", "17", "-encoding", "UTF-8", "-cp", cp, "-d", classes,
                    RUNNER / "ExhaustiveNativeReplay.java"], check=True)
    cmd = ["java", "-Xms160m", "-Xmx400m", "-XX:MinHeapFreeRatio=40", "-XX:MaxHeapFreeRatio=70",
           "-XX:+UseParallelGC", "-XX:ParallelGCThreads=1", "-XX:ActiveProcessorCount=1", "-XX:+ExitOnOutOfMemoryError",
           "-cp", str(classes) + os.pathsep + cp, "is.fivefivefive.CanDis.ExhaustiveNativeReplay",
           repo / "classified-data", out, "2"]
    result = subprocess.run(cmd, input=f"{name}\t{plan}\t0\n", text=True, stdout=subprocess.PIPE, check=True)
    return json.loads(result.stdout)


def measured_entries(selected, folder=None):
    if folder is None:
        folder = NATIVE / "independent"
    summary = check.read(folder / "summary.json")
    index = folder / "source-index.tsv.gz"
    check.require(check.sha(index) == summary["sourceIndexSha256"], "Changed native source index")
    chunks = {r["path"]: r for r in summary["chunks"]}
    result = {}
    with gzip.open(index, "rt") as stream, ExitStack() as stack:
        opened = {}
        for r in csv.DictReader(stream, delimiter="\t"):
            if r["source"] not in selected:
                continue
            name = r["chunk"]
            if name not in opened:
                path = folder / name
                check.require(check.sha(path) == chunks[name]["sha256"], "Changed compact commitment chunk")
                opened[name] = stack.enter_context(gzip.open(path, "rb"))
            opened[name].seek(int(r["uncompressedOffset"]))
            source, entries = json.loads(opened[name].readline())
            check.require(source == r["source"] and len(entries) == int(r["comparisons"]), "Invalid native lookup")
            result[source] = {ref: (mode, size, digest) for ref, mode, size, digest in entries}
    check.require(result.keys() == selected, "Native commitments missing for selected submissions")
    return result


def verify_replay(out, name, ordinals, endpoints, witnesses):
    original = measured_entries({endpoints[i][0] for i in ordinals})
    inputs = (out / "input.tsv").read_text().splitlines()
    verdicts = Counter()
    with ExitStack() as stack:
        reader = check.witness_reader(stack, witnesses) if witnesses else None
        helper = check.replay.occurrences_helper(check.HISTORY)
        with (out / "inflight" / (name + ".jsonl")).open() as stream:
            for row, ordinal in zip(map(json.loads, stream), ordinals, strict=True):
                source, ref, fast, cert = endpoints[ordinal]
                fields = inputs[ordinal].split("\t")
                check.require(row["ordinal"] == ordinal and fast == cert and
                              (row["kind"], row["left"], row["leftPredicate"], row["right"], row["rightPredicate"])
                              == (fields[0], source, fields[2], fields[4], fields[5]), "Wrong replay endpoint")
                fresh = check.old_arm(row, fast)
                mode, size, program = original[source][ref]
                expected = check.arm({"F": check.FLAT, "T": check.TEMP}[mode], fast, size, program)
                category = check.classify(expected, fresh)
                if category == "literal":
                    verdicts["literal"] += 1
                    continue
                check.require(category is None and reader is not None,
                              f"Changed program at {name}/{ordinal}. A temporal translation requires --witnesses.")
                member = f"{name}/{ordinal}.json.gz"
                archived = helper.project(gzip.decompress(reader(member)), fast, size)
                check.require(helper.digest(archived["program"]) == program, "Archived temporal program differs")
                fresh_reader = check.witness_reader(stack, out / "temporal-witnesses")
                replayed = check.project(helper, fresh_reader, member, fresh)
                translated, _ = check.translation(helper, archived, replayed, expected, fresh)
                check.require(translated == check.OFFSET, f"Changed source-bound temporal program at {member}")
                verdicts["translated"] += 1
    return dict(verdicts)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("shard", type=int, choices=range(1059), metavar="0..1058")
    parser.add_argument("output", type=Path, help="new directory for this run")
    parser.add_argument("--jar", type=Path, required=True)
    parser.add_argument("--repo", type=Path, default=NATIVE.parents[3], help="producer checkout with lib and classified-data")
    parser.add_argument("--ordinal", type=int, help="run just this original ordinal after checking the whole plan")
    parser.add_argument("--witnesses", type=Path, help="archived v3.7 temporal witnesses for nonliteral comparisons")
    args = parser.parse_args()
    receipt = check.read(NATIVE.parent / "headline/run-receipt.json")
    check.require(check.sha(args.jar) == receipt["experimentJar"]["sha256"], "Wrong measured v3.7 JAR")
    check.require(check.sha(RUNNER / "ExhaustiveNativeReplay.java") == "d6eaa295c5351d82fe2c159d20f61f523fec671b4f02443a5102c8c65afed711"
                  and check.sha(RUNNER / "plans.py") == "ef1fe12e9193e754960bfe96bf452dcab454c277b8e6fbb51f84de04bfb08922",
                  "Measured driver or execution planner changed")
    deps = {r["path"]: r["sha256"] for r in receipt["dependencies"]}
    check.require(set(deps) == {"lib/" + name for name in LIBS}
                  and all(check.sha(args.repo / path) == pin for path, pin in deps.items()), "Native library bytes differ")
    out = args.output.resolve()
    out.mkdir()
    name, path, endpoints = prepare_plan(args.shard, NATIVE / "cohort", NATIVE / "independent/execution-plan-hashes.json",
                                          NATIVE.parent / "headline/ranking-scores.jsonl.gz", out)
    lines = path.read_text().splitlines()
    if args.ordinal is not None:
        check.require(0 <= args.ordinal < len(endpoints), "Ordinal outside shard")
        lines = [line for line in lines if int(line.rsplit("\t", 1)[1]) == args.ordinal]
        path = out / "selected.tsv"
        path.write_text(lines[0] + "\n")
    ordinals = [int(line.rsplit("\t", 1)[1]) for line in lines]
    run = run_worker(args.repo.resolve(), args.jar.resolve(), out, name, path)
    check.require(run["shard"] == name and run["rows"] == run["newRows"] == len(ordinals), "Incomplete native replay")
    verdicts = verify_replay(out, name, ordinals, endpoints, args.witnesses)
    print(json.dumps(dict(shard=name, rows=len(ordinals), orderedPrograms=verdicts), sort_keys=True))


if __name__ == "__main__":
    main()
