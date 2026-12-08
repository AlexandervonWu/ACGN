"""Verify the enrolled 91d2e4dc preflight, reproduce a lane, or bind it to the independent native census."""
import argparse
from collections import Counter, defaultdict
import csv
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys
from zipfile import ZIP_STORED, ZipFile, ZipInfo

NATIVE = Path(__file__).resolve().parents[2] / "native"
sys.path.insert(0, str(NATIVE))
import replay_shard
import verify_comparison as check
from replay_diagnostic import validate_row

COMMIT = "91d2e4dc79f6ea82de3e9b5cfaefbff2cf918c1d"
JAR = "44a7884de9c91af4f4fa8398f3c15e9b22be49c7ca8c8b772f945efcad9c776a"
OLD_JAR = "dc5fd5e904dbd22c151b6aab801c42d98e5504e3d65b87ac8686769f9583250b"
HISTORICAL_REGISTRATION = "971bb9470acce16435f524a6019c09b6dbfc6faa674573e6573a92b0edb4908b"
FOLDER = "verification/ordered-repair-preflight"
TESTS = {
    "RexGenClosureTest",
    "RexGenSetRulesTest",
    "RexGenJoinsTest",
    "ProjectedJoinSupportTest",
    "ablation.AblationUniverseMembershipTest",
    "DeclarationOrbitWitnessTest",
    "TwoSidedDeclarationReplayTest",
}
LENGTHS = {"historical": 5634, "extended": 12104, "overlap": 665, "additional": 11439, "total": 17073}
require = check.require


def hash_bytes(data):
    return hashlib.sha256(data).hexdigest()


def ledger_paths(bundle):
    name = "ranking-scores.jsonl.gz"
    return [
        bundle.parent / "v3.6-preview" / "headline" / name,
        *[
            bundle / folder / name
            for folder in (
                "prepatch-headline",
                "intermediate-headline",
                "projected-headline",
                "replay-headline",
            )
        ],
    ]


def score_controls(bundle, refs, receipt):
    paths = ledger_paths(bundle)
    require([check.sha(path) for path in paths] == receipt["ledgerSha256"], "Historical score ledger changed")
    wanted = defaultdict(set)
    scores = {}
    strata = {}
    counts = Counter()
    deltas = defaultdict(Counter)

    def record_delta(label, delta):
        counts[label] += 1
        values = deltas[label]
        values["increased" if delta > 0 else "decreased"] += 1
        values["sum"] += delta
        values["minimum"] = min(values.get("minimum", delta), delta)
        values["maximum"] = max(values.get("maximum", delta), delta)

    for v36, early, guarded, projected, replay in zip(*(check.records(path) for path in paths), strict=True):
        source, ids, fast, certified = projected
        require(
            all(row[:2] == projected[:2] and row[2] == row[3] for row in (v36, early, guarded, projected))
            and projected == replay,
            "Different original selector, score or engine at " + source,
        )
        for rid, original, before, intermediate, score in zip(
            ids, v36[2], early[2], guarded[2], fast, strict=True
        ):
            counts["cohort"] += 1
            key = source, rid
            for historic, label in (
                (before, "prepatch-to-projected"),
                (intermediate, "intermediate-to-projected"),
            ):
                if historic != score:
                    wanted[key].add(label)
                    scores[key] = score
                    record_delta(label, score - historic)
            if original != score:
                record_delta("v36-to-projected", score - original)
                ref = refs[rid]
                stratum = ref["questionSet"], ref["invariantId"], score - original, score // 10
                choice = hash_bytes(f"{source}\t{rid}".encode()), key, score
                if stratum not in strata or choice < strata[stratum]:
                    strata[stratum] = choice
    require(
        counts
        == {
            "cohort": 1894168,
            "prepatch-to-projected": 6098,
            "intermediate-to-projected": 3651,
            "v36-to-projected": 128421,
        }
        and dict(deltas) == receipt["deltaDirections"]
        and len(wanted) == 9695
        and len(strata) == 2722,
        "Original score cohort or guard boundary changed",
    )
    for _, key, score in strata.values():
        wanted[key].add("v36-exact-delta")
        scores[key] = score
    require(len(wanted) == LENGTHS["extended"], "Wrong extended selector population")
    return wanted, scores


