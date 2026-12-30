"""Offline CPU diagnostics for the matched natural Slotted runs.

Run strata.py OUTPUT.json COMPLETED_FOLDER or strata.py OUTPUT.json --check.
The typed census defines fixed input populations for both arms. Membership
does not imply the untyped engine made the same pruning decisions. Sum CPU
within each JVM before comparing blocks. These intervals are descriptive.
"""
from collections import Counter, defaultdict
import csv
import gzip
import hashlib
import io
import json
from pathlib import Path
import sys

from paired import analyze, collect

HERE = Path(__file__).resolve().parent
GROUPS = HERE.parent / 'nested-prefix/groups.csv.gz'
PLAN = json.loads((HERE / 'slots.json').read_bytes())
COUNTS = dict(sameSkips=56302, newUniform=3594, otherMixed=316, nestedMixed=1386)
POPULATIONS = {label: [label] for label in COUNTS}
POPULATIONS['gained'] = [label for label in COUNTS if label != 'sameSkips']
POPULATIONS['all'] = list(COUNTS)
METRICS = ('comparisonCpuNanos', 'engineCpuNanos', 'adapterCpuNanos')


def digest(raw):
    return hashlib.sha256(raw).hexdigest()


def census():
    raw = GROUPS.read_bytes()
    labels = []
    with gzip.open(io.BytesIO(raw), 'rt', encoding='utf-8', newline='') as stream:
        for i, row in enumerate(csv.DictReader(stream)):
            if row['id'] != str(i):
                raise ValueError(f'Census order at pair {i}')
            labels.append(row['class'])
    if Counter(labels) != COUNTS:
        raise ValueError('Unexpected census populations')
    return labels, digest(raw)


def aggregate(path, trial, labels, paths):
    raw = path.read_bytes()
    if digest(raw) != trial['outputSha']:
        raise ValueError(f'Changed output {path}')
    totals = {label: dict.fromkeys(METRICS, 0) for label in COUNTS}
    first = not paths
    with io.TextIOWrapper(io.BytesIO(raw), encoding='utf-8', newline='') as stream:
        for i, (label, row) in enumerate(zip(labels, csv.DictReader(stream), strict=True)):
            name = row['relativePath']
            if first:
                paths.append(name)
            if not name or paths[i] != name or row['success'] != 'true':
                raise ValueError(f'Unexpected pair {i} in {path}')
            for metric in METRICS:
                value = int(row[metric])
                if value < 0:
                    raise ValueError(f'Negative {metric} at pair {i} in {path}')
                totals[label][metric] += value
    if first and len(set(paths)) != len(labels):
        raise ValueError(f'Duplicate paths in {path}')
    # bench.py converted metrics.properties totals to seconds before sealing the ledger.
    if sum(t['engineCpuNanos'] for t in totals.values()) / 1e9 != trial['engineCpu']:
        raise ValueError(f'Engine CPU differs from verified total in {path}')
    return totals


def summarize(rows):
    planned = ((i, j, arm, side) for i, (arm, order) in enumerate(PLAN['blocks'])
               for j, side in enumerate(order))
    arms = defaultdict(lambda: {g: defaultdict(dict) for g in POPULATIONS})
    for row, key in zip(rows, planned, strict=True):
        if (row['block'], row['position'], row['arm'], row['side']) != key:
            raise ValueError('Unexpected Slotted block order')
        totals = row['totals']
        if totals.keys() != COUNTS.keys() or any(
                set(t) != set(METRICS) or any(type(v) is not int or v <= 0 for v in t.values())
                for t in totals.values()):
            raise ValueError(f'Invalid CPU totals for {key}')
        for group, labels in POPULATIONS.items():
            pair = arms[row['arm']][group][row['block']]
            seconds = {m: sum(totals[g][m] for g in labels) / 1e9 for m in METRICS}
            pair[row['side']] = dict(position=row['position'], **seconds)
    result = {}
    for arm, groups in arms.items():
        result[arm] = {}
        for group, blocks in groups.items():
            pairs = list(blocks.values())
            result[arm][group] = {m.removesuffix('Nanos'): analyze(pairs, m, 'A', 'B') for m in METRICS}
    return result


def report(folder):
    manifest = json.loads((folder / 'manifest.json').read_bytes())
    if any(manifest[k] != v for k, v in PLAN.items()):
        raise ValueError('Expected the matched release slots.json plan')
    labels, group_sha = census()
    paths, rows = [], []
    for trial in collect([folder]):
        name = f"{trial['block']:02d}-{trial['position']}-{trial['arm']}-{trial['side']}"
        if trial['status'] or trial['errors'] or trial['changedValues'] or trial['rows'] != len(labels):
            raise ValueError(f'Unverified results in {name}')
        row = {k: trial[k] for k in ('block', 'position', 'arm', 'side', 'outputSha')}
        row['totals'] = aggregate(folder / name / 'pairs.csv', trial, labels, paths)
        rows.append(row)
    return dict(jars=PLAN['jars'], groupsSha=group_sha, orderedPathsSha=digest('\0'.join(paths).encode()),
                ledgerSha=json.loads((folder / 'complete.json').read_bytes())['sha'],
                counts=COUNTS, rows=rows, summary=summarize(rows))


if __name__ == '__main__':
    out = Path(sys.argv[1])
    if sys.argv[2] == '--check':
        data = json.loads(out.read_bytes())
        if data['jars'] != PLAN['jars'] or data['counts'] != COUNTS or data['groupsSha'] != census()[1]:
            raise ValueError('Changed release or census')
        if data['summary'] != summarize(data['rows']):
            raise ValueError('Changed CPU summary')
        print('Recomputed CPU diagnostics from', len(data['rows']), 'JVM totals')
    else:
        data = report(Path(sys.argv[2]))
        with out.open('x') as stream:
            json.dump(data, stream, indent=2, sort_keys=True)
            stream.write('\n')
