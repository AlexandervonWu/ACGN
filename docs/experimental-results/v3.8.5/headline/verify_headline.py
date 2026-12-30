"""Verify compact v3.8 results with Python 3.10+ and the measured Java and corpus sources."""
import argparse
import gzip
import hashlib
import json
from pathlib import Path
import shutil
import sys
import tempfile

sys.dont_write_bytecode=True
here=Path(__file__).resolve().parent
sys.path[:0]=[str(here/'reproduction'),str(here.parent/'verification')]
from audit_common import artifacts, producer, read, require, rows, sha
import audit_grid, audit_natural, audit_ranking
from synthetic_report import summarize_grid

def expanded_sha(path):
    with gzip.open(path,'rb') as f:
        digest=hashlib.sha256()
        for block in iter(lambda:f.read(2**20),b''):digest.update(block)
        return digest.hexdigest()

def inventory(e):
    hashes={}
    for line in (e/'HEADLINE-SHA256SUMS').read_text().splitlines():
        digest,name=line.split('  ',1)
        file=e/name
        require(name not in hashes and file.resolve().is_relative_to(e) and not file.is_symlink()
                and sha(file)==digest,'Changed or duplicate file '+name)
        hashes[name]=digest
    files={f.relative_to(e).as_posix() for f in e.rglob('*') if f.is_file() and '__pycache__' not in f.parts}
    require(files==hashes.keys()|{'HEADLINE-SHA256SUMS'},'Unlisted or missing compact file')
    return hashes