def enrolled(bundle):
    out = bundle / FOLDER
    receipt = check.read(out / "selection.json")
    hist = bundle / "verification/replay-diagnostic"
    require(
        receipt["commit"] == COMMIT
        and receipt["jarSha256"] == JAR
        and receipt["counts"] == LENGTHS
        and check.sha(hist / "registration.json") == HISTORICAL_REGISTRATION,
        "Unrecognized preflight identity",
    )
    previous = check.read(hist / "registration.json")
    require(
        all(check.sha(hist / k) == v for k, v in previous["planDigests"].items()),
        "Changed historical selection",
    )
    source = {r["source"]: r for r in replay_shard.table(bundle / "native/cohort/source-catalog.tsv")}
    refs = {
        int(r["referenceId"]): r for r in replay_shard.table(bundle / "native/cohort/reference-catalog.tsv")
    }
    ref_ids = {(r["source"], r["predicate"]): i for i, r in refs.items()}
    wanted, scores = score_controls(bundle, refs, receipt)
    plans = defaultdict(dict)
    origins = {}
    for lane, pos, shard, ordinal, _ in check.records(hist / "original-ordinals.jsonl.gz"):
        key = f"diag-{lane}", pos
        require(key not in origins, "Duplicate historical selection")
        origins[key] = shard, ordinal
    require(
        len(origins) == LENGTHS["historical"] and len(set(origins.values())) == len(origins),
        "Historical ordinals lost or repeated",
    )
    original = dict(origins)
    for lane in range(6):
        with (hist / f"input-{lane}.tsv").open() as stream:
            for pos, row in enumerate(csv.reader(stream, delimiter="\t")):
                batch = f"diag-{lane}"
                require(
                    (batch, pos) in origins and len(row) == 9 and int(row[8]) == pos,
                    "Unenrolled historical row",
                )
                plans[batch][pos] = row
    saved = out / "extended-selectors.jsonl.gz"
    require(check.sha(saved) == receipt["extendedSelectorsSha256"], "Changed extended ordinal map")
    overlap = 0
    for batch, pos, shard, ordinal, path, rid, left_pred, right, right_pred, score, tags in check.records(
        saved
    ):
        key = path, rid
        require(
            wanted.pop(key, None) == set(tags) and tags == sorted(set(tags)) and scores[key] == score,
            "Unexpected or repeated guard/score selector",
        )
        s = source[path]
        r = refs[rid]
        require(
            (r["source"], r["predicate"], s["studentPredicate"]) == (right, right_pred, left_pred),
            "Wrong predicate owner",
        )
        row = [
            "paid",
            path,
            left_pred,
            s["sourceSha256"],
            right,
            right_pred,
            r["sourceSha256"],
            str(score),
            str(pos),
        ]
        if (batch, pos) in original:
            require(
                plans[batch][pos] == row and origins[batch, pos] == (shard, ordinal),
                "Incorrect historical overlap",
            )
            overlap += 1
        else:
            require(
                batch.startswith("extra-") and type(pos) is int and pos >= 0 and (batch, pos) not in origins,
                "Duplicate extended position",
            )
            origins[batch, pos] = shard, ordinal
            plans[batch][pos] = row
    require(
        not wanted
        and overlap == LENGTHS["overlap"]
        and len(origins) == len(set(origins.values())) == LENGTHS["total"],
        "Wrong historical/extended union",
    )
    for batch, index in plans.items():
        require(set(index) == set(range(len(index))), "Noncontiguous plan " + batch)
        rows = [index[pos] for pos in range(len(index))]
        plans[batch] = rows
        if batch.startswith("extra-"):
            require(
                hash_bytes("".join("\t".join(row) + "\n" for row in rows).encode())
                == receipt["planDigests"][batch + ".tsv"],
                "Changed measured execution order " + batch,
            )
        for row in rows:
            ref = refs[ref_ids[row[4], row[5]]]
            left = source[row[1]]
            require(
                (row[0], row[2], row[3], row[6])
                == ("paid", left["studentPredicate"], left["sourceSha256"], ref["sourceSha256"]),
                "Unauthenticated source or reference bytes",
            )
    require(
        len(plans) == 45
        and set(receipt["planDigests"]) == {n + ".tsv" for n in plans if n.startswith("extra-")},
        "Missing or unregistered plan",
    )
    by_original = {pair: (batch, pos) for (batch, pos), pair in origins.items()}
    seen = set()
    for shard, ordinal, old in check.raw_pairs(check.read(check.BASE / "shard-bindings.json")):
        pair = shard, ordinal
        if pair not in by_original:
            continue
        batch, pos = by_original[pair]
        row = plans[batch][pos]
        require(
            tuple(old[k] for k in ("kind", "left", "leftPredicate", "right", "rightPredicate"))
            == (row[0], row[1], row[2], row[4], row[5]),
            "Original shard selector changed at " + str(pair),
        )
        seen.add(pair)
    require(seen == by_original.keys(), "Missing selected historical ordinal")
    return plans, origins, ref_ids


