"""Recount the v3.6 to v3.7 native comparison from both scalar ledgers and every ordered commitment.

Run alongside checks/verify_compact.py, which verifies candidate registration,
source content, shard input hashes and successful within-candidate replay flags.

With --v36-witnesses and --v37-witnesses, also reconstruct changed temporal
captures and classify their occurrence translations in both directions.
Each input is a zip or directory with shard-NNNN/ORDINAL.json.gz members.
The v3.6 asset is described in ../../v3.6/native/temporal-witnesses.json.
For v3.7 use the producer's run/results/temporal-witnesses directory or its
archived contents. Without these inputs the report distinguishes observed
commitment changes from the producer's unconfirmed translation classifications.
"""
import argparse
from array import array
from collections import Counter
from contextlib import ExitStack
import csv
import gzip
import hashlib
import json
from pathlib import Path
import re
import sys
from zipfile import ZipFile


NATIVE = Path(__file__).resolve().parent
RESULTS = NATIVE.parents[1]
BASE = RESULTS / "v3.6/native"
HISTORY = RESULTS / "v3.5/native"
sys.path.insert(0, str(BASE / "reproduce"))
sys.path.insert(0, str(HISTORY / "reproduce/checks"))
import replay
from replay import sha

FLAT, TEMP = "FLAT_ACTIONS", "TEMPORAL_BLOCK_EFFECTS"
OFFSET, OTHER = "sourceBoundTemporalTranslation", "differentTemporalCommitment"
DIGEST = re.compile("[0-9a-f]{64}")
ROWS, SUBMISSIONS, SHARDS = 1_894_168, 42_386, 1_059


def require(value, message):
    if not value:
        raise ValueError(message)


def read(path):
    return json.loads(path.read_bytes())


def records(path):
    with gzip.open(path, "rb") as stream:
        yield from map(json.loads, stream)


def integer(value):
    return type(value) is int and value >= 0


def digest(value):
    return isinstance(value, str) and DIGEST.fullmatch(value) is not None


def scalar_pairs(before, after):
    # Headline files are sorted by pathname. Native records instead group by pool.
    scores = {}
    for old, new in zip(records(before), records(after), strict=True):
        source, ids, fast, cert = old
        other, refs, nfast, ncert = new
        require(source == other and source not in scores and ids == refs == sorted(set(ids))
                and len(ids) == len(fast) == len(nfast) and fast == cert and nfast == ncert
                and all(integer(x) for seq in (ids, fast, cert, nfast, ncert) for x in seq),
                f"Scalar selectors, modes or engine agreement differ for {source}")
        scores[source] = (array("I", ids), array("I", fast), array("I", nfast))
    require(len(scores) == SUBMISSIONS, "Incomplete scalar submission cohort")
    return scores


def compact_pairs(folder, summary, scores):
    for i, chunk in enumerate(summary["chunks"]):
        path = folder / f"native-ranking-{i:03d}.jsonl.gz"
        require(chunk["path"] == path.name and sha(path) == chunk["sha256"], f"Changed compact chunk {path}")
        rows = sources = 0
        for source, entries in records(path):
            ids, before, after = scores.pop(source)
            sources += 1
            for entry, ref, old_score, score in zip(entries, ids, before, after, strict=True):
                rid, mode, size, program = entry
                require(integer(rid) and rid == ref and mode in ("F", "T") and integer(size) and digest(program),
                        f"Malformed compact witness for {source}/{ref}")
                rows += 1
                yield source, ref, old_score, arm(FLAT if mode == "F" else TEMP, score, size, program)
        require((rows, sources) == (chunk["rows"], chunk["submissions"]), f"Compact extent differs for {path}")
    require(not scores, "Some scalar submissions have no compact native records")


def arm(mode, score, count, program):
    result = {"sequenceKind": mode}
    count_field = "ActionCount" if mode == FLAT else "BlockCount"
    for key in ("fast", "certified"):
        result[key + "Distance"] = score
        result[key + count_field] = count
        result[key + "SequenceSha256"] = program
    return result


