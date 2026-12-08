"""Verify or reproduce the 286 paid native declaration controls."""

import argparse
from collections import defaultdict
import csv
import gzip
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys

HERE = Path(__file__).resolve().parent
BUNDLE = HERE.parents[1]
ROOT = HERE.parents[4]
sys.path.insert(0, str(BUNDLE / "native"))
import replay_shard

JARS = {
    "old": "7ba80c7e05dd831b4ebaed0b6c57d0e3821bbe7f5da273499c996bafd3d04da8",
    "new": "dc5fd5e904dbd22c151b6aab801c42d98e5504e3d65b87ac8686769f9583250b",
}
IDENTITY = ("kind", "left", "leftPredicate", "right", "rightPredicate")
JOB = ("kind", "left", "leftPredicate", "leftSha256", "right", "rightPredicate", "rightSha256", "expected", "ordinal")


def require(ok, message):
    if not ok:
        raise ValueError(message)


def digest(blob):
    return hashlib.sha256(blob).hexdigest()


def compare(row, received, arm):
    key = row["shard"] + "/" + row["ordinal"]
    require(all(row[k] == received[k] for k in IDENTITY) and int(row["ordinal"]) == received["ordinal"], key + " identity")
    cost = int(row["v36Score" if arm == "v36" else "expected"])
    require(cost == received["expected"] == received["fastDistance"] == received["certifiedDistance"], key + " cost")
    if arm == "old" and row["oldStatus"] == "UNCHECKABLE":
        require(received["status"] == "UNCHECKABLE" and received["reason"] == "MISSING_DECLARATIONSLICE"
                and received["checked"] is False and "fastSequenceSha256" not in received, key + " old refusal")
        return
    require(received["status"] == "MATCHED" and received["reason"] == "CHECKED_NATIVE_ACTIONS_EQUAL"
            and received["sequenceKind"] == "FLAT_ACTIONS", key + " verdict")
    for flag in ("checked", "endpointCorrespondenceChecked", "sourceCertificatesChecked", "fixedChoiceReplaysChecked",
                 "nativeSequencesEqual"):
        require(received[flag] is True, key + " " + flag)
    require(int(row[arm + "Actions"]) == received["fastActionCount"] == received["certifiedActionCount"]
            and row[arm + "SequenceSha256"] == received["fastSequenceSha256"] == received["certifiedSequenceSha256"],
            key + " commitment")


def audit():
    path = HERE / "receipt.tsv"
    require(digest(path.read_bytes()) == "a31a5b6a5ed79943a1ceee5343a9b4d463f4ffec3d34f7bb9931d9284e84f463", "receipt hash")
    with path.open() as stream:
        rows = list(csv.DictReader(stream, delimiter="\t"))
    per_shard = defaultdict(dict)
    sources = {}
    stored = HERE / "stored.jsonl.gz"
    require(digest(stored.read_bytes()) == "6b0122a891377d34027dee0d3c982825f2f6688601ce9c0e52ac4922d0060392", "stored row archive")
    with gzip.open(stored, "rb") as original:
        for row in rows:
            i = int(row["ordinal"])
            shard = per_shard[row["shard"]]
            require(i not in shard, "duplicate shard ordinal")
            shard[i] = row
            for side in ("left", "right"):
                name = row[side]
                if name not in sources:
                    sources[name] = digest((ROOT / "classified-data" / name).read_bytes())
                require(sources[name] == row[side + "Sha256"], "source hash " + name)
            if row["oldStored"] != "none":
                line = original.readline()
                require(digest(line) == row["storedRowSha256"], "stored raw line hash")
                compare(row, json.loads(line), "old")
        require(not original.readline(), "additional stored rows")
    for name, ordinals in per_shard.items():
        shard, previous = replay_shard.paths_for(int(name.split("-")[1]))
        require(shard == name, "historical shard")
        for i, row in ordinals.items():
            compare(row, previous[i], "v36")
    require(len(rows) == 286 and len(per_shard) == 50, "preflight cardinality")
    return rows, per_shard


