"""Recount the saved edit programs and join them to the selected measured scores."""
import argparse
from collections import Counter, defaultdict
import csv
import gzip
import hashlib
import json
from pathlib import Path

TRACE_FILES = {
    'v34': 'traces/v34.jsonl.gz',
    'prior-v45': 'traces/prior-v45.jsonl.gz',
    'v35': 'traces/v35.jsonl.gz',
    'cardinality-control': 'traces/cardinality-control.jsonl.gz',
    'owner-probe': 'owner/trace.jsonl.gz',
}


def require(value, detail):
    if not value:
        raise ValueError(detail)


def sha(path):
    digest = hashlib.sha256()
    with path.open('rb') as stream:
        for block in iter(lambda: stream.read(2**20), b''):
            digest.update(block)
    return digest.hexdigest()


def json_rows(path):
    opener = gzip.open if path.suffix == '.gz' else open
    with opener(path, 'rt') as stream:
        yield from map(json.loads, stream)


def read_json(path):
    return json.loads(path.read_bytes())


def inventory(root):
    listed = set()
    for line in (root / 'SHA256SUMS').read_text().splitlines():
        digest, relative = line.split('  ', 1)
        path = (root / relative).resolve()
        require(path.is_relative_to(root) and relative not in listed and sha(path) == digest,
                'Changed or repeated capsule file '+relative)
        listed.add(relative)
    require(listed == {p.relative_to(root).as_posix() for p in root.rglob('*')
                       if p.is_file() and p != root/'SHA256SUMS'}, 'Capsule file inventory differs')


def index(values, key):
    result = {}
    for item in values:
        identity = key(item)
        require(identity not in result, 'Duplicate identity '+str(identity))
        result[identity] = item
    return result


def jobs(root, dataset):
    checked = {}
    selected = {}
    with (root/'pairs.tsv').open(newline='') as stream:
        for row in csv.reader(stream, delimiter='\t'):
            require(len(row) == 9, 'Malformed endpoint row')
            ref, src, predicate, src_hash, target, selector, dst_hash, old, new = row
            key = src, int(ref)
            require(key not in selected and int(old) > 0 and int(new) > 0 and old != new, 'Invalid score delta')
            for relative, digest in ((src, src_hash), (target, dst_hash)):
                if relative in checked:
                    require(checked[relative] == digest, 'Inconsistent source identity '+relative)
                    continue
                for read_root in [root/'models', *([dataset] if dataset else [])]:
                    path = (read_root/relative).resolve()
                    require(path.is_relative_to(read_root.resolve()) and sha(path) == digest, 'Wrong endpoint '+relative)
                checked[relative] = digest
            selected[key] = (int(old), int(new), predicate, target, selector)
    require(len(selected) == 60 and len(checked) == 15, 'Changed cohort is incomplete')
    return selected


def trace_map(path):
    return index(json_rows(path), lambda r: (r['source'], r['ref']))


def native(row, expected):
    evidence = row['evidence']
    require(row['fast'] == row['certified'] == expected and row['status'] == evidence['status'] == 'MATCHED'
            and evidence['reason'] == 'CHECKED_NATIVE_ACTIONS_EQUAL', 'Invalid native score or status')
    require(all(evidence[k] is True for k in ('sourceCertificatesChecked','endpointCorrespondenceChecked',
                                              'fixedChoiceReplaysChecked')), 'Incomplete native checks')
    fast, certified = evidence['fastActions'], evidence['certifiedActions']
    require(fast == certified and len(fast) == evidence['fastActionCount'] == evidence['certifiedActionCount'],
            'Ordered native programs disagree')
    require(fast[0]['stage'] == 'declarationPermutation' and fast[0]['cost'] == 0, 'Missing declaration layout')
    costs = Counter()
    for action in fast:
        require(type(action['cost']) is int and action['cost'] >= 0, 'Invalid native charge')
        costs[action['stage']] += action['cost']
    require(set(costs) == {'declarationPermutation', 'declaration', 'matrix'} and sum(costs.values()) == expected,
            'Program charges disagree with scalar')
    endpoint = evidence['constructionEndpoints'][0]
    owners = endpoint['localOwnerCorrespondence']['owners']
    require(endpoint['localOwnerCorrespondence']['sourceOccurrenceTransportChecked'], 'Unauthenticated scope')
    return fast, costs['declaration'], costs['matrix'], len(fast[0]['source']), [o['opcode'] for o in owners]


def vectors(path):
    result = {}
    for src, refs, fast, certified in json_rows(path):
        require(src not in result and refs == sorted(set(refs)) and len(fast) == len(refs) and fast == certified,
                'Malformed vector '+src)
        result[src] = dict(zip(refs, fast))
    return result