def receipt(e,h,m,hashes):
    signoff=read(e/'independent/result.json')
    r=read(e/'run-receipt.json')
    code=e/'reproduction'
    completion=read(code/'completion.json')
    digest=expanded_sha(e/'run-manifest.json.gz')
    identity=dict(producer(m),manifestSha256=digest)
    require(m['status']=='complete' and m['git']['dirty'] is False and signoff['status']=='VERIFIED'
            and completion['status']=='COMPLETE' and completion['exitCode']==0
            and all(signoff[k]==completion[k]==v for k,v in identity.items()),'Changed producer identity')
    keys=('schemaVersion','runId','git','source','experimentJar','dependencies','dataset','configuration','commands','runtime')
    data=json.dumps({k:m[k] for k in keys},sort_keys=True,separators=(',',':')).encode()
    require(hashlib.sha256(data).hexdigest()==m['identitySha256'],'Manifest payload changed')
    fields=('runId','startedAt','completedAt','identitySha256','source','git','dataset','configuration','runtime',
            'experimentJar','dependencies','status')
    stages=[{k:x[k] for k in ('name','commandSha256','recordedAt')} for x in m['stages']]
    require([x['name'] for x in stages]==['historical-native-controls','canonical-batch','augmenter','rank-score-parity',
            'semantic','capability-report','slot-typing-natural','slot-typing-synthetic','synthetic-figures']
            and r==dict(**{k:m[k] for k in fields},manifestSha256=digest,stages=stages,fullManifestVerified=True),
            'Incomplete supervised stages')
    require(h['edition']=='graph-build' and h['schema']=='acgn-five-stage-edition-v1'
            and h['publicationStatus']=='FIVE_STAGE_VERIFIED' and h['source']==m['git']
            and h['provenance']==m['experimentJar'] and h['protocol']==m['configuration']
            and all(m[k]==h[k] for k in ('runId','runtime','dataset','identitySha256')),'Summary identity')
    plan=read(code/'plan.json')
    baseline=read(code/'baseline.json')
    require(plan['fresh'] and plan['commit']==identity['commit'] and plan['approvedJarSha256']==identity['jarSha256']
            and 'continuation' not in plan and baseline['runId']!=m['runId']
            and all(m[k]==baseline[k] for k in ('dependencies','configuration'))
            and all(m['dataset'][k]==baseline['dataset'][k] for k in ('fileCount','byteCount','sha256'))
            and all(m['startedAt']<=s['recordedAt']<=m['completedAt'] for s in m['stages']), 'Different cohort or producer')
    schedule=read(e/'ranking-schedule.json')
    require(sha(e/'ranking-schedule.json')==artifacts(m)['ranking-schedule.json']['sha256']
            and schedule['files']==66080 and schedule['sourceSha256']==m['dataset']['sha256']
            and schedule['groups']==(plan['rankingSchedule']['groups'] if schedule['split'] else [sum(plan['rankingSchedule']['groups'],[])])
            and len(schedule['commands'])==len(schedule['groups'])
            and all(cmd[1]=='-Xmx'+(plan['rankingSchedule']['partitionHeap'] if schedule['split'] else '12g')
                    and cmd[-4:]==['--threads','16','--reward-pool','100'] for cmd in schedule['commands']), 'Wrong ranking execution')
    require(plan['natural']['augmenterHeap']=='12g' and plan['resourceGuard']['serviceMemoryMaxGiB']==16
            and 'rank-schedule.py java -Xmx12g ' in m['stages'][2]['command']
            and m['stages'][1]['command'].startswith('java -Xmx6g ')
            and sha(e/'planned-commands.txt')==m['commands']['sha256']
            and (e/'planned-commands.txt').read_text().splitlines()[:3]==[x['command'] for x in m['stages'][:3]],
            'Wrong heap or commands for fresh run')
    derived={k:v for k,v in hashes.items() if not k.startswith(('independent/','reproduction/')) and k!='verify_headline.py'}
    require(derived==signoff['derived'],'Changed compact derivatives')
    require(signoff['evidence']=={k:hashes['independent/'+k] for k in ('natural.json','ranking.json','grid.json')},
            'Changed independent audit')
    frozen=read(code/'freeze.json')
    require(completion['freezeSha256']==sha(code/'freeze.json') and frozen['commit']==identity['commit']
            and frozen['approvedJarSha256']==identity['jarSha256'],'Changed launch freeze')
    cohort=read(code/'cohort.json')
    require(all(cohort[k]==m['dataset'][k] for k in ('sha256','byteCount','fileCount')) and cohort['commit']==identity['commit']
            and cohort['tree']==frozen['datasetTree'],'Changed cohort')
    pins=read(code/'plan.json')['versionPins']['candidate']
    require(read(e/'verified-versions.json')==dict(diagnosticHeaders=2,armManifests=16,**pins),'Invalid producer versions')
    for name,digest in frozen['controlHashes'].items():
        require(hashes['reproduction/'+name.removeprefix('preflight/')]==digest,'Invalid frozen control '+name)
    for name,digest in read(code/'independent-checks.json').items():
        require(hashes['reproduction/'+name]==digest,'Audit code changed '+name)
    for name,digest in read(code/'driver-hashes.json').items():
        loc='verify_headline.py' if name=='export/verify_headline.py' else 'reproduction/'+name.removeprefix('export/').removeprefix('preflight/').removeprefix('verification/')
        require(hashes[loc]==digest,'Changed control '+name)