def raw_pairs(bindings):
    for start in range(0, len(bindings), 50):
        with ZipFile(BASE / "raw" / f"rows-{start//50:03d}.zip") as archive:
            for i, binding in enumerate(bindings[start:start + 50], start):
                shard = f"shard-{i:04d}"
                data = archive.read(shard + ".jsonl")
                receipt = archive.read(shard + ".receipt.json")
                require(binding["shard"] == shard and hashlib.sha256(data).hexdigest() == binding["resultSha256"]
                        and hashlib.sha256(receipt).hexdigest() == binding["receiptSha256"],
                        f"Historical observation or receipt changed in {shard}")
                lines = data.splitlines()
                require(len(lines) == binding["rows"], f"Historical row count differs in {shard}")
                for irow, line in enumerate(lines):
                    yield shard, irow, json.loads(line)


def old_arm(row, score):
    mode = row["sequenceKind"]
    count_field = "BlockCount" if mode == TEMP else "ActionCount"
    count = row["fast" + count_field]
    program = row["fastSequenceSha256"]
    result = arm(mode, score, count, program)
    require(mode in (FLAT, TEMP) and integer(count) and digest(program)
            and (row["status"], row["reason"]) == ("MATCHED", "CHECKED_NATIVE_ACTIONS_EQUAL")
            and all(row.get(key) is True for key in ("checked", "nativeSequencesEqual", "sourceCertificatesChecked",
                                                     "endpointCorrespondenceChecked", "fixedChoiceReplaysChecked"))
            and integer(row["certified" + count_field]) and row["certified" + count_field] == count
            and row["certifiedSequenceSha256"] == program
            and all(integer(row[k]) and row[k] == score for k in ("fastDistance", "certifiedDistance"))
            and integer(row["expected"]) and row["expected"] == score and "expectedCertified" not in row,
            "Historical verdict, native arms or observed scalar score differ")
    if mode == TEMP:
        require(row["orderedBlockEffectsEqual"] is True and digest(row["temporalWitnessSha256"]),
                "Missing historical temporal evidence")
        result["temporalWitnessSha256"] = row["temporalWitnessSha256"]
    return result


def witness_reader(stack, path):
    if path.is_dir():
        if (path / "archives.json").is_file():
            from historical_captures import chunk_reader
            entries = chunk_reader(stack, path)
            return lambda member: entries[member].read(member)
        return lambda member: (path / member).read_bytes()
    archive = stack.enter_context(ZipFile(path))
    names = archive.namelist()
    require(len(names) == len(set(names)), f"Duplicate temporal witness members in {path}")
    return archive.read


def project(helper, reader, member, side):
    blob = reader(member)
    require(hashlib.sha256(blob).hexdigest() == side["temporalWitnessSha256"], f"Capture SHA differs for {member}")
    value = helper.project(gzip.decompress(blob), side["fastDistance"], side["fastBlockCount"])
    require(helper.digest(value["program"]) == side["fastSequenceSha256"] == side["certifiedSequenceSha256"],
            f"Capture does not reproduce both ordered commitments for {member}")
    return value


def classify(old, new):
    if old["sequenceKind"] != new["sequenceKind"]:
        return "changedMode"
    temporal = old["sequenceKind"] == TEMP
    size = "fastBlockCount" if temporal else "fastActionCount"
    if old["fastSequenceSha256"] == new["fastSequenceSha256"]:
        require(old[size] == new[size], "One ordered commitment has two different lengths")
        return "literal"
    if not temporal:
        return "changedFlatProgram"
    if old[size] != new[size] or old["fastDistance"] != new["fastDistance"]:
        return "changedTemporalProgram"
    return None  # Both source-owner tables are needed to distinguish the remaining cases.


