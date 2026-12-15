"""Recount the matched tiers. With --replay compare source replays before reporting."""
import argparse
import csv
import gzip
import hashlib
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
HEAD = HERE.parent / "v3.8/headline"
MIDDLE = HERE / "middle.tsv.gz"
PINS = {
    "ablation-distances.csv.gz": "5ff0e42ad061e2dc280d84ac9af264b43e5df4814288d3e9a5b3afa4a1a967b3",
    "natural-slot-typing.json": "15e612c63fdea7c0978e39b4556fb6b3d6513745ae89141f31189f9984aca9ad",
    "paired-comparisons.jsonl.gz": "1ff581d065b9fc9c1d82adc8cdbffbb4ca972ba852ada8151046f807074b8ca4",
}


def require(test, message):
    if not test:
        raise ValueError(message)


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def measure(middle, full):
    for name, digest in PINS.items():
        require(sha(HEAD / name) == digest, "Changed input " + name)
    typed = json.loads((HEAD / "natural-slot-typing.json").read_bytes())
    require(typed["equivalenceDisagreementPairs"] == 0 and typed["equivalenceTransitions"] == [
        dict(retained=2228, noLongerEquivalent=0, newlyEquivalent=0,
             **{"from": "slotted-egraph", "to": "slotted-egraph-typed"})], "Slot arms differ")
    with gzip.open(HEAD / "paired-comparisons.jsonl.gz", "rt") as f:
        paired = {p["path"]: (p["status"], p["left"], p["right"], p["distance"])
                  for p in map(json.loads, f)}
    matches = [set() for _ in range(4)]
    positive = set()
    paths = set()
    with gzip.open(HEAD / "ablation-distances.csv.gz", "rt") as f:
        for row, line in zip(csv.DictReader(f), middle.splitlines(), strict=True):
            path, t2, t3 = line.split("\t")
            t4 = int(row["canonical"])
            require(path == row["path"] and path not in paths and
                    paired[path] == (row["status"], row["left"], row["right"], t4)
                    and int(row["typed-slotted-port-egraph"]) == t4, "Ledger mismatch " + path)
            if full is not None:
                require(full.pop(path) == t4, "Default replay mismatch " + path)
            paths.add(path)
            if row["status"] == "CORRECT":
                positive.add(path)
            # The typed and untyped baseline agree per pair on the zero test only.
            for score, found in zip((int(row["slotted-egraph"]), int(t2), int(t3), t4), matches):
                require(score >= 0, "Failed comparison " + path)
                if score == 0:
                    found.add(path)
    require(len(paths) == len(paired) == 61598 and len(positive) == 18778
            and matches[3] == positive and len(matches[0]) == 2228 and not full, "Cohort mismatch")
    tiers = []
    for i, found in enumerate(matches):
        item = dict(tier=i+1, correct=len(found & positive), incorrect=len(found - positive))
        if i:
            prior = matches[i-1] & positive
            item.update(gained=len(found & positive - prior), lost=len(prior - found),
                        retained=len(prior & found))
        tiers.append(item)
    return dict(correct=len(positive), incorrect=len(paths - positive), tiers=tiers,
                middleTextSha256=hashlib.sha256(middle.encode()).hexdigest(),
                analysis={n: sha(HERE / n) for n in ("RuleTiers.java", "replay.sh", "tiers.py")})


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--replay", nargs=2, type=Path, metavar=("MIDDLE", "DEFAULT"))
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--check", action="store_true", help="check the committed evidence (default)")
    mode.add_argument("--write", action="store_true", help="save a successful new replay")
    args = parser.parse_args()
    if args.write and not args.replay:
        parser.error("--write requires --replay")
    full = None
    if args.replay:
        middle = args.replay[0].read_text()
        records = args.replay[1].read_text().splitlines()
        full = {k: int(v) for k, v in (r.split("\t") for r in records)}
        require(len(full) == len(records) == 61598, "Partial default replay")
    else:
        middle = gzip.decompress(MIDDLE.read_bytes()).decode()
    result = measure(middle, full)
    summary = HERE / "tiers.json"
    if args.write:
        MIDDLE.write_bytes(gzip.compress(middle.encode(), mtime=0))
        summary.write_text(json.dumps(result, indent=2, sort_keys=True) + "\n")
    else:
        require(gzip.decompress(MIDDLE.read_bytes()).decode() == middle, "Different middle scores")
        require(json.loads(summary.read_bytes()) == result, "Changed tier results")
    print(result)


if __name__ == "__main__":
    main()
