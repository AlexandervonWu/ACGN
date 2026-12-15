"""Check saved evidence or rerun Fast with fold-exclusive indexed seeds removed.

From the repository root, with this directory as $D, run
    python3 -B "$D/transfer.py" --check-ledgers
    python3 -B "$D/transfer.py" --check
    python3 -B "$D/transfer.py" --replay /path/to/acgn-experiments.jar --check

--write saves regenerated summaries. With --replay it also saves all three ledgers.
Run tiers.py first to authenticate the unchanged Tier 3 comparison.
"""
import argparse
from collections import Counter, defaultdict
import csv
import gzip
import hashlib
import io
import json
from pathlib import Path
from tempfile import TemporaryDirectory
from transfer_replay import HERE, JAR, LEDGER, donors, inputs, partition, replay, require

SEEDS = HERE / 'transfer-seeds.tsv.gz'
SCORES = {'exercise': HERE / 'transfer-scores.tsv.gz', 'model': HERE / 'transfer-model-scores.tsv.gz'}


def digest(text):
    return hashlib.sha256(text.encode()).hexdigest()


def baseline():
    middle = gzip.decompress((HERE / 'middle.tsv.gz').read_bytes()).decode()
    tiers = json.loads((HERE / 'tiers.json').read_text())
    require(digest(middle) == tiers['middleTextSha256'], 'Different Tier 3 evidence')
    tier3 = set()
    with gzip.open(LEDGER, 'rt') as data:
        for (path, _, distance), row in zip((line.split('\t') for line in middle.splitlines()),
                                             csv.DictReader(data), strict=True):
            require(path == row['path'] and int(distance) >= 0, 'Invalid Tier 3 row ' + path)
            if int(distance) == 0:
                require(row['status'] == 'CORRECT', 'Unexpected incorrect zero ' + path)
                tier3.add(path)
    expected = tiers['tiers'][2]
    require(expected['tier'] == 3 and expected['correct'] == len(tier3)
            and expected['incorrect'] == 0, 'Mismatched Tier 3 summary')
    return tier3, digest(middle)


def measure_fold(seeds, scores, unit, base):
    _, folds, positives, _, expected, templates = inputs()
    folds = partition(folds, unit)
    keys, patterns, structural = donors(seeds, expected, folds, templates)
    positive_paths = {p for p, _, _ in positives}
    require(all(bool(ids) == (path in positive_paths) == (key in structural)
                for path, key, ids in (line.split('\t') for line in seeds.splitlines())),
            'Structural and scoped-only seed partitions changed')
    members, hits = defaultdict(set), set()
    observed = set()
    for line, (path, _, _) in zip(scores.splitlines(), positives, strict=True):
        name, distance, ids = line.split('\t')
        require(name == path and int(distance) >= 0, 'Mismatched result ' + path)
        exercise = folds[path]
        members[exercise].add(path)
        if int(distance) == 0:
            hits.add(path)
        witnesses = ids.split(',') if ids else []
        require(witnesses == sorted(set(witnesses)), 'Invalid root witness list ' + path)
        for key in witnesses:
            require(key in structural and keys[key] - {exercise}, 'No external seed ' + key)
        observed.update(witnesses)

    def counts(paths):
        if base is None:
            return dict(positives=len(paths), transfer=len(paths & hits))
        before, after = paths & base, paths & hits
        return dict(positives=len(paths), tier3=len(before), transfer=len(after),
                    retained=len(before & after), gains=len(after - before),
                    losses=len(before - after), missedByBoth=len(paths - before - after))

    def histogram(items):
        return dict(sorted(Counter(str(len(origins)) for origins in items).items()))

    def exclusive(items):
        return Counter(next(iter(s)) for s in items if len(s) == 1)

    removed_keys = exclusive(keys.values())
    removed_structural = exclusive(keys[k] for k in structural)
    removed_patterns = exclusive(patterns.values())
    rows = []
    for name, paths in sorted(members.items()):
        model, _, left = name.partition('/')
        row = dict(model=model)
        if unit == 'exercise':
            row['left'] = left
        rows.append(dict(**row, **counts(paths), removedKeys=removed_keys[name],
                         removedStructuralKeys=removed_structural[name], removedTemplates=removed_patterns[name]))
    all_paths = set().union(*members.values())
    require(len(all_paths) == 18778 and (base is None or base <= all_paths), 'Incomplete correct cohort')
    totals = counts(all_paths)
    for key, total in totals.items():
        require(sum(r[key] for r in rows) == total, 'Non-partitioning counts')
    summary = dict(folds=len(rows), **totals, observedIndexedRootKeys=len(observed),
                   keysBySeedFoldCount=histogram(keys.values()),
                   structuralKeysBySeedFoldCount=histogram(keys[k] for k in structural),
                   templatesBySeedFoldCount=histogram(patterns.values()), scoresTextSha256=digest(scores))
    if base is not None:
        summary.update(foldsWithGains=sum(r['gains'] > 0 for r in rows),
                       foldsWithLosses=sum(r['losses'] > 0 for r in rows))
    stream = io.StringIO()
    writer = csv.DictWriter(stream, list(rows[0]), lineterminator='\n')
    writer.writeheader()
    writer.writerows(rows)
    return summary, stream.getvalue(), hits