def nearest(values):
    best = min(values.values())
    return {'score': best, 'referenceIds': sorted(ref for ref, cost in values.items() if cost == best)}


def join_headline(headline, root, expected, fresh):
    summary = read_json(headline/'independent/ranking.json')
    require(summary == read_json(root/'inputs/ranking-recount.json'), 'Independent ranking receipt differs')
    public = headline/'ranking-scores.jsonl.gz'
    require(sha(public) == read_json(root/'inputs/provenance.json')['publicRankingTableSha256']['v35'],
            'Current edition ranking table differs')
    selected = {src: dict(zip(refs, fast)) for src, refs, fast, cert in json_rows(public)
                if src in fresh and fast == cert}
    require(selected == fresh, 'Fresh full-corpus vectors differ')
    require(expected == change_ledger(headline/'independent/ranking-score-changes.jsonl'),
            'Changed set differs from full ranking')


def change_ledger(path):
    result = {}
    for row in json_rows(path):
        for reference, old, new in row['changes']:
            k = row['path'], reference
            require(k not in result and old != new, 'Repeated or unchanged ledger entry')
            result[k] = old, new
    return result


def check_native_ledger(path, expected):
    with path.open(newline='') as stream:
        rows = index(csv.DictReader(stream, delimiter='\t'), lambda r: (r['submission'], int(r['referenceId'])))
    require(rows.keys() == expected.keys(), 'Changed identities differ from native census input')
    for k, r in rows.items():
        require((int(r['v34']),int(r['fast'])) == expected[k] and r['fast'] == r['certified'],
                'Native census scores differ '+str(k))


def probe(root, records):
    selector = (root/'owner/pair.tsv').read_text()
    require(selector == (root/'pairs.tsv').read_text().splitlines(keepends=True)[0], 'Wrong diagnostic pair')
    observed = trace_map(root/TRACE_FILES['owner-probe'])
    k = next(iter(observed))
    require(len(observed) == 1 and k == (selector.split('\t')[1],int(selector.split('\t')[0])),
            'Ownership-probe identity differs')
    require(native(observed[k], records[k]['fast']) == native(records[k], records[k]['fast']),
            'Instrumenting the witness changes the selected program')
    data = [line for line in (root/'owner/owner.log').read_text().splitlines() if line.startswith('BIND-')]
    frames = defaultdict(list)
    for check, frame in zip(data[::2], data[1::2]):
        label, carrier, var, card, count, admitted = check.split()
        require((label,carrier,card,count,admitted) == ('BIND-CHECK','Person','ONE','frames=1','admissible=0')
                and frame == 'BIND-FRAME exactVariable=true parsed=false range=ONE sourceOne=false owner=this=true issued=true',
                'Unexpected guard observation')
        frames[var].append(frame)
    require(len(data) == 8 and {v:len(f) for v,f in frames.items()} == {'_q0':2,'_q1':2}, 'Incomplete guard probe')
    return {'submission': k[0], 'referenceId': k[1], 'enclosingBindersWithoutAuthorizedParsedSlot': sorted(frames),
            'checksPerBinder': 2}


