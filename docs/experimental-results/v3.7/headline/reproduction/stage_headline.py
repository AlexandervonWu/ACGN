"""Stage measured, verified five-stage paper inputs in a fresh external directory."""
import argparse
from collections import Counter
import csv
import gzip
import hashlib
import json
from pathlib import Path
import shutil
import subprocess
import sys
from compare_releases import compare
from classroom_example import measured

def read(path):
    return json.loads(path.read_bytes())

def write(path,data):
    path.write_text(json.dumps(data,sort_keys=True,indent=2)+'\n')

def sha(path):
    with path.open('rb') as stream:
        digest=hashlib.sha256()
        for block in iter(lambda:stream.read(2**20),b''):
            digest.update(block)
        return digest.hexdigest()

def copy(src,dst):
    dst.parent.mkdir(exist_ok=True,parents=True)
    shutil.copyfile(src,dst)

def compress(src,dst):
    dst.parent.mkdir(exist_ok=True,parents=True)
    with src.open('rb') as a,dst.open('xb') as b,gzip.GzipFile(filename='',mode='wb',fileobj=b,mtime=0) as g:shutil.copyfileobj(a,g)

def run(args):
    here=Path(__file__).resolve().parent
    q=args.headline.resolve()
    source=(args.source or q.parent/'source').resolve()
    archive=(args.archive or q/'archive-v3.4').resolve()
    art=(args.artifacts or q/'run/artifacts').resolve()
    independent=(args.independent or q/'verification').resolve()
    completion=read((args.completion or q/'completion.json').resolve())
    signoff=read(independent/'result.json')
    m=read(art/'run-manifest.json')
    if not (m['status']=='complete' and completion['status']=='COMPLETE' and signoff['status']=='VERIFIED' and m['git']['commit']==completion['commit']==signoff['commit'] and m['runId']==completion['runId']==signoff['runId'] and sha(art/'run-manifest.json')==completion['manifestSha256']==signoff['manifestSha256'] and m['experimentJar']['sha256']==signoff['jarSha256']):raise ValueError('Independent run and five-stage producer identity mismatch')
    old=archive/'docs/experimental-results/v3.4'
    code=old/'reproduction'
    sys.path.insert(0,str(code))
    from compact_natural import summarize_batch,summarize_pools,summarize_nearest
    from synthetic_report import summarize_grid
    out=args.output.resolve()
    out.mkdir()
    h=summarize_batch(archive,art,out)
    h['correctPools']=summarize_pools(archive,art,out)
    h['nearest']=summarize_nearest(archive,art,out)
    grid=art/'slot-typing-synthetic'
    syn=out/'synthetic'
    for name in ('manifest.json','validation.json','trials.jsonl'):compress(grid/name,syn/(name+'.gz'))
    for name in ('summary.md','summary.json'):copy(grid/name,syn/name)
    copy(source/'synthetic-data/slot-typing-grid/manifest.json',syn/'source-manifest.json')
    shutil.copytree(art/'slot-typing-figures',syn/'plots')
    controls=read(art/'historical-native-controls/receipt.json')
    hist=read(art/'historical-coverage/historical-coverage.json')
    ranks=read(art/'historical-rank-witnesses/paid-rank-witnesses.json')
    slotted=read(art/'slotted-reference-pools.json')
    for before,after in (
        ('distance_results/diagnostic-operations-summary.md','canonical-run.md'),('alloy4fun-augmented/summary.md','augmenter-run.md'),
        ('egraph_ablation/summary.md','seven-arm-run.md'),('capability_benchmark/REPORT.md','capability-run.md'),
        ('slot-typing-natural/summary.md','slot-typing-run.md'),('historical-native-controls/receipt.json','historical-native-controls.json'),
        ('historical-native-controls/verified-controls.jsonl','historical-native-controls.jsonl'),('historical-coverage/historical-coverage.json','historical-coverage.json'),
        ('historical-coverage/historical-pairs.json.gz','historical-pairs.json.gz'),('ranking-score-parity/rank-score-parity.json','ranking-score-parity.json'),
        ('historical-rank-witnesses/paid-rank-witnesses.json','paid-rank-witnesses.json'),('historical-rank-witnesses/measured-witnesses.jsonl','paid-rank-witnesses-measured.jsonl'),
        ('historical-rank-witnesses/comparison-v36.json','paid-rank-witnesses-v36-comparison.json'),('historical-rank-witnesses/native-replays.jsonl','paid-rank-witnesses-replays.jsonl'),('historical-rank-witnesses/floor.jsonl','paid-rank-witnesses-floor.jsonl'),
        ('alloy4fun-augmented/ast_identical_cross_file_comparisons.csv','ast-identical-cross-file.csv'),('slotted-reference-pairs.csv.gz','slotted-reference-pairs.csv.gz'),
        ('slotted-reference-pools.json','slotted-reference-pools.json'),('planned-commands.txt','planned-commands.txt')):
        copy(art/before,out/after)
    copy(source/'scripts/testdata/natural-slotted-zero-paths.txt',out/'original-slotted-zero-paths.txt')
    compress(art/'run-manifest.json',out/'run-manifest.json.gz')
    copy(art/'egraph_ablation/comparison.json',out/'natural-seven-arm.json')
    copy(art/'capability_benchmark/arms/comparison.json',out/'capability-seven-arm.json')
    peaks={}
    for run in read(out/'natural-seven-arm.json')['runs']:
        arm=run['engine']
        pairs=art/'egraph_ablation'/arm/'pairs.csv'
        with pairs.open(newline='') as stream:
            maximum=max(csv.DictReader(stream),key=lambda row:int(row['totalNanos']))
        peaks[arm]=dict(path=maximum['relativePath'],totalNanos=int(maximum['totalNanos']),pairsSha256=sha(pairs))
    write(out/'natural-arm-maxima.json',peaks)
    receipt={k:m[k] for k in ('runId','startedAt','completedAt','identitySha256','source','git','dataset','configuration','runtime','experimentJar','dependencies','status')}
    receipt.update(manifestSha256=completion['manifestSha256'],stages=[{k:x[k] for k in ('name','commandSha256','recordedAt')} for x in m['stages']],fullManifestVerified=True)
    write(out/'run-receipt.json',receipt)
    write(out/'classroom-example.json',measured(archive,art))
    inroot=out/'inputs'
    for before,after in (('2026-11-25/references.jsonl.gz','references.jsonl.gz'),('v3.3/changed-v31-pool-zeros.json','v33-changed-v31-pool-zeros.json')):
        copy(archive/'docs/experimental-results'/before,inroot/after)
    for filename in ('PoolScalars.java','example.als','reference-catalog.tsv'):
        copy(archive/'docs/experimental-results/exhaustive-ranking-replay/reference-pool-scores'/filename,inroot/'classroom'/filename)
    for name in ('result.json',*signoff['evidence']):copy(independent/name,out/'independent'/name)
    for name in ('audit_common.py','audit_grid.py','audit_natural.py','audit_ranking.py'):
        copy(q/'verification'/name,out/'reproduction'/name)
    for name in ('stage_headline.py','compare_releases.py','classroom_example.py'):copy(here/name,out/'reproduction'/name)
    for name in ('compact_natural.py','synthetic_report.py'):copy(code/name,out/'reproduction'/name)
    verifier=here/'verify_headline.py'
    if not verifier.is_file():verifier=here.parent/'verify_headline.py'
    copy(verifier,out/'verify_headline.py')
    for name in ('historical-inputs.json','independent-checks.json','plan.json','driver-hashes.json'):
        copy(q/'preflight'/name,out/'reproduction'/name)
    for name in ('supervisor.py','postrun.py','run-once.py','start.sh','check-ranking-scores.py','replay-controls.py','settings.py','admit.py','service.py','witness_compare.py','launch-service.sh'):
        copy(q/name,out/'reproduction'/name)
    copy(q/'bin/jdk-driver',out/'reproduction/bin/jdk-driver')
    copy(q/'preflight/dependencies.json',out/'reproduction/dependencies.json')
    if (q/'preflight/freeze.json').is_file():copy(q/'preflight/freeze.json',out/'reproduction/freeze.json')
    previous=compare(old,out,out/'prior-comparison')
    h.update(edition=args.edition,schema='acgn-five-stage-edition-v1',publicationStatus='FIVE_STAGE_VERIFIED',sourceScopeRetention=hist['metrics'],slottedReferenceZeros=slotted['liveSlottedZeros'],nativeCommandOutcomes=controls['matched'],freshHistoricalPaidGate={k:ranks[k] for k in ('pairs','directions','matched','runId','jarSha256')},synthetic=summarize_grid(grid,source/'synthetic-data/slot-typing-grid'),previousEdition=dict(edition='v3.4',publicationCommit='9551f35d0f011ef1ac2c6382eaf32574d1322ff8',identityChanges=previous,ranking=read(independent/'ranking.json')))
    counts={'rawAstDistance':Counter(),'canonicalDistance':Counter()}
    with gzip.open(out/'nearest-distances.csv.gz','rt',newline='') as src:
        for row in csv.DictReader(src):
            for key,freq in counts.items():freq[int(row[key])]+=1
    with (out/'repair-coverage.csv').open('w',newline='') as sink:
        w=csv.writer(sink);w.writerow(('radius','allSubmissions','rawAstWithinRadius','canonicalWithinRadius'))
        for radius in range(51):
            w.writerow((radius,h['nearest']['submissions'],*(sum(n for v,n in f.items() if v<=radius) for f in counts.values())))
    write(out/'five-stage-headlines.json',h)
    entries=[(sha(f),f.relative_to(out).as_posix()) for f in sorted(out.rglob('*')) if f.is_file()]
    (out/'HEADLINE-SHA256SUMS').write_text(''.join(d+'  '+n+'\n' for d,n in entries))
    subprocess.run([sys.executable,'-B',out/'verify_headline.py','--repo',source,'--results',out],check=True)
    print(out,sha(out/'HEADLINE-SHA256SUMS'))

if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--headline',required=True,type=Path)
    p.add_argument('--output',required=True,type=Path)
    p.add_argument('--edition',default='v3.5')
    for name in ('artifacts','completion','source','archive','independent'):p.add_argument('--'+name,type=Path)
    run(p.parse_args())