def measure(seeds, scores, base, middle_hash):
    summary = dict(engine='Fast', measuredJarSha256=JAR, seedRows=3340, indexedKeys=1354,
                   structuralKeys=1331, directedTemplates=2812, middleTextSha256=middle_hash,
                   structuralSeedRows=sum(not line.endswith('\t') for line in seeds.splitlines()),
                   seedsTextSha256=digest(seeds),
                   analysis={n: hashlib.sha256((HERE / n).read_bytes()).hexdigest()
                             for n in ('transfer.py', 'transfer_replay.py', 'Transfer.java')})
    outputs, hits = {}, {}
    for unit in SCORES:
        summary[unit], table, hits[unit] = measure_fold(seeds, scores[unit], unit, base)
        outputs[HERE / f'transfer-{unit}s.csv'] = table
    summary['modelVsExercise'] = dict(retained=len(hits['exercise'] & hits['model']),
                                      gains=len(hits['model'] - hits['exercise']),
                                      losses=len(hits['exercise'] - hits['model']))
    outputs[HERE / 'transfer.json'] = json.dumps(summary, sort_keys=True, indent=2) + '\n'
    return outputs


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('--replay', type=Path, metavar='JAR')
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument('--check', action='store_true', help='compare with archived ledgers and summaries (default)')
    mode.add_argument('--write', action='store_true', help='save summaries and any freshly replayed ledgers')
    mode.add_argument('--check-ledgers', action='store_true',
                      help='independently check only the transfer records, without a Tier 3 comparison')
    args = parser.parse_args()
    base, middle_hash = (None, None) if args.check_ledgers else baseline()
    if args.replay:
        with TemporaryDirectory(prefix='transfer-') as tmp:
            seeds, scores = replay(args.replay, Path(tmp))
    else:
        seeds = gzip.decompress(SEEDS.read_bytes()).decode()
        scores = {unit: gzip.decompress(p.read_bytes()).decode() for unit, p in SCORES.items()}
    # Pin the uncompressed text so the raw checks are independent of the generated reports.
    require(digest(seeds) == 'a1cbe9f4d4faf8a4bd768bb0ab9366613c102011bff79c76ca548b8a1aa47a7b',
            'Changed per-seed template membership')
    require(digest(scores['exercise']) == 'c67caf59da2dbdfb94f54224cb50fe9c81ef866a52752dc83a96192ee8343c91'
            and digest(scores['model']) == 'ad571af8672d03bf9e20f39dc50509e3171b6ee6e960745c70e6c3ccfb6c02a4',
            'Changed transfer score or root witness')
    outputs = measure(seeds, scores, base, middle_hash)
    if args.replay:
        for path, text in [(SEEDS, seeds)] + [(p, scores[u]) for u, p in SCORES.items()]:
            if args.write:
                path.write_bytes(gzip.compress(text.encode(), mtime=0))
            else:
                require(gzip.decompress(path.read_bytes()) == text.encode(), 'Changed ledger ' + path.name)
    if args.check_ledgers:
        print(outputs[HERE / 'transfer.json'], end='')
        return
    for path, text in outputs.items():
        if args.write:
            path.write_text(text)
        else:
            require(path.read_text() == text, 'Changed summary ' + path.name)
    print(outputs[HERE / 'transfer.json'], end='')


if __name__ == '__main__':
    main()