def observations(bundle, plans):
    out = bundle / FOLDER
    prior = bundle / "verification/replay-diagnostic"
    h = check.read(out / "historical-summary.json")
    e = check.read(out / "extended-summary.json")
    past = check.read(prior / "summary.json")
    common = check.read(out / "historical-program-comparison.json")
    require(
        h["rows"] == h["checked"] == 5634
        and e["observed"] == e["checked"] == 12104
        and h["withinCandidateModes"] == {"FLAT_ACTIONS": 5465, "TEMPORAL_BLOCK_EFFECTS": 169}
        and all(
            doc["jarSha256"] == JAR
            and doc["commit"] == COMMIT
            and doc["officialRows"] == 0
            and doc["status"] == "VERIFIED_DIAGNOSTIC"
            and doc["failures"] == []
            for doc in (h, e)
        ),
        "Unrecognized diagnostic outcome",
    )
    require(
        past["jarSha256"] == OLD_JAR
        and common["rows"] == 5634
        and common["categories"] == {"literal": 5634}
        and common["oldSummarySha256"] == check.sha(prior / "summary.json")
        and common["newSummarySha256"] == check.sha(out / "historical-summary.json")
        and h["registrationSha256"] == HISTORICAL_REGISTRATION,
        "Different earlier diagnostic",
    )
    observed = {}
    modes = Counter()
    with ZipFile(out / "historical-observations.zip") as hist, ZipFile(
        out / "additional-observations.zip"
    ) as extra, ZipFile(prior / "observations.zip") as old:
        for archive, names in (
            (hist, {n + ".jsonl" for n in plans if n.startswith("diag-")}),
            (extra, {n + ".jsonl" for n in plans if n.startswith("extra-")}),
        ):
            require(
                len(archive.namelist()) == len(names) and set(archive.namelist()) == names,
                "Incomplete observations archive",
            )
        for batch, cells in sorted(plans.items()):
            name = batch + ".jsonl"
            historical = batch.startswith("diag-")
            data = (hist if historical else extra).read(name)
            require(
                hash_bytes(data) == (h["resultSha256"][name] if historical else e["resultSha256"][batch]),
                "Changed observed bytes " + name,
            )
            originals = old.read(name).splitlines() if historical else [None] * len(cells)
            if historical:
                require(hash_bytes(old.read(name)) == past["resultSha256"][name], "Changed prior programs")
            for pos, (line, row, earlier) in enumerate(zip(data.splitlines(), cells, originals, strict=True)):
                record = json.loads(line)
                arm = validate_row(record, row)
                require(record["expected"] == int(row[7]), "Substituted paid score")
                observed[batch, pos] = arm
                modes[arm["sequenceKind"]] += 1
                if earlier:
                    require(
                        check.classify(validate_row(json.loads(earlier), row), arm) == "literal",
                        "Historical ordered program changed",
                    )
    require(len(observed) == LENGTHS["total"], "Incomplete observed programs")
    helper = check.replay.occurrences_helper(check.HISTORY)
    temporal = {
        f"{lane}/{pos}.json.gz": arm
        for (lane, pos), arm in observed.items()
        if arm["sequenceKind"] == check.TEMP
    }
    with ZipFile(out / "temporal-observations.zip") as captures:
        require(
            set(captures.namelist()) == temporal.keys() and len(captures.namelist()) == len(temporal),
            "Changed temporal capture inventory",
        )
        for member, arm in temporal.items():
            check.project(helper, captures.read, member, arm)
    extended_modes = Counter()
    extended_tags = Counter()
    for batch, pos, *fields in check.records(out / "extended-selectors.jsonl.gz"):
        extended_modes[observed[batch, pos]["sequenceKind"]] += 1
        extended_tags.update(fields[-1])
    require(
        dict(extended_modes) == e["modes"]
        and dict(extended_tags) == e["checkedTags"]
        and e["registrationSha256"] == check.read(out / "selection.json")["measuredRegistrationSha256"],
        "Incorrect measured guard boundary or mode counts",
    )
    s = check.read(out / "summary.json")
    archives = {
        "additional-observations.zip",
        "guard-logs.zip",
        "historical-observations.zip",
        "temporal-observations.zip",
    }
    require(
        set(s["receipts"]) == archives
        and all(check.sha(out / name) == digest for name, digest in s["receipts"].items())
        and s["selectionSha256"] == check.sha(out / "selection.json")
        and s["historicalSummarySha256"] == check.sha(out / "historical-summary.json")
        and s["extendedSummarySha256"] == check.sha(out / "extended-summary.json"),
        "Diagnostic receipt or archive changed",
    )
    require(
        s["rows"] == s["checked"] == len(observed)
        and s["commit"] == COMMIT
        and s["jarSha256"] == JAR
        and s["officialRows"] == 0
        and s["modes"] == dict(modes)
        and s["cohorts"] == LENGTHS,
        "Wrong distinct outcome",
    )
    return observed