def translation(helper, a, b, old, new):
    try:
        delta = helper.offset_between(a, b)
    except ValueError:
        return OTHER, None
    require(delta != 0 and helper.offset_between(b, a) == -delta, "Temporal offset is not reversible")
    for start, target, change in ((a, new, delta), (b, old, -delta)):
        rebuilt = helper.archived_label_reconstruction(start["program"], change)
        require(helper.digest(rebuilt) == target["fastSequenceSha256"], "Translated program differs")
    return OFFSET, delta


def check_exception(record, identity, old, new, category, readers, helper):
    require(isinstance(record, dict), f"Missing or malformed exception at {identity}")
    if new["sequenceKind"] == TEMP:
        capture = record["v37"]["temporalWitnessSha256"]
        require(digest(capture), f"Missing candidate capture digest at {identity}")
        new["temporalWitnessSha256"] = capture  # Compact rows retain the program digest only.
    member = f"{identity['shard']}/{identity['ordinal']}.json.gz"
    label, offset = record["comparison"], record["offset"]
    if readers:
        projections = [project(helper, reader, member, side) if side["sequenceKind"] == TEMP else None
                       for reader, side in zip(readers, (old, new))]
        if category is None:
            category, expected_offset = translation(helper, *projections, old, new)
            require(expected_offset == offset, f"Wrong source-bound offset at {member}")
    if category is None:
        require(label in (OFFSET, OTHER), f"Invalid temporal change category at {member}")
    else:
        require(label == category, f"Wrong change category at {member}")
    require((type(offset) is int and offset != 0) if label == OFFSET else offset is None,
            f"Invalid offset at {member}")
    expected = dict(identity, v36=old, v37=new, comparison=label, offset=offset)
    require(json.dumps(record, sort_keys=True) == json.dumps(expected, sort_keys=True),
            f"Exception coordinates, score, length or commitment differ at {member}")
    return label


