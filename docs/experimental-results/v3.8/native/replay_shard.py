"""Rebuild one v3.8 native shard and compare a fresh JVM replay with the published programs."""
import argparse
import csv
import gzip
import hashlib
import json
import os
import subprocess
import sys
from collections import Counter
from contextlib import ExitStack
from dataclasses import dataclass
from itertools import islice
from pathlib import Path

import verify as audit
from verify import NATIVE, fields, read, require, sha


@dataclass(frozen=True)
class Observation:
    source: str
    predicate: str
    target: str
    operator: str
    ordinal: int
    score: int
    count: int
    program: str
    witness: str | None

    def raw(self, program, witness):
        return audit.raw_result(self.source, self.predicate, self.target, self.operator, self.ordinal,
                                self.score, self.count, program, witness)


def table(path):
    with path.open(encoding="utf-8") as f:
        yield from csv.DictReader(f, delimiter="\t")


def runtime(repo, reg):
    runner = NATIVE / "runner"
    for filename in ("ExhaustiveNativeReplay.java", "plans.py"):
        require(sha(runner / filename) == reg["controls"]["runner/" + filename],
                "Changed registered replay source " + filename)
    libraries = []
    for dep in read(NATIVE / "enrollment.json")["orderedDependencies"]:
        path = repo / dep["path"]
        require(sha(path) == dep["sha256"], "Dependency changed " + dep["path"])
        libraries.append(path)
    sys.path[:0] = [str(runner), str(NATIVE / "checks"), str(NATIVE)]
    from plans import create_plan
    import occurrences
    return runner, libraries, create_plan, occurrences


def prepare_plan(index, out, reg, create_plan):
    cohort = NATIVE / "cohort"
    archive = NATIVE / "independent"
    summary = read(archive / "summary.json")
    for path, value in ((cohort / "manifest.json", reg["cohort"]),
                        (archive / "shard-bindings.json", summary["shardBindingsSha256"]),
                        (archive / "execution-plan-hashes.json", reg["plan"])):
        require(sha(path) == value, "Changed native evidence " + path.name)
    specs = read(cohort / "manifest.json")["shards"]
    spec = specs[index]
    name = f"shard-{index:04d}"
    fields(spec, id=name)
    binding = read(archive / "shard-bindings.json")[index]
    fields(binding, shard=name, inputSha256=spec["sha256"], rows=spec["rows"],
           planSha256=read(archive / "execution-plan-hashes.json")[name])
    # Shards preserve complete submissions in compact record order. Check this by
    # reconstructing both the exact TSV input and original JSONL output hashes.
    first = sum(s["submissions"] for s in specs[:index])
    selected = list(islice(audit.compact(NATIVE), first, first + spec["submissions"]))
    wanted = {source for source, _ in selected}
    scores = {}
    for source, ids, fast, certified in audit.rows(NATIVE.parent / "headline/ranking-scores.jsonl.gz"):
        if source in wanted:
            require(source not in scores and fast == certified and len(ids) == len(fast)
                    and all(type(s) is int and s > 0 for s in fast + certified),
                    "Invalid or disagreeing scalar values for " + source)
            scores[source] = (ids, fast)
    require(scores.keys() == wanted and len(wanted) == spec["submissions"], "Missing or duplicate submissions")
    sources = {r["source"]: r for r in table(cohort / "source-catalog.tsv") if r["source"] in wanted}
    refs = {int(r["referenceId"]): r for r in table(cohort / "reference-catalog.tsv")}
    temporal = {key: current for key, current in audit.rows(NATIVE / "temporal-digests.jsonl.gz")
                if key.startswith(name + "/")}
    inputs = out / "input.tsv"
    result = hashlib.sha256()
    observed = []
    with inputs.open("wb") as stream:
        for path, entries in selected:
            src = sources[path]
            ids, fast = scores[path]
            for ref_id, distance, (rid, mode, count, program) in zip(ids, fast, entries, strict=True):
                require(ref_id == rid and mode in ("F", "T"), "Changed reference or unknown mode")
                ref = refs[rid]
                values = ["paid", path, src["studentPredicate"], src["sourceSha256"],
                          ref["source"], ref["predicate"], ref["sourceSha256"], str(distance)]
                stream.write(("\t".join(values) + "\n").encode())
                ordinal = len(observed)
                witness = temporal.pop(f"{name}/{ordinal}.json.gz") if mode == "T" else None
                item = Observation(path, values[2], values[4], values[5], ordinal, distance, count, program, witness)
                result.update(item.raw(program, witness))
                observed.append(item)
    require(not temporal and len(observed) == spec["rows"] and sha(inputs) == binding["inputSha256"]
            and result.hexdigest() == binding["resultSha256"], "Failed to reconstruct measured shard " + name)
    plan = out / "plan.tsv"
    require(create_plan(inputs, plan) == binding["planSha256"], "Changed execution order")
    return name, plan, observed