def recount(root, dataset=None, headline=None, census=None, replayed=None, prior_rankings=None):
    selected = jobs(root, dataset)
    expected = {k: v[:2] for k,v in selected.items()}
    source = read_json(root/'inputs/provenance.json')
    ranking = read_json(root/'inputs/ranking-recount.json')
    require(ranking['status'] == 'VERIFIED' and ranking['freshRunId'] == source['fullRankingRun']
            and ranking['freshJar'] == source['sourceCommits']['v35']['jarSha256']
            and ranking['freshSource'] == source['sourceCommits']['v35']['commit'], 'Unbound ranking source')
    require(sha(root/'inputs/ranking-score-changes.jsonl') == ranking['changeLedgerSha256']
            and change_ledger(root/'inputs/ranking-score-changes.jsonl') == expected,
            'Endpoint table and independent full-corpus changes differ')
    old, fresh = (vectors(root/'inputs'/(arm+'-selected-ranks.jsonl')) for arm in ('v34','v35'))
    require(old.keys() == fresh.keys() and {k:(old[k[0]][k[1]], fresh[k[0]][k[1]]) for k in selected} == expected
            and {(s,r) for s,v in fresh.items() for r in v} == set(selected)
            and {(s,r) for s,v in old.items() for r in v} == set(selected), 'Incomplete changed ranking vectors')
    if prior_rankings:
        require(sha(prior_rankings)==source['publicRankingTableSha256']['v34']==ranking['priorScoresSha256'],
                'Historical ranking table differs from measured v3.4')
        historical={s:dict(zip(refs,fast)) for s,refs,fast,cert in json_rows(prior_rankings)
                    if s in old and fast==cert}
        require(historical==old,'Historical full-corpus vectors differ')
    if headline: join_headline(headline, root, expected, fresh)
    if census: check_native_ledger(census, expected)
    # Keep only one decoded engine capture resident at a time. The programs used below are the
    # producer's ordered action lists; zero-charge choices remain part of the comparison.
    programs = {}
    for arm, path in TRACE_FILES.items():
        if arm == 'owner-probe': continue
        rows = trace_map(root/path)
        require(rows.keys() == selected.keys(), 'Missing native endpoints '+arm)
        programs[arm] = {k:native(row,expected[k][0 if arm in ('v34','cardinality-control') else 1])
                         for k,row in rows.items()}
        if arm == 'v35': witness = probe(root, rows)
        del rows
    score_deltas = Counter()
    component_deltas = Counter()
    for k,(a,b) in expected.items():
        v34, prior, current, control = (programs[arm][k] for arm in ('v34','prior-v45','v35','cardinality-control'))
        require(v34[0] != current[0] and prior == current and control == v34, 'Unexpected native program '+str(k))
        require((v34[3],v34[4],current[3],current[4]) == (3,[],2,['EXISTS']), 'Unexpected binder ownership '+str(k))
        score_deltas[b-a] += 1
        component_deltas[(current[1]-v34[1],current[2]-v34[2])] += 1
    if replayed:
        for arm, path in replayed:
            require(arm in TRACE_FILES, 'Unknown replay arm '+arm)
            captures = trace_map(Path(path))
            original = trace_map(root/TRACE_FILES[arm])
            require(captures and captures.keys() <= original.keys(), 'Extra or empty replay cohort')
            for k, row in captures.items():
                reference = original[k]
                require(native(row,reference['fast']) == native(reference,reference['fast']),
                        'Replayed program changed '+str(k))
            print(f"Reproduced {len(captures)} complete programs in {arm}.")
    per_submission = [{'source':s, 'v34':nearest(old[s]),'v35':nearest(fresh[s])} for s in sorted(old)]
    changed_best = sum(s['v34']['score'] != s['v35']['score'] for s in per_submission)
    changed_set = sum(s['v34']['referenceIds'] != s['v35']['referenceIds'] for s in per_submission)
    require((len(expected),len(old),changed_best,changed_set)==tuple(ranking[k] for k in
            ('changedScores','submissionsWithChangedScores','changedBestScore','changedNearestReferenceSets')),
            'Changed cohort differs from independent full-corpus totals')
    return {'schema':'candis-ranking-change-summary-v1','fullRankingComparisons':ranking['referenceScores'],
            'fullRankingRun':ranking['freshRunId'],'changedComparisons':len(selected),'changedSubmissions':len(old),
            'oldAndNewProgramsDiffer':len(selected),'priorV45ProgramsEqualV35':len(selected),
            'oneLineControlRestoresV34Programs':len(selected),'changedNearestSets':changed_set,
            'changedBestScores':changed_best,'scoreChanges':[{'increase':v,'comparisons':n} for v,n in sorted(score_deltas.items())],
            'componentChanges':[{'declarationDelta':d,'matrixDelta':m,'comparisons':n}
                                for (d,m),n in sorted(component_deltas.items())],
            'nearestBySubmission':per_submission,'witness':witness}


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--package', type=Path, default=Path(__file__).resolve().parent)
    p.add_argument('--dataset', type=Path, help='also hash the original external classified-data files')
    p.add_argument('--headline', type=Path, help='also join against the complete current headline ledgers')
    p.add_argument('--prior-rankings', type=Path, help='also check the archived full v3.4 ranking-scores.jsonl.gz')
    p.add_argument('--native-score-changes', type=Path, help='also check every selected native score delta')
    p.add_argument('--replayed', nargs=2, action='append', metavar=('ARM','JSONL_GZ'),
                   help='compare a supplied regenerated subset or full capture to the same published ordered programs')
    args=p.parse_args()
    root=args.package.resolve()
    inventory(root)
    summary = recount(root,args.dataset,args.headline,args.native_score_changes,args.replayed,args.prior_rankings)
    require(summary == read_json(root/'summary.json'), 'Published ranking-change summary differs from recount')
    print(f"Verified {summary['changedComparisons']} changed scores on {summary['changedSubmissions']} submissions, "
          f"{summary['priorV45ProgramsEqualV35']} prior-v45 matches and "
          f"{summary['oneLineControlRestoresV34Programs']} restored v3.4 ordered programs.")

if __name__=='__main__':
    main()
