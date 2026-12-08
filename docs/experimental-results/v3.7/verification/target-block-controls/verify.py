"""Check the productionLineNew/inv2 native transition against its frozen input rows."""

import argparse
from collections import Counter
from functools import lru_cache
import hashlib
import json
from pathlib import Path
import sys
from zipfile import ZipFile

HERE = Path(__file__).resolve().parent
BUNDLE = HERE.parents[1]
ROOT = HERE.parents[4]
sys.path.insert(0, str(BUNDLE / "native"))
sys.path.insert(0, str(BUNDLE / "native/checks"))
import replay_shard
from native_commitment import check_programs

require, sha = replay_shard.check.require, replay_shard.check.sha
SHARDS = range(302, 309)
STOP = ("shard-0305", 93)
IDENTITY = ("kind", "left", "leftPredicate", "right", "rightPredicate")


@lru_cache(maxsize=None)
def source_hash(relative):
    return sha(ROOT / "classified-data" / relative)


def encoded(rows):
    data = "".join(json.dumps(row, separators=(",", ":")) + "\n" for row in rows).encode()
    return hashlib.sha256(data).hexdigest()


def project(record):
    old = record["status"] == "MISMATCH"
    require(record["sequenceKind"] == "FLAT_ACTIONS" and record["status"] in ("MATCHED", "MISMATCH")
            and record["reason"] == ("CHECKED_NATIVE_ACTIONS_DIFFER" if old else "CHECKED_NATIVE_ACTIONS_EQUAL")
            and record["checked"] is (not old) and record["nativeSequencesEqual"] is (not old), "Native verdict")
    for flag in ("sourceCertificatesChecked", "endpointCorrespondenceChecked", "fixedChoiceReplaysChecked"):
        require(record[flag] is True, flag)
    require(record["expected"] == record["fastDistance"] == record["certifiedDistance"], "Native scalar")
    fast = (record["fastActionCount"], record["fastSequenceSha256"])
    cert = (record["certifiedActionCount"], record["certifiedSequenceSha256"])
    require((fast == cert) != old, "Native arm disagreement")
    return [record["ordinal"], record["expected"], record["status"], *fast, *cert]


def load_shard(name, roots, historical):
    candidates = [root / (name + ".jsonl") for root in roots if (root / (name + ".jsonl")).is_file()]
    require(len(candidates) == 1, f"Supply exactly one complete {name} ledger")
    with candidates[0].open() as stream:
        records = sorted(map(json.loads, stream), key=lambda r: r["ordinal"])
    inputs = hashlib.sha256()
    for i, (record, reference) in enumerate(zip(records, historical, strict=True)):
        require(record["ordinal"] == reference["ordinal"] == i and all(record[k] == reference[k] for k in IDENTITY), f"{name}/{i} selector")
        fields = [record["kind"], record["left"], record["leftPredicate"], source_hash(record["left"]),
                  record["right"], record["rightPredicate"], source_hash(record["right"]), str(record["expected"])]
        inputs.update(("\t".join(fields) + "\n").encode())
    return records, inputs.hexdigest()


def compare_shards(before_dirs, after_dirs, incident):
    result = {}
    totals = Counter()
    source_pairs = set()
    for i in SHARDS:
        name, historical = replay_shard.paths_for(i)
        before, inputs = load_shard(name, before_dirs, historical)
        after, other_inputs = load_shard(name, after_dirs, historical)
        require(inputs == other_inputs, name + " inputs")
        pre, post = list(map(project, before)), list(map(project, after))
        counts = Counter()
        neighborhood = Counter()
        for old, new, row in zip(pre, post, after, strict=True):
            identity = (row["left"], row["leftPredicate"], row["right"], row["rightPredicate"])
            require(identity not in source_pairs, "Duplicate source pair")
            source_pairs.add(identity)
            category = "preserved" if old == new else "restored" if old[2] == "MISMATCH" and new[2] == "MATCHED" else "changed"
            counts[category] += 1
            if row["left"] == incident["left"] or (row["right"], row["rightPredicate"]) == (incident["right"], incident["rightPredicate"]):
                neighborhood[category] += 1
            if (name, row["ordinal"]) == STOP:
                require(incident["before"] == old and incident["after"] == new, "Stored incident differs from corpus program")
        result[name] = {"rows": len(after), "inputSha256": inputs, "before": encoded(pre), "after": encoded(post),
                        "changes": dict(counts), "sameEndpoint": dict(neighborhood)}
        totals.update(counts)
    require(len(source_pairs) == 12255 and len({k[:2] for k in source_pairs}) == 215
            and len({k[2:] for k in source_pairs}) == 57, "Question extent")
    print("12,255 paired native observations:", dict(totals))
    return result