def guard_evidence(bundle, repo=None):
    out = bundle / FOLDER
    receipt = check.read(out / "guard-controls.json")
    require(
        receipt["commit"] == COMMIT and receipt["jar"] == JAR and set(receipt["checks"]) == TESTS,
        "Guard suite changed",
    )
    with ZipFile(out / "guard-logs.zip") as logs:
        require(
            set(logs.namelist()) == {t + ".log" for t in TESTS} and len(logs.namelist()) == len(TESTS),
            "Unexpected guard log",
        )
        for name, test in receipt["checks"].items():
            data = logs.read(name + ".log")
            rel = "src/is/fivefivefive/CanDis/" + name.replace(".", "/") + ".java"
            require(
                test["source"] == rel
                and hash_bytes(data) == test["logSha256"]
                and data.decode().splitlines()[-1] == test["lastLine"],
                "Changed executed test " + name,
            )
            if repo:
                require(check.sha(repo / rel) == test["sourceSha256"], "Different test source " + name)


def official(bundle, plans, origins, ref_ids, observed, roots=None):
    out = bundle / FOLDER
    native = bundle / "native"
    independent = native / "independent"
    census = check.read(independent / "summary.json")
    final = check.read(native / "final-results.json")
    require(
        census["status"] == final["status"] == "VERIFIED"
        and census["rows"] == final["rows"] == 1894168
        and census["measuredCommit"] == final["commit"] == COMMIT
        and census["measuredJarSha256"] == final["jarSha256"] == JAR
        and final["summarySha256"] == check.sha(independent / "summary.json"),
        "Wrong completed census",
    )
    selected = defaultdict(dict)
    for (batch, pos), coords in origins.items():
        row = plans[batch][pos]
        selected[row[1]][ref_ids[row[4], row[5]]] = int(row[7])
    found = set()
    for source, ids, fast, cert in check.records(bundle / "headline/ranking-scores.jsonl.gz"):
        if source in selected:
            values = dict(zip(ids, zip(fast, cert, strict=True), strict=True))
            require(
                source not in found
                and all(values[rid] == (score, score) for rid, score in selected[source].items()),
                "Wrong official paid score for " + source,
            )
            found.add(source)
    require(found == selected.keys(), "Incomplete official scalar ledger")
    measured = replay_shard.measured_entries(set(selected), independent)
    path = out / "census-temporal-captures.zip"
    staging = path.with_suffix(".tmp.zip") if roots else path
    stats = Counter()
    exceptions = []
    captured = set()
    helper = check.replay.occurrences_helper(check.HISTORY)
    with ZipFile(staging, "w" if roots else "r") as archive:
        for (batch, pos), (shard, ordinal) in sorted(origins.items(), key=lambda kv: kv[1]):
            row = plans[batch][pos]
            rid = ref_ids[row[4], row[5]]
            score = int(row[7])
            mode, count, digest = measured[row[1]][rid]
            before = observed[batch, pos]
            after = check.arm({"F": check.FLAT, "T": check.TEMP}[mode], score, count, digest)
            kind = check.classify(before, after)
            if kind is None:
                diag = "historical-5634" if batch.startswith("diag-") else "extended-run"
                files = (("preflight", f"{batch}/{pos}.json.gz"), ("census", f"{shard}/{ordinal}.json.gz"))
                projections = []
                for idx, ((arm, name), side) in enumerate(zip(files, (before, after), strict=True)):
                    member = arm + "/" + name
                    captured.add(member)
                    if roots:
                        location = roots[0] / diag / "temporal-witnesses" if idx == 0 else roots[1]
                        blob = (location / name).read_bytes()
                        info = ZipInfo(member, date_time=(2000, 1, 1, 0, 0, 0))
                        info.compress_type = ZIP_STORED
                        info.external_attr = 0o100644 << 16
                        archive.writestr(info, blob)
                    else:
                        blob = archive.read(member)
                    if idx:
                        side["temporalWitnessSha256"] = hash_bytes(blob)
                    projections.append(check.project(helper, lambda _: blob, member, side))
                kind, delta = check.translation(helper, *projections, before, after)
                exceptions.append(
                    dict(
                        shard=shard,
                        ordinal=ordinal,
                        batch=batch,
                        position=pos,
                        offset=delta,
                        preflight=before["fastSequenceSha256"],
                        official=digest,
                        captures=[before["temporalWitnessSha256"], after["temporalWitnessSha256"]],
                    )
                )
            require(
                kind in ("literal", check.OFFSET), f"Different official program at {shard}/{ordinal}: {kind}"
            )
            stats[kind] += 1
        require(
            set(archive.namelist()) == captured and len(archive.namelist()) == len(captured),
            "Sparse capture inventory differs",
        )
    if roots:
        staging.replace(path)
    receipt = dict(
        status="VERIFIED",
        commit=COMMIT,
        jarSha256=JAR,
        rows=sum(stats.values()),
        officialRows=final["rows"],
        officialRunId=final["nativeRunId"],
        officialSummarySha256=final["summarySha256"],
        preflightSummarySha256=check.sha(out / "summary.json"),
        categories=dict(stats),
        exceptions=exceptions,
        sparseSha256=check.sha(path),
    )
    require(receipt["rows"] == LENGTHS["total"], "Incomplete census overlap")
    dest = out / "census-comparison.json"
    if roots:
        dest.write_text(json.dumps(receipt, sort_keys=True, indent=2) + "\n")
    else:
        require(check.read(dest) == receipt, "Official comparison receipt changed")


