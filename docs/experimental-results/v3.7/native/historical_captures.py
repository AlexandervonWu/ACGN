"""Pack and verify the original temporal captures used by the 4c472 and 26fc comparisons."""
import argparse
from collections import defaultdict
from contextlib import ExitStack
import json
from pathlib import Path
import tempfile
from zipfile import ZIP_STORED, ZipFile, ZipInfo

import verify_comparison as common
import verify_replay_census as prior

GROUPS = ("projected", prior.SEED, prior.DIAG)
LIMIT = 16 * 1024 * 1024
check, read, sha = common.require, common.read, common.sha


def write(path, value):
    path.write_text(json.dumps(value, indent=2, sort_keys=True) + "\n")


def expectations(bundle):
    """Look up every nonliteral occurrence claim in an original, receipted raw shard."""
    output = {name: {} for name in GROUPS}
    projected = bundle / "projected-control"
    registry = read(projected / "receipt.json")["shards"]
    replay = bundle / "replay-native-control"
    bindings = read(replay / "shard-bindings.json")
    historic = read(common.BASE / "shard-bindings.json")
    for table, groups in ((bundle / "comparison-projected-native/differences.jsonl.gz", ("projected",)),
                          (bundle / "comparison-replay-native/exceptions.jsonl.gz", (prior.SEED, prior.DIAG))):
        selected = defaultdict(dict)
        for delta in common.records(table):
            if delta["category"] in (common.OFFSET, common.OTHER):
                group = delta["origin"] if len(groups) == 2 else "projected"
                shard, n = delta["shard"], delta["ordinal"]
                check(group in groups and n not in selected[shard], "Invalid historical capture claim")
                selected[shard][n] = group, delta
        for shard, positions in selected.items():
            if groups == ("projected",):
                record = registry[shard]
                with ZipFile(projected / "completed-rows.zip") as archive:
                    original = archive.read(shard + ".jsonl")
                    receipt = archive.read(shard + ".receipt.json")
                check(prior.digest(original) == record["outputSha256"] and
                      prior.digest(receipt) == record["receiptSha256"], "Changed projected raw evidence")
                rows = original.splitlines()
            else:
                record = bindings[shard]
                idx = int(shard.removeprefix("shard-"))
                part = f"rows-{idx//50:03d}.zip"
                with ZipFile(common.BASE / "raw" / part) as base, ZipFile(replay / "raw-deltas" / part) as changes:
                    original = base.read(shard + ".jsonl")
                    receipt = changes.read(shard + ".receipt.json")
                    check(historic[idx]["shard"] == shard and prior.digest(original) == historic[idx]["resultSha256"] and
                          prior.digest(receipt) == record["receiptSha256"], "Changed diagnostic predecessor")
                    with changes.open(shard + ".patch") as replacement:
                        rows, _ = prior.restore_shard(original, replacement, record["rows"], record["outputSha256"], shard)
            parsed = json.loads(receipt)
            check((parsed["shard"], parsed["rows"], parsed["outputSha256"]) ==
                  (shard, len(rows), record["outputSha256"]), "Unbound temporal capture shard")
            for ordinal, (group, delta) in positions.items():
                row = json.loads(rows[ordinal])
                old = common.old_arm(row, row["expected"])
                check(row["ordinal"] == ordinal and old["sequenceKind"] == common.TEMP and
                      (old["fastSequenceSha256"] == delta["before"] if group == "projected" else
                       group == record["origin"] and old == delta["previous"]),
                      "Exception differs from original raw temporal observation")
                output[group][f"{shard}/{ordinal}.json.gz"] = old
    return output


def pack_group(folder, captures, source):
    folder.mkdir()
    parts = []
    with ExitStack() as stack:
        archive = None
        for member, old in sorted(captures.items()):
            blob = (source/member).read_bytes()
            check(prior.digest(blob) == old["temporalWitnessSha256"], "Wrong historical capture " + member)
            if archive is None or parts[-1]["captureBytes"] + len(blob) > LIMIT:
                if archive is not None:
                    archive.close()
                name = f"captures-{len(parts):03d}.zip"
                archive = stack.enter_context(ZipFile(folder/name, "x"))
                parts.append(dict(path=name, captures=0, captureBytes=0))
            info = ZipInfo(member, date_time=(2000, 1, 1, 0, 0, 0))
            info.create_system = 3
            info.compress_type = ZIP_STORED
            info.external_attr = 0o100644 << 16
            archive.writestr(info, blob)
            parts[-1]["captures"] += 1
            parts[-1]["captureBytes"] += len(blob)
    for part in parts:
        file = folder / part["path"]
        part.update(bytes=file.stat().st_size, sha256=sha(file))
    index = dict(captures=len(captures), captureBytes=sum(p["captureBytes"] for p in parts), archives=parts)
    write(folder/"archives.json", index)
    return dict(captures=index["captures"], captureBytes=index["captureBytes"], bytes=sum(p["bytes"] for p in parts),
                archives=len(parts), indexSha256=sha(folder/"archives.json"))