def raw(directory, per_shard, arm):
    for name, ordinals in per_shard.items():
        seen = set()
        with (directory / (name + ".jsonl")).open() as stream:
            for record in map(json.loads, stream):
                i = record["ordinal"]
                if i in ordinals:
                    require(i not in seen, f"duplicate {name}/{i}")
                    compare(ordinals[i], record, arm)
                    seen.add(i)
        require(seen == ordinals.keys(), name + " missing raw rows")


def run(arm, jar, out, per_shard):
    require(digest(jar.read_bytes()) == JARS[arm], "experiment JAR hash")
    driver = replay_shard.RUNNER / "ExhaustiveNativeReplay.java"
    require(digest(driver.read_bytes()) == "d6eaa295c5351d82fe2c159d20f61f523fec671b4f02443a5102c8c65afed711", "driver hash")
    dep_receipt = BUNDLE.parent / "v3.6-preview/headline/run-receipt.json"
    deps = {r["path"]: r["sha256"] for r in json.loads(dep_receipt.read_bytes())["dependencies"]}
    libs = [ROOT / "lib" / name for name in replay_shard.LIBS]
    for p in libs:
        require(digest(p.read_bytes()) == deps["lib/" + p.name], "dependency " + p.name)
    out.mkdir()
    for name in ("inflight", "incidents", "temporal-witnesses", "classes", "plans"):
        (out / name).mkdir()
    cp = os.pathsep.join(str(p) for p in [jar, *libs])
    subprocess.run(["javac", "--release", "17", "-encoding", "UTF-8", "-cp", cp, "-d", out / "classes", driver], check=True)
    commands = []
    for name, ordinals in per_shard.items():
        plan = out / "plans" / (name + ".tsv")
        plan.write_text("".join("\t".join(r[k] for k in JOB) + "\n" for r in ordinals.values()))
        commands.append(f"{name}\t{plan}\t0\n")
    with (out / "worker.log").open("w") as log:
        subprocess.run(["java", "-Xmx500m", "-XX:ActiveProcessorCount=1", "-Dorg.slf4j.simpleLogger.defaultLogLevel=warn",
                        "-cp", str(out / "classes") + os.pathsep + cp, "is.fivefivefive.CanDis.ExhaustiveNativeReplay",
                        ROOT / "classified-data", out, "10"], input="".join(commands), text=True, stdout=log, stderr=log, check=True)
    raw(out / "inflight", per_shard, arm)


def final_registration(bundle):
    read = replay_shard.check.read
    sha = replay_shard.check.sha
    native = bundle / "native"
    headline = read(bundle / "headline/run-receipt.json")
    registered = read(native / "checks/registered.json")
    identity = read(native / "runner-identity.json")
    finished = read(native / "producer-complete.json")
    final = read(native / "final-results.json")
    summary = read(native / "independent/summary.json")
    run_id = (native / "run-id").read_text().strip()
    commit, jar = headline["git"]["commit"], headline["experimentJar"]["sha256"]
    rows = replay_shard.check.ROWS
    require(jar not in JARS.values() and headline["status"] == "complete" and headline["fullManifestVerified"] is True
            and commit == registered["commit"] == identity["engine"]["commit"] == final["commit"]
            and jar == registered["jar"] == identity["engine"]["jarSha256"] == final["jarSha256"],
            "final headline, native registration and completion must identify the distinct final producer")
    require(run_id == registered["uuid"] == identity["candidateRunId"] == finished["candidateRunId"]
            == final["nativeRunId"] == summary["candidateRunId"]
            and headline["runId"] == registered["sourceRun"] == finished["originalScoreRunId"] == final["headlineRunId"],
            "final native or score run ID differs")
    require(sha(native / "runner-identity.json") == registered["producerIdentitySha256"] == finished["identitySha256"]
            == final["producerIdentitySha256"] == summary["producerIdentitySha256"]
            and sha(native / "producer-complete.json") == final["producerCompletionSha256"]
            and sha(native / "independent/summary.json") == final["summarySha256"]
            and sha(bundle / "headline/ranking-scores.jsonl.gz") == final["rankingSha256"],
            "final producer registration, scalar or compact commitment hash differs")
    require(final["status"] == summary["status"] == "VERIFIED" and final["nonconforming"] == 0 and final["rows"] == rows
            and finished["completedShardStatusCounts"] == {"MATCHED": rows} and finished["completedShards"] == 1059,
            "incomplete final native census")
    return run_id, commit, jar