def select_plan(plan, ordinal, size):
    lines = plan.read_bytes().splitlines(keepends=True)
    order = [int(line.rsplit(b"\t", 1)[1]) for line in lines]
    require(sorted(order) == list(range(size)), "Incomplete plan or duplicate ordinal")
    if ordinal is None:
        return plan, order
    require(0 <= ordinal < size, "Ordinal outside shard")
    subset = plan.with_name("selected.tsv")
    subset.write_bytes(lines[order.index(ordinal)])
    return subset, [ordinal]


def run_worker(repo, jar, runner, libraries, out, name, plan, count):
    identity = read(NATIVE / "runner-identity.json")
    fields(identity["registeredHeapPolicy"], collector="parallel-one", initialMiB=160, maximumMiB=400,
           minFreeRatio=40, maxFreeRatio=70)
    fields(identity["initialControl"], referenceCache=2)
    classes = out / "classes"
    for folder in (classes, out / "inflight", out / "incidents"):
        folder.mkdir()
    cp = os.pathsep.join(map(str, (jar, *libraries)))
    subprocess.run(["javac", "--release", "17", "-encoding", "UTF-8", "-cp", cp, "-d", classes,
                    runner / "ExhaustiveNativeReplay.java"], check=True)
    for cls in classes.rglob("*.class"):
        key = "runner-classes/" + cls.relative_to(classes).as_posix()
        require(sha(cls) == identity["files"][key], "JVM driver bytecode changed " + key)
    with gzip.open(NATIVE / "shard-receipts.jsonl.gz", "rb") as stream:
        index = int(name.split("-")[1])
        record = json.loads(next(islice(stream, index, None)))
    require(audit.digest(record.encode()) == read(NATIVE / "independent/shard-bindings.json")[index]["receiptSha256"],
            "Wrong worker receipt")
    heap = json.loads(record)["heapMiB"]
    require(type(heap) is int and 400 <= heap <= 1700, "Invalid worker memory budget")
    command = ["java", "-Xms160m", f"-Xmx{heap}m", "-XX:MinHeapFreeRatio=40", "-XX:MaxHeapFreeRatio=70",
               "-XX:+UseParallelGC", "-XX:ParallelGCThreads=1", "-XX:ActiveProcessorCount=1",
               "-XX:+ExitOnOutOfMemoryError", "-cp", str(classes) + os.pathsep + cp,
               "is.fivefivefive.CanDis.ExhaustiveNativeReplay", repo / "classified-data", out, "2"]
    result = subprocess.check_output(command, input=f"{name}\t{plan}\t0\n", text=True)
    fields(json.loads(result), shard=name, rows=count, newRows=count)