def chunk_reader(stack, folder):
    """Read an exact sparse set using the same member naming as the full producer."""
    lookup = {}
    index = read(folder/"archives.json")
    check({p.name for p in folder.iterdir()} == {"archives.json", *(p["path"] for p in index["archives"])},
          "Extraneous historical archive")
    for n, part in enumerate(index["archives"]):
        file = folder / f"captures-{n:03d}.zip"
        check(part["path"] == file.name and file.stat().st_size == part["bytes"] and sha(file) == part["sha256"],
              "Changed historical temporal ZIP")
        archive = stack.enter_context(ZipFile(file))
        entries = archive.infolist()
        check(len(entries) == part["captures"] > 0 and sum(e.file_size for e in entries) == part["captureBytes"],
              "Temporal ZIP extent differs")
        for entry in entries:
            check(entry.filename not in lookup, "Repeated historical capture")
            lookup[entry.filename] = archive
    check(len(lookup) == index["captures"] and sum(p["captureBytes"] for p in index["archives"]) == index["captureBytes"],
          "Historical capture extent differs")
    return lookup


def verify(bundle):
    folder = bundle/"native/historical-temporal"
    required = expectations(bundle)
    meta = read(folder/"receipt.json")
    helper = common.replay.occurrences_helper(common.HISTORY)
    check(set(p.name for p in folder.iterdir()) == {"receipt.json", *GROUPS} and
          meta["schema"] == "acgn-historical-temporal-exceptions-v1" and
          meta["projectedComparisonSha256"] == sha(bundle/"comparison-projected-native/summary.json") and
          meta["replayComparisonSha256"] == sha(bundle/"comparison-replay-native/summary.json") and
          set(meta["origins"]) == set(GROUPS), "Historical capture receipt is unbound")
    with ExitStack() as stack:
        for group in GROUPS:
            dest = folder/group
            old = required[group]
            entries = chunk_reader(stack, dest)
            index = read(dest/"archives.json")
            check(set(entries) == set(old) and meta["origins"][group] ==
                  dict(captures=len(old), captureBytes=index["captureBytes"], bytes=sum(p["bytes"] for p in index["archives"]),
                       archives=len(index["archives"]), indexSha256=sha(dest/"archives.json")),
                  "Missing or extraneous historical temporal captures in " + group)
            for member, arm in old.items():
                common.project(helper, entries[member].read, member, arm)
    return {name: folder/name for name in GROUPS}


def pack(bundle, sources):
    base = bundle/"native/historical-temporal"
    with tempfile.TemporaryDirectory(dir=base.parent) as temp:
        staged = Path(temp)/base.name
        staged.mkdir()
        expected = expectations(bundle)
        origins = {name: pack_group(staged/name, expected[name], sources[name]) for name in GROUPS}
        write(staged/"receipt.json", dict(schema="acgn-historical-temporal-exceptions-v1", origins=origins,
              projectedComparisonSha256=sha(bundle/"comparison-projected-native/summary.json"),
              replayComparisonSha256=sha(bundle/"comparison-replay-native/summary.json")))
        if base.exists():
            check({p.relative_to(staged): sha(p) for p in staged.rglob("*") if p.is_file()} ==
                  {p.relative_to(base): sha(p) for p in base.rglob("*") if p.is_file()}, "Conflicting prior archive")
        else:
            staged.rename(base)
    verify(bundle)
    return read(base/"receipt.json")


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("bundle", type=Path)
    cli.add_argument("--pack", nargs=3, type=Path, metavar=("PROJECTED", "OFFICIAL", "DIAGNOSTIC"))
    args = cli.parse_args()
    if args.pack:
        print(json.dumps(pack(args.bundle, dict(zip(GROUPS, args.pack, strict=True))), sort_keys=True))
    else:
        verify(args.bundle)
        print("Verified all historical temporal exception captures against the original raw observations.")