def check_actions(receipt, recaptured=None):
    pair = receipt["incident"]
    for side in ("left", "right"):
        require(source_hash(pair[side]) == pair[side + "Sha256"], "Incident source bytes")
    v36 = replay_shard.paths_for(305)[1][93]
    require(all(v36[k] == pair[k] for k in ("left", "leftPredicate", "right", "rightPredicate")), "Historical incident selectors")
    entry = receipt["caseHistory"][0]
    require(entry["status"] == v36["status"] and entry["score"] == v36["expected"]
            and entry["fast"] == [v36["fastActionCount"], v36["fastSequenceSha256"]]
            and entry["certified"] == [v36["certifiedActionCount"], v36["certifiedSequenceSha256"]], "Released v3.6 witness")
    payload = HERE / "incident-actions.json"
    require(sha(payload) == pair["actionsFileSha256"], "Action file digest")
    record = json.loads(payload.read_bytes())
    if recaptured:
        for arm, fresh in zip(("before", "after"), recaptured, strict=True):
            require(json.loads(fresh.read_bytes()) == record[arm], arm + " recaptured actions")
    for arm in ("before", "after"):
        ordinal, score, verdict, nf, hf, nc, hc = pair[arm]
        actions = record[arm]
        require(ordinal == STOP[1] and verdict == actions["status"], "Action verdict")
        require(all(sum(op["cost"] for op in actions[k]) == score for k in ("fastActions", "certifiedActions")), "Action cost")
        check_programs(actions, {"status": verdict, "sequenceKind": "FLAT_ACTIONS", "fastActionCount": nf, "certifiedActionCount": nc,
                                 "fastSequenceSha256": hf, "certifiedSequenceSha256": hc, "nativeSequencesEqual": hf == hc})


def replay(receipt, epoch, jar, out, cohort, scores):
    group = "baseline" if epoch == "before" else "ordered"
    require(sha(jar) == receipt[group]["jarSha256"], epoch + " producer JAR")
    require(sha(replay_shard.RUNNER / "ExhaustiveNativeReplay.java") == receipt["ordered"]["driverSha256"], "Native runner")
    dependencies = json.loads((BUNDLE.parent / "v3.6-preview/headline/run-receipt.json").read_bytes())["dependencies"]
    require(all(sha(ROOT / d["path"]) == d["sha256"] for d in dependencies), "Runtime libraries")
    out.mkdir()
    plans = out / "plan-hashes.json"
    plans.write_text(json.dumps({name: item["executionPlanSha256"] for name, item in receipt["measuredRaw"].items()}))
    for i in SHARDS:
        name, historic = replay_shard.paths_for(i)
        directory = out / name
        directory.mkdir()
        _, plan, _ = replay_shard.prepare_plan(i, cohort, plans, scores, directory)
        replay_shard.run_worker(ROOT, jar, directory, name, plan)
        records, input_hash = load_shard(name, [directory / "inflight"], historic)
        require(input_hash == receipt["comparisons"][name]["inputSha256"]
                and encoded(map(project, records)) == receipt["comparisons"][name][epoch], name + " native replay")
    print(f"Reproduced all 12,255 {epoch} native rows.")