def verify_replay(out, name, order, observed, helper, archive):
    verdicts = Counter()
    with (out / "inflight" / (name + ".jsonl")).open("rb") as stream:
        for line, ordinal in zip(stream, order, strict=True):
            row = json.loads(line)
            expected = observed[ordinal]
            program = expected.program
            witness = None
            if expected.witness is not None:
                program = row["fastSequenceSha256"]
                witness = row["temporalWitnessSha256"]
            # Only the temporal capture and its program can vary with allocation in a fresh JVM.
            required = json.loads(expected.raw(program, witness))
            require(json.dumps(required, sort_keys=True) == json.dumps(row, sort_keys=True),
                    f"Changed endpoint, distance, action count, flat program or replay flag at {name}:{ordinal}")
            key = f"{name}/{ordinal}.json.gz"
            if witness is None:
                verdicts["literal"] += 1
                continue
            arm = audit.temporal_arm(expected.score, expected.count, program, witness)
            fresh = audit.projection(helper, (out / "temporal-witnesses" / key).read_bytes(), arm)
            if program == expected.program:
                verdicts["literal"] += 1
                continue
            require(archive is not None, f"Temporal comparison at {key} needs --witnesses")
            arm = audit.temporal_arm(expected.score, expected.count, expected.program, expected.witness)
            blob = (archive / key).read_bytes() if isinstance(archive, Path) else archive.read(key)
            prior = audit.projection(helper, blob, arm)
            delta = helper.offset_between(prior, fresh)
            require(delta != 0 and helper.offset_between(fresh, prior) == -delta, "Invalid occurrence translation")
            for data, offset, other in ((prior, delta, program), (fresh, -delta, expected.program)):
                require(helper.digest(helper.archived_label_reconstruction(data["program"], offset)) == other,
                        "Different source-bound temporal program at " + key)
            verdicts[audit.TRANSLATED] += 1
    return dict(verdicts)


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("shard", type=int, help="zero-based shard number in the published cohort manifest")
    cli.add_argument("output", type=Path, help="new output directory")
    cli.add_argument("--repo", type=Path, default=audit.REPO, help="checkout with the corpus, libraries and driver")
    cli.add_argument("--jar", type=Path, help="measured v3.8 experiment JAR, required for JVM replay")
    cli.add_argument("--ordinal", type=int, help="only replay this original ordinal after checking the whole shard")
    cli.add_argument("--witnesses", type=Path, help="v3.8 temporal ZIP or extracted directory for nonliteral comparisons")
    cli.add_argument("--plan-only", action="store_true", help="verify the shard and regenerate the plan without Java")
    args = cli.parse_args()
    if not args.plan_only and args.jar is None:
        cli.error("--jar is required for JVM replay")
    repo = args.repo.resolve()
    reg = audit.check_provenance(NATIVE, repo, NATIVE.parent / "headline", args.jar)
    count = len(read(NATIVE / "cohort/manifest.json")["shards"])
    if not 0 <= args.shard < count:
        cli.error(f"shard must be between 0 and {count - 1}")
    runner, libraries, create_plan, helper = runtime(repo, reg)
    out = args.output.resolve()
    out.mkdir()
    name, plan, observed = prepare_plan(args.shard, out, reg, create_plan)
    plan, order = select_plan(plan, args.ordinal, len(observed))
    report = dict(shard=name, nativeRunId=reg["uuid"], headlineRunId=reg["sourceRun"], rows=len(order),
                  planSha256=sha(out / "plan.tsv"), replayed=False)
    if not args.plan_only:
        with ExitStack() as stack:
            archive = args.witnesses
            if archive is not None and not archive.is_dir():
                archive = audit.witnesses(stack, archive, read(NATIVE / "temporal-witnesses.json"))
            run_worker(repo, args.jar.resolve(), runner, libraries, out, name, plan, len(order))
            verdicts = verify_replay(out, name, order, observed, helper, archive)
            report.update(replayed=True, jarSha256=reg["jar"], orderedPrograms=verdicts)
    print(json.dumps(report, sort_keys=True))


if __name__ == "__main__":
    main()