def rerun(args, plans, observed):
    require(check.sha(args.jar) == JAR, "Wrong v3.7 JAR")
    out = args.output.resolve()
    out.mkdir()
    repo = args.repo.resolve()
    jar = args.jar.resolve()
    libs = check.read(args.bundle / FOLDER / "selection.json")["javaDependencies"]
    require(
        set(libs) == set(replay_shard.LIBS)
        and all(check.sha(repo / "lib" / name) == digest for name, digest in libs.items()),
        "Different measured Java dependencies",
    )
    if args.lane == "guards":
        classpath = os.pathsep.join(map(str, [jar, *[repo / "lib" / name for name in replay_shard.LIBS]]))
        for test in sorted(TESTS):
            subprocess.run(
                [
                    "java",
                    "-ea",
                    "-Xmx400m",
                    "-XX:ActiveProcessorCount=1",
                    "-cp",
                    classpath,
                    "is.fivefivefive.CanDis." + test,
                ],
                cwd=repo,
                check=True,
            )
        return
    chosen = plans if args.lane == "all" else [args.lane]
    for lane in chosen:
        require(lane in plans, "Unknown execution lane " + lane)
        folder = out / lane
        folder.mkdir()
        plan = folder / "plan.tsv"
        plan.write_bytes("".join("\t".join(r) + "\n" for r in plans[lane]).encode())
        info = replay_shard.run_worker(repo, jar, folder, lane, plan)
        require(info["rows"] == len(plans[lane]), "Incomplete fresh native replay")
        with (folder / "inflight" / (lane + ".jsonl")).open() as stream:
            for pos, (r, cells) in enumerate(zip(map(json.loads, stream), plans[lane], strict=True)):
                fresh = validate_row(r, cells)
                previous = observed[lane, pos]
                require(
                    (r["expected"], fresh["sequenceKind"]) == (int(cells[7]), previous["sequenceKind"]),
                    "Fresh score/mode changed",
                )
                if previous["sequenceKind"] == check.FLAT:
                    require(check.classify(previous, fresh) == "literal", "Different fresh flat ordering")
                else:
                    member = f"{lane}/{pos}.json.gz"
                    helper = check.replay.occurrences_helper(check.HISTORY)
                    current = check.project(
                        helper,
                        lambda path: (folder / "temporal-witnesses" / path).read_bytes(),
                        member,
                        fresh,
                    )
                    category = check.classify(previous, fresh)
                    if category is None:
                        with ZipFile(args.bundle / FOLDER / "temporal-observations.zip") as archive:
                            initial = check.project(helper, archive.read, member, previous)
                        category, _ = check.translation(helper, initial, current, previous, fresh)
                    require(category in ("literal", check.OFFSET), "Different fresh temporal ordering")
        print(f"{lane}: {info['rows']} checked", flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="action", required=True)
    for name in ("preflight", "verify", "bind", "run"):
        command = sub.add_parser(name)
        command.add_argument("bundle", type=Path)
        if name == "bind":
            command.add_argument("diagnostic_state", type=Path)
            command.add_argument("official_temporal_dir", type=Path)
        if name == "run":
            command.add_argument("repo", type=Path)
            command.add_argument("jar", type=Path)
            command.add_argument("output", type=Path)
            command.add_argument("--lane", default="all", help="all, guards, diag-0..5, or extra-000..038")
        elif name in ("preflight", "verify"):
            command.add_argument("--repo", type=Path, help="Also authenticate the regression sources")
    args = parser.parse_args()
    bundle = args.bundle.resolve()
    plans, origins, ref_ids = enrolled(bundle)
    observed = observations(bundle, plans)
    guard_evidence(bundle, getattr(args, "repo", None))
    if args.action in ("verify", "bind"):
        roots = (args.diagnostic_state, args.official_temporal_dir) if args.action == "bind" else None
        official(bundle, plans, origins, ref_ids, observed, roots)
    if args.action == "run":
        rerun(args, plans, observed)
    print(f"Verified {len(observed):,} distinct preflight comparisons and seven guard/declaration suites.")


if __name__ == "__main__":
    main()