def compact(bundle, rows):
    run_id, commit, jar = final_registration(bundle)
    headline = bundle / "headline"
    cohort = bundle / "native/cohort"
    refs = {(r["source"], r["predicate"]): r for r in replay_shard.table(cohort / "reference-catalog.tsv")}
    sources = {r["source"]: r for r in replay_shard.table(cohort / "source-catalog.tsv")}
    selected = {r["left"] for r in rows}
    commitments = replay_shard.measured_entries(selected, bundle / "native/independent")
    scores = {}
    for source, ids, fast, certified in replay_shard.check.records(headline / "ranking-scores.jsonl.gz"):
        if source in selected:
            require(source not in scores and ids == sorted(set(ids)), "duplicate scalar source or reference")
            scores[source] = dict(zip(ids, zip(fast, certified, strict=True), strict=True))
    changes = []
    for r in rows:
        source, ref = sources[r["left"]], refs[r["right"], r["rightPredicate"]]
        rid, cost = int(r["referenceId"]), int(r["expected"])
        require(source["studentPredicate"] == r["leftPredicate"] and source["sourceSha256"] == r["leftSha256"]
                and ref["sourceSha256"] == r["rightSha256"] and int(ref["referenceId"]) == rid, "catalog endpoint")
        fast, certified = scores[r["left"]][rid]
        require(fast == certified, "final scalar disagreement on " + r["left"])
        actual = (fast, *commitments[r["left"]][rid])
        previous = (cost, "F", int(r["newActions"]), r["newSequenceSha256"])
        if actual != previous:
            changes.append({"shard": r["shard"], "ordinal": int(r["ordinal"]), "source": r["left"], "referenceId": rid,
                            "declarationRepair": previous, "final": actual})
    print(f"Final census {run_id} at {commit}, JAR {jar}. "
          f"{len(rows) - len(changes)} literal controls, {len(changes)} changed.")
    if changes:
        for change in changes:
            print(json.dumps(change, sort_keys=True))
        raise ValueError("Final scalar or commitment differences require review against the source pairs above")


def main():
    args = argparse.ArgumentParser(description=__doc__)
    subs = args.add_subparsers(dest="command", required=True)
    subs.add_parser("check", help="check original sources, measured v3.6 rows and all 125 saved projected rows")
    replay = subs.add_parser("replay", help="run both native arms from the specified producer on all 286 pairs")
    replay.add_argument("arm", choices=JARS)
    replay.add_argument("jar", type=Path)
    replay.add_argument("output", type=Path)
    official = subs.add_parser("official", help="compare final raw shard JSONL in an official results directory")
    official.add_argument("results", type=Path)
    final = subs.add_parser("compact", help="compare final release scalar and native commitments")
    final.add_argument("bundle", type=Path)
    a = args.parse_args()
    rows, shards = audit()
    if a.command == "replay":
        run(a.arm, a.jar.resolve(), a.output.resolve(), shards)
    elif a.command == "official":
        raw(a.results, shards, "new")
    elif a.command == "compact":
        compact(a.bundle.resolve(), rows)
    print(f"Verified {a.command} controls across {len(rows)} enrolled pairs and {len(shards)} shards.")


if __name__ == "__main__":
    main()