def verify(v36_witnesses, v37_witnesses):
    folder = NATIVE / "independent"
    changes = NATIVE / "comparison-v3.6"
    summary, delta = read(folder / "summary.json"), read(changes / "summary.json")
    manifest = read(NATIVE / "cohort/manifest.json")
    prior = read(BASE / "registration.json")
    bindings = read(BASE / "shard-bindings.json")
    helper = replay.occurrences_helper(HISTORY)
    witness_meta = read(BASE / "temporal-witnesses.json")
    require(sha(BASE / "registration.json") == delta["baselineRegistrationSha256"]
            == "f7405b0795a0bd145afef790dcd4b6415623e903878970efea3e0b6c2d4b1ff6"
            and sha(BASE / "shard-bindings.json") == "a434879c2bacea56ff377e372dd76b14a030873e0f138f496e143a2063e207f2"
            and delta["baselineTemporalAssetSha256"] == witness_meta["sha256"]
            and delta["sourceBoundTranslationCheckerSha256"] == sha(Path(helper.__file__))
            and sha(folder / "summary.json") == delta["candidateRecountSha256"]
            and sha(changes / "exceptions.jsonl.gz") == delta["exceptionsSha256"]
            and delta["v36RunId"] == prior["uuid"] and delta["v37RunId"] == summary["candidateRunId"]
            and delta["candidateIdentitySha256"] == summary["producerIdentitySha256"]
            and delta["status"] == summary["status"] == "VERIFIED", "Delta registration or receipt differs")
    require(len(bindings) == len(manifest["shards"]) == SHARDS
            and all((b["shard"], b["rows"]) == (s["id"], s["rows"])
                    for b, s in zip(bindings, manifest["shards"])), "Native shard layouts differ")
    catalogs = NATIVE / "cohort"
    for name in ("reference-catalog.tsv", "source-catalog.tsv"):
        require(sha(catalogs / name) == manifest["supportingFiles"][name], f"Changed endpoint catalog {name}")
    with (catalogs / "reference-catalog.tsv").open() as f:
        refs = {int(r["referenceId"]): (r["source"], r["predicate"]) for r in csv.DictReader(f, delimiter="\t")}
    with (catalogs / "source-catalog.tsv").open() as f:
        selectors = {r["source"]: r["studentPredicate"] for r in csv.DictReader(f, delimiter="\t") if r["status"] != "CORRECT"}
    require(len(refs) == 4496 and len(selectors) == SUBMISSIONS, "Incomplete endpoint catalogs")
    before = RESULTS / "v3.6-preview/headline/ranking-scores.jsonl.gz"
    require(sha(before) == "66cfcfa5f4897a04efdaedac69eaba03f497cac0d12b11fd828d51163dcf23f8", "Changed v3.6 scalar ledger")
    scores = scalar_pairs(before, NATIVE.parent / "headline/ranking-scores.jsonl.gz")
    require(scores.keys() == selectors.keys(), "Native and scalar source selections differ")

    modes36, modes37, categories = Counter(), Counter(), Counter()
    reported = scores_changed = unresolved = 0
    with ExitStack() as stack:
        readers = None
        if v36_witnesses:
            if v36_witnesses.is_file():
                require(sha(v36_witnesses) == witness_meta["sha256"], "Wrong historical temporal witness archive")
            if v37_witnesses.is_file():
                candidate_asset = read(NATIVE / "temporal-witnesses.json")
                require(sha(v37_witnesses)==candidate_asset["sha256"] and
                        candidate_asset["nativeRunId"]==summary["candidateRunId"], "Wrong candidate temporal witness archive")
            readers = [witness_reader(stack, path) for path in (v36_witnesses, v37_witnesses)]
        exceptions = records(changes / "exceptions.jsonl.gz")
        end = object()
        for (shard, ordinal, row), (source, ref, score, new) in zip(
                raw_pairs(bindings), compact_pairs(folder, summary, scores), strict=True):
            right, right_predicate = refs[ref]
            require(type(row["ordinal"]) is int and row["ordinal"] == ordinal and
                    (row["kind"], row["left"], row["leftPredicate"], row["right"], row["rightPredicate"])
                    == ("paid", source, selectors[source], right, right_predicate), f"Directed endpoint differs at {shard}/{ordinal}")
            old = old_arm(row, score)
            modes36[old["sequenceKind"]] += 1
            modes37[new["sequenceKind"]] += 1
            changed = old["fastDistance"] != new["fastDistance"]
            scores_changed += changed
            label = classify(old, new)
            if label != "literal" or changed:
                unresolved += label is None and readers is None
                identity = dict(shard=shard, ordinal=ordinal, submission=source, reference=right, referenceId=ref,
                                leftPredicate=selectors[source], rightPredicate=right_predicate)
                label = check_exception(next(exceptions, None), identity, old, new, label, readers, helper)
                reported += 1
            categories[label] += 1
        require(next(exceptions, end) is end, "Unexpected extra exception")
    require(sum(categories.values()) == delta["rows"] == summary["rows"] == ROWS
            and reported == delta["exceptionRows"] and dict(categories) == delta["categories"]
            and dict(modes36) == delta["v36Modes"] and dict(modes37) == delta["v37Modes"] == summary["matchedModes"]
            and delta["scoreChanges"] == {"fastDistance": scores_changed, "certifiedDistance": scores_changed}
            and modes37[FLAT] == delta["checkedV37FlatCommitments"]
            and modes37[TEMP] == delta["checkedV37TemporalCaptures"]
            and modes36[TEMP] == delta["checkedV36TemporalCaptures"] == witness_meta["captures"],
            "Recomputed native comparison totals differ")
    return dict(rows=ROWS, exceptions=reported, categories=dict(categories), scoreChanges=scores_changed,
                temporalClassificationsRequiringWitnesses=unresolved, exceptionCaptureBytesChecked=readers is not None)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--v36-witnesses", type=Path)
    parser.add_argument("--v37-witnesses", type=Path)
    args = parser.parse_args()
    if bool(args.v36_witnesses) != bool(args.v37_witnesses):
        parser.error("Supply both versions' witness directories or archives.")
    print(json.dumps(verify(args.v36_witnesses, args.v37_witnesses), sort_keys=True))
