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
import zipfile
from compact_natural import ARMS, summarize_batch, summarize_pools, summarize_nearest
from synthetic_report import summarize_grid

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

def derive(source, art, out, completion):
    """Extract evidence once from complete, hash-checked producer files."""
    if not __debug__:
        raise RuntimeError('This extraction requires Python assertions enabled')
    m=read(art/'run-manifest.json')
    out.mkdir()
    h=summarize_batch(source,art,out)
    h['correctPools']=summarize_pools(source,art,out)
    h['nearest']=summarize_nearest(source,art,out)
    grid=art/'slot-typing-synthetic'
    syn=out/'synthetic'
    for name in ('manifest.json','validation.json','trials.jsonl'):compress(grid/name,syn/(name+'.gz'))
    for name in ('summary.md','summary.json'):copy(grid/name,syn/name)
    copy(source/'synthetic-data/slot-typing-grid/manifest.json',syn/'source-manifest.json')
    shutil.copytree(art/'slot-typing-figures',syn/'plots')
    copy(art/'ranking-schedule.json',out/'ranking-schedule.json')
    controls=read(art/'historical-native-controls/receipt.json')
    slotted=read(art/'slotted-reference-pools.json')
    for before,after in (
        ('distance_results/diagnostic-operations-summary.md','canonical-run.md'),('alloy4fun-augmented/summary.md','augmenter-run.md'),
        ('egraph_ablation/summary.md','seven-arm-run.md'),('capability_benchmark/REPORT.md','capability-run.md'),
        ('slot-typing-natural/summary.md','slot-typing-run.md'),('historical-native-controls/receipt.json','historical-native-controls.json'),
        ('historical-native-controls/verified-controls.jsonl','historical-native-controls.jsonl'),
        ('ranking-score-parity/rank-score-parity.json','ranking-score-parity.json'),
        ('ranking-score-parity/references.jsonl.gz','inputs/references.jsonl.gz'),
        ('ranking-score-parity/ranking-scores.jsonl.gz','ranking-scores.jsonl.gz'),
        ('alloy4fun-augmented/ast_identical_cross_file_comparisons.csv','ast-identical-cross-file.csv'),('slotted-reference-pairs.csv.gz','slotted-reference-pairs.csv.gz'),
        ('slotted-reference-pools.json','slotted-reference-pools.json'),('planned-commands.txt','planned-commands.txt')):
        copy(art/before,out/after)
    compress(art/'run-manifest.json',out/'run-manifest.json.gz')
    compress(art/'alloy4fun-augmented/default_correct_pool_forms.jsonl',out/'correct-pool-forms.jsonl.gz')
    compress(art/'alloy4fun-augmented/default_correct_pool_counts.json',out/'correct-pool-counts.json.gz')
    compress(art/'alloy4fun-augmented/ast_identical_predicate_pairs.csv',out/'ast-identical-predicate-pairs.csv.gz')
    copy(art/'verified-versions.json',out/'verified-versions.json')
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
    (out/'arms').mkdir()
    with zipfile.ZipFile(out/'arms/inputs.zip','x') as archive:
        for root,arms in (('egraph_ablation',ARMS), ('capability_benchmark/arms',ARMS),
                          ('slot-typing-natural',('slotted-egraph','slotted-egraph-typed'))):
            for arm in arms:
                name=f'{root}/{arm}/pairs.csv'
                entry=zipfile.ZipInfo(name,(2000,1,1,0,0,0))
                entry.compress_type=zipfile.ZIP_DEFLATED
                entry.external_attr=0o100644<<16
                archive.writestr(entry,(art/name).read_bytes())
    h.update(edition='graph-build',schema='acgn-five-stage-edition-v1',publicationStatus='FIVE_STAGE_VERIFIED',
             slottedReferenceZeros=slotted['liveSlottedZeros'], nativeCommandOutcomes=controls['matched'],
             synthetic=summarize_grid(grid,source/'synthetic-data/slot-typing-grid'))
    counts={'rawAstDistance':Counter(),'canonicalDistance':Counter()}
    with gzip.open(out/'nearest-distances.csv.gz','rt',newline='') as src:
        for row in csv.DictReader(src):
            for key,freq in counts.items():freq[int(row[key])]+=1
    with (out/'repair-coverage.csv').open('w',newline='') as sink:
        w=csv.writer(sink);w.writerow(('radius','allSubmissions','rawAstWithinRadius','canonicalWithinRadius'))
        for radius in range(51):
            w.writerow((radius,h['nearest']['submissions'],*(sum(n for v,n in f.items() if v<=radius) for f in counts.values())))
    write(out/'five-stage-headlines.json',h)

def run(args):
    q=args.headline.resolve()
    source=args.source.resolve()
    out=args.output.resolve()
    independent=q/'verification'
    signoff=read(independent/'result.json')
    completion=read(q/'completion.json')
    if (signoff['status']!='VERIFIED' or completion['status']!='COMPLETE' or
        any(completion[k]!=signoff[k] for k in ('commit','runId','manifestSha256','jarSha256'))):
        raise ValueError('Independent audit and producer identities differ')
    shutil.copytree(independent/'derived',out)
    for name in ('result.json',*signoff['evidence']):
        copy(independent/name,out/'independent'/name)
    code=out/'reproduction'
    drivers=read(q/'preflight/driver-hashes.json')
    for name,digest in drivers.items():
        if sha(q/name)!=digest:raise ValueError('Sealed driver changed '+name)
        destination=out/'verify_headline.py' if name=='export/verify_headline.py' else code/name.removeprefix(
                'export/').removeprefix('verification/').removeprefix('preflight/')
        if destination.exists():raise ValueError('Duplicate packaged driver '+name)
        copy(q/name,destination)
    for name in ('completion.json','preflight/freeze.json','preflight/driver-hashes.json'):
        copy(q/name,code/Path(name).name)
    if any(f.stat().st_size>=90_000_000 for f in out.rglob('*') if f.is_file()):
        raise ValueError('Oversized compact artifact')
    entries=[(sha(f),f.relative_to(out).as_posix()) for f in sorted(out.rglob('*')) if f.is_file()]
    (out/'HEADLINE-SHA256SUMS').write_text(''.join(d+'  '+n+'\n' for d,n in entries))
    subprocess.run([sys.executable,'-B',out/'verify_headline.py','--repo',source,'--results',out],check=True)
    print(out,sha(out/'HEADLINE-SHA256SUMS'))

if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--headline',required=True,type=Path)
    p.add_argument('--output',required=True,type=Path)
    p.add_argument('--edition',choices=['graph-build'],default='graph-build')
    p.add_argument('--source',required=True,type=Path)
    run(p.parse_args())