def binding(e,m,hashes):
    manifest=artifacts(m)
    require(m['experimentJar']['sha256']==manifest['build/acgn-experiments.jar']['sha256'],'JAR identity')
    direct={
        'ranking-score-parity.json':'ranking-score-parity/rank-score-parity.json',
        'inputs/references.jsonl.gz':'ranking-score-parity/references.jsonl.gz',
        'ranking-scores.jsonl.gz':'ranking-score-parity/ranking-scores.jsonl.gz',
        'ast-identical-cross-file.csv':'alloy4fun-augmented/ast_identical_cross_file_comparisons.csv',
        'historical-native-controls.json':'historical-native-controls/receipt.json',
        'historical-native-controls.jsonl':'historical-native-controls/verified-controls.jsonl',
        'natural-seven-arm.json':'egraph_ablation/comparison.json',
        'capability-seven-arm.json':'capability_benchmark/arms/comparison.json',
        'capability.json':'capability_benchmark/results.json',
        'bounded-capability-checks.json':'capability_benchmark/soundness.json',
        'natural-slot-typing.json':'slot-typing-natural/comparison.json',
        'canonical-run.md':'distance_results/diagnostic-operations-summary.md',
        'augmenter-run.md':'alloy4fun-augmented/summary.md',
        'seven-arm-run.md':'egraph_ablation/summary.md',
        'capability-run.md':'capability_benchmark/REPORT.md',
        'slot-typing-run.md':'slot-typing-natural/summary.md',
        'synthetic/summary.json':'slot-typing-synthetic/summary.json',
        'synthetic/summary.md':'slot-typing-synthetic/summary.md'}
    for key in ('planned-commands.txt','verified-versions.json','slotted-reference-pools.json','slotted-reference-pairs.csv.gz'):
        direct[key]=key
    for k in hashes:
        if k.startswith('synthetic/plots/'):
            direct[k]='slot-typing-figures/'+k.removeprefix('synthetic/plots/')
    for dst,src in direct.items():require(hashes[dst]==manifest[src]['sha256'],'Unbound source '+src)
    compressed={'correct-pool-forms.jsonl.gz':'alloy4fun-augmented/default_correct_pool_forms.jsonl',
                'correct-pool-counts.json.gz':'alloy4fun-augmented/default_correct_pool_counts.json',
                'bounded-natural-checks.json.gz':'egraph_ablation/semantic_soundness.json',
                'ast-identical-predicate-pairs.csv.gz':'alloy4fun-augmented/ast_identical_predicate_pairs.csv'}
    for name in ('manifest.json','validation.json','trials.jsonl'):
        compressed['synthetic/'+name+'.gz']='slot-typing-synthetic/'+name
    for dst,src in compressed.items():
        require(expanded_sha(e/dst)==manifest[src]['sha256'],'Changed compressed source '+src)
    require(sorted(r['relativePath'] for r in rows(e/'ast-identical-predicate-pairs.csv.gz'))==
            (e/'ast-identical-paths.txt').read_text().splitlines(),'Different skipped paths')

def grid(repo,e,h):
    src=repo/'synthetic-data/slot-typing-grid'
    syn=e/'synthetic'
    require(sha(src/'manifest.json')==sha(syn/'source-manifest.json'),'Different synthetic sources')
    with tempfile.TemporaryDirectory() as tmp:
        root=Path(tmp)
        grid=root/'slot-typing-synthetic'
        grid.mkdir()
        for name in ('manifest.json','trials.jsonl','validation.json'):
            with gzip.open(syn/(name+'.gz'),'rb') as f,(grid/name).open('wb') as out:
                shutil.copyfileobj(f,out)
        shutil.copyfile(syn/'summary.json',grid/'summary.json')
        shutil.copytree(syn/'plots',root/'slot-typing-figures')
        summary=summarize_grid(grid,src)
        surface=read(syn/'plots/surface-data.json')
        require(summary==h['synthetic'] and summary['sourceCommit']==h['source']['commit']
                and surface['runId']==summary['runId'] and all(summary['inputHashes'][k]==v
                for k,v in surface['sourceHashes'].items()),'Synthetic summary or figure binding')
        return audit_grid.run(repo,root,portable=True)

def verify(repo,e):
    hashes=inventory(e)
    h=read(e/'five-stage-headlines.json')
    m=read(e/'run-manifest.json.gz')
    receipt(e,h,m,hashes)
    binding(e,m,hashes)
    require(sha(repo/'docs/predicate-rules/reclassified.csv')==read(e/'reproduction/cohort.json')['reclassifiedSha256'],
            'Reclassification ledger changed')
    for key,compute in [('natural',audit_natural.run),('ranking',audit_ranking.run),('grid',lambda r,e:grid(r,e,h))]:
        actual=compute(repo,e)
        require(actual==read(e/'independent'/(key+'.json')) and actual['status']=='VERIFIED','Different '+key+' audit')
    print(f"Verified {h['measured']:,} paired native checks, {h['correctPools']['pairs']:,} direct pool comparisons, "
          f"{h['nearest']['comparisons']:,} ranked scores and {h['synthetic']['trials']:,} timed observations for "
          f"{m['git']['commit']} (JAR {m['experimentJar']['sha256']}).")

if __name__=='__main__':
    cli=argparse.ArgumentParser(description=__doc__)
    cli.add_argument('--repo',type=Path,default=Path.cwd())
    cli.add_argument('--results',type=Path,default=here)
    args=cli.parse_args()
    verify(args.repo.resolve(),args.results.resolve())