def compact(receipt, bundle):
    # The top-level verifier authenticates the previous raw-delta archives and the final compact census.
    from verify_replay_census import restore_shard

    native = bundle / "native"
    refs = {(r["source"], r["predicate"]): int(r["referenceId"]) for r in replay_shard.table(native / "cohort/reference-catalog.tsv")}
    old_raw = {}
    selected = set()
    section = "rows-006.zip"
    with ZipFile(replay_shard.check.BASE / "raw" / section) as original, ZipFile(bundle / "replay-native-control/raw-deltas" / section) as changes:
        for i in SHARDS:
            name = f"shard-{i:04d}"
            r = receipt["comparisons"][name]
            lines, _ = restore_shard(original.read(name + ".jsonl"), changes.read(name + ".patch").splitlines(keepends=True),
                                     r["rows"], receipt["measuredRaw"][name]["beforeRawSha256"], name)
            old_raw[name] = list(map(json.loads, lines))
            require(encoded(map(project, old_raw[name])) == r["before"], "Previous projection " + name)
            selected.update(x["left"] for x in old_raw[name])
    require(len(selected) == 215, "Student count")
    programs = replay_shard.measured_entries(selected, native / "independent")
    scores = {}
    for student, ids, fast, cert in replay_shard.check.records(bundle / "headline/ranking-scores.jsonl.gz"):
        if student in selected:
            require(student not in scores and ids == sorted(set(ids)), "Repeated final scalar selector")
            scores[student] = dict(zip(ids, zip(fast, cert, strict=True), strict=True))
    for name, records in old_raw.items():
        final = []
        for row in records:
            ordinal, student = row["ordinal"], row["left"]
            rid = refs[row["right"], row["rightPredicate"]]
            mode, size, digest = programs[student][rid]
            fast, cert = scores[student][rid]
            require(mode == "F" and fast == cert, f"Final mode or scalar at {name}/{ordinal}")
            observed = [ordinal, fast, "MATCHED", size, digest, size, digest]
            expected = receipt["incident"]["after"] if (name, ordinal) == STOP else project(row)
            require(observed == expected, f"Changed final control at {name}/{ordinal} ({student}, reference {rid}): {expected} -> {observed}")
            final.append(observed)
        require(encoded(final) == receipt["comparisons"][name]["after"], "Final ordered projection " + name)
    print("Verified 12,255 final compact programs and scores against both target-block diagnostic producers.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--before", type=Path, nargs="+", help="26fca8c6 directories with non-overlapping complete shard JSONL files")
    parser.add_argument("--after", type=Path, nargs="+", help="91d2e4dc directories with non-overlapping complete shard JSONL files")
    parser.add_argument("--actions", nargs=2, type=Path, metavar=("BEFORE_JSON", "AFTER_JSON"))
    parser.add_argument("--compact", type=Path, metavar="BUNDLE", help="compare both receipts to sparse historical and compact final release evidence")
    parser.add_argument("--replay", choices=("before", "after"))
    parser.add_argument("--jar", type=Path)
    parser.add_argument("--output", type=Path, help="fresh output directory for full-question replay")
    parser.add_argument("--cohort", type=Path, default=BUNDLE / "native/cohort")
    parser.add_argument("--scores", type=Path, default=BUNDLE / "headline/ranking-scores.jsonl.gz")
    args = parser.parse_args()
    receipt = json.loads((HERE / "receipt.json").read_bytes())
    check_actions(receipt, args.actions)
    if args.compact:
        compact(receipt, args.compact.resolve())
    if args.replay:
        require(args.jar and args.output, "Provide --jar and --output for a full replay")
        replay(receipt, args.replay, args.jar.resolve(), args.output.resolve(), args.cohort, args.scores)
    require(bool(args.before) == bool(args.after), "Supply both sides of the corpus comparison")
    if args.before:
        actual = compare_shards(args.before, args.after, receipt["incident"])
        require(actual == receipt["comparisons"], "Question commitments or neighborhood changes differ")
    print("Stored incident programs verified.")


if __name__ == "__main__":
    main()
