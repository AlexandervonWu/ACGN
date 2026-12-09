"""Recount per-arm changes, lost zeros and synthetic outcomes from manifest-bound measurements."""
from collections import Counter
import csv
import gzip
import hashlib
import io
import json
from pathlib import Path
from zipfile import ZipFile

ARMS = ('raw-egraph', 'raw-egraph-debruijn', 'java-egglog', 'java-egglog-debruijn',
        'slotted-egraph', 'canonical', 'typed-slotted-port-egraph')
STUDIES = {
    'egraph_ablation': (ARMS, 61598, 'v3.4/ablation-distances.csv.gz'),
    'capability_benchmark': (ARMS, 5500, '2026-11-21-studies/measurements/capability/pair-distances.csv.gz'),
    'slot-typing-natural': (('slotted-egraph','slotted-egraph-typed'), 61598,
                           '2026-11-21-studies/measurements/natural-slot-typing/pair-distances.csv.gz'),
}
KEY = ('relativePath', 'status', 'leftPredicate', 'rightPredicate')
V36 = '8361da8fe97a4efcc0d932bf553b43f8466f7a26'
INTERMEDIATE = '28621cc2863742a7bb260411f938510a2987a97f'
INTERMEDIATE_JAR = '6890804aa626bfe77123ddd914a8f3ff7a368272f63fad1c570b51d97994f7f6'
PROJECTED = '4c472e5b4b7e58bc9a10dcf69fb8d039902598aa'
PROJECTED_JAR = '7ba80c7e05dd831b4ebaed0b6c57d0e3821bbe7f5da273499c996bafd3d04da8'
REPLAY = '26fca8c6ce90f2090c7338e7acf9085431d1396c'
REPLAY_JAR = 'dc5fd5e904dbd22c151b6aab801c42d98e5504e3d65b87ac8686769f9583250b'
FINAL = '91d2e4dc79f6ea82de3e9b5cfaefbff2cf918c1d'
FINAL_JAR = '44a7884de9c91af4f4fa8398f3c15e9b22be49c7ca8c8b772f945efcad9c776a'
PREPATCH = '68d6a5150883fdabf05f294a6e50e5caa96c6800'
PREPATCH_JAR = 'fee6e6754ff4853a3773d9a7d79d68aa5ffe3573abd24176174c86a3eb7111b7'
VERSION_KEYS = ('canonicalPipelineVersion','fastRewriteMetricVersion','quotientMetricVersion','ruleSetVersion')
VERSIONS = {
    'prepatch': ('canonical-alloy-pipeline-v43-rexgen-relations','typed-fast-distance-v50-rexgen-relations',
                 'certified-fast-rewrite-repair-distance-v34-rexgen-relations','canonical-equivalences-v3-explicit-laws'),
    'projected': ('canonical-alloy-pipeline-v45-projected-support','typed-fast-distance-v52-projected-support',
                  'certified-fast-rewrite-repair-distance-v36-projected-support','canonical-equivalences-v4-current-universe'),
    'intermediate': ('canonical-alloy-pipeline-v44-actual-support','typed-fast-distance-v51-actual-support',
                  'certified-fast-rewrite-repair-distance-v35-actual-support','canonical-equivalences-v4-current-universe'),
}

VERSIONS['replay'] = VERSIONS['projected']
VERSIONS['candidate'] = ('canonical-alloy-pipeline-v45-projected-support', 'typed-fast-distance-v53-local-target-block-order',
                         'certified-fast-rewrite-repair-distance-v36-projected-support', 'canonical-equivalences-v4-current-universe')

def check(ok, message):
    if not ok: raise ValueError(message)

def digest(stream):
    h=hashlib.sha256()
    for block in iter(lambda:stream.read(1<<20),b''):h.update(block)
    return h.hexdigest()

def sha(path):
    with path.open('rb') as f:return digest(f)

def json_file(path):
    return json.loads(path.read_bytes())

def json_rows(path):
    with gzip.open(path,'rt') as f:yield from map(json.loads,f)

def packed(row):
    return json.dumps(row,sort_keys=True,separators=(',',':'))

def evidence(path):
    observations = [packed(row) for row in json_rows(path)]
    check(len(observations)==len(set(observations)),f'Duplicated observation in {path}')
    return set(observations)

def member_names():
    for study,(arms,_,_) in STUDIES.items():
        prefix=study+('/arms/' if study=='capability_benchmark' else '/')
        for arm in arms:
            yield study,arm,prefix+arm+'/pairs.csv'

class Measurement:
    def __init__(self,compact,archive,registration,commit):
        self.compact=compact
        self.zip=archive
        self.receipt=json_file(compact/'run-receipt.json')
        with gzip.open(compact/'run-manifest.json.gz','rb') as f:
            check(digest(f)==self.receipt['manifestSha256'],'Unbound run manifest')
            f.seek(0); m=json.load(f)
        self.commit=m['git']['commit']
        self.partial=commit==INTERMEDIATE
        if self.partial:
            finished=['historical-native-controls','canonical-batch','augmenter','rank-score-parity','historical-rank-witnesses',
                      'semantic','capability-report','slot-typing-natural']
            check(self.receipt['status']=='STOPPED' and not self.receipt['fullManifestVerified'] and m['status']=='running' and
                  [t['name'] for t in m['stages']]==finished,'Unexpected partial control state')
            self.outputs={}
            folder={'semantic':'egraph_ablation','slot-typing-natural':'slot-typing-natural','capability-report':'capability_benchmark',
                    'canonical-batch':'distance_results','augmenter':'alloy4fun-augmented'}
            for st in m['stages']:
                if st['name'] in folder:
                    self.outputs.update({folder[st['name']]+'/'+r['path']:r['sha256'] for r in st['outputs']})
            self.outputs['slotted-reference-pairs.csv.gz']=json_file(compact/'slotted-reference-pools.json')['replaySha256']
        else:
            check(self.receipt['fullManifestVerified'] and self.receipt['status']==m['status']=='complete','Incomplete headline')
            self.outputs={f['path']:f['sha256'] for f in m['artifacts']}
        check(self.commit==commit==self.receipt['git']['commit'] and self.receipt['runId']==m['runId'] and
              self.receipt['experimentJar']==m['experimentJar'] and self.receipt['dataset']==m['dataset'],'Foreign five-stage run')
        for name,raw in [('canonical-run.md','distance_results/diagnostic-operations-summary.md'),
                         ('augmenter-run.md','alloy4fun-augmented/summary.md')]:
            check(sha(compact/name)==self.outputs[raw],f'Unbound diagnostic summary {name}')
        self.registration=json_file(registration)
        expected=dict(commit=commit,jarSha256=m['experimentJar']['sha256'],manifestSha256=self.receipt['manifestSha256'],
                      runId=m['runId'],status=('STOPPED_PARTIAL_CONTROL' if self.partial else 'COMPLETE'),exitCode=(1 if self.partial else 0))
        check(all(self.registration[k]==v for k,v in expected.items()),'Unbound producer completion')
        wanted={name for _,_,name in member_names()}|{name.replace('/pairs.csv','/manifest.json') for _,_,name in member_names()}
        check(len(archive.namelist())==len(wanted) and set(archive.namelist())==wanted,'Different arm archive membership')
        for name in wanted:
            with archive.open(name) as stream:check(digest(stream)==self.outputs[name],f'Changed {name}')
        if self.partial:
            check(not (compact/'synthetic').exists() and self.registration['syntheticRows']==self.registration['nativeRankingCensusRows']==0
                  and sha(compact/'stopped.json')==self.registration['stoppedReceiptSha256'],'Invented intermediate synthetic or native results')
        else:
            with gzip.open(compact/'synthetic/trials.jsonl.gz','rb') as f:
                check(digest(f)==self.outputs['slot-typing-synthetic/trials.jsonl'],'Unbound trial outcomes')
        check(sha(compact/'slotted-reference-pairs.csv.gz')==self.outputs['slotted-reference-pairs.csv.gz'],
              'Unbound Slotted reference scores')

    def pairs(self, name):
        rows={}
        with self.zip.open(name) as raw, io.TextIOWrapper(raw,newline='') as stream:
            for r in csv.DictReader(stream):
                key=tuple(r[c] for c in KEY)
                n=int(r['distance'])
                check(key not in rows and n>=0 and r['success']=='true' and r['error']=='' and
                      (n==0)==(r['equivalent']=='true') and (n>0 or key[1]=='CORRECT'),f'Invalid pair {key}')
                rows[key]=n
        return rows

    def verify_versions(self,label,summary):
        pins=dict(zip(VERSION_KEYS,VERSIONS[label]))
        check(summary==dict(pins,diagnosticHeaders=2,armManifests=16),'Unexpected version review')
        for name in ('canonical-run.md','augmenter-run.md'):
            text=(self.compact/name).read_text()
            check(all(pins[k] in text for k in ('canonicalPipelineVersion','quotientMetricVersion')),
                  'Diagnostic summary declares a different producer')
        for _,arm,file in member_names():
            m=json.loads(self.zip.read(file.replace('/pairs.csv','/manifest.json')))
            engine=m['engine']
            check(m['ruleSetVersion']==pins['ruleSetVersion'],'Shared ablation revision')
            if arm=='typed-slotted-port-egraph':
                check(engine['ruleSetId']=='canonical-alloy-signature-v10' and
                      all(engine[k]==pins[k] for k in ('canonicalPipelineVersion','quotientMetricVersion')),
                      'Typed production revision')
            else:check(engine['ruleSetId']==pins['ruleSetVersion'],'Baseline revision')

def transitions(before,after):
    check(before.keys()==after.keys(),'Different paired cohorts')
    stats=Counter(rows=len(before));changed=[]
    for k,x in before.items():
        y=after[k]
        state=('preservedZero' if x==y==0 else 'lostZero' if x==0 else 'gainedZero' if y==0 else 'preservedPaid')
        stats[state]+=1
        if x!=y:stats['changedScores']+=1;changed.append((k,x,y,state))
    return dict(stats),changed

def check_synthetic(old,new,table,reported):
    def read(run):
        rows={}
        for r in json_rows(run.compact/'synthetic/trials.jsonl.gz'):
            key=(r['predicateKey'],r['arm'])
            check(key not in rows and key[0]==r['path']+'#'+r['predicate'] and r['status'] in ('SUCCESS','TIMEOUT'),
                  'Invalid synthetic observation')
            rows[key]=r
        return rows
    a,b=read(old),read(new)
    check(len(a)==1080 and a.keys()==b.keys(),'Different synthetic population')
    counts=Counter();rows=set()
    for key,r in a.items():
        s=b[key]
        selectors=('id','sourceSha256','path','predicate','arm','bindings','types','family')
        check(all(s[k]==r[k] for k in selectors),'Synthetic assignment changed')
        fields=('status','exitCode','runtimeSeconds','totalNanos','representationNanos','representationSha256',
                'adaptNanos','engineNanos','parseNanos','eclasses','enodes','rewriteApplications','iterations',
                'rebuilds','slotMappings')
        item=dict(predicateKey=key[0],**{k:r[k] for k in selectors},
                  before={k:r.get(k) for k in fields},after={k:s.get(k) for k in fields})
        rows.add(packed(item))
        counts['/'.join((key[1],r['status'],s['status']))]+=1
        if r['status']==s['status']=='SUCCESS' and r['representationSha256']!=s['representationSha256']:
            counts[key[1]+'/changedRepresentation']+=1
    check(rows==evidence(table) and dict(counts)==reported,'Incomplete synthetic outcome deltas')

def check_refs(source,target,cat_path,table,label):
    def read(path):
        m={}
        with gzip.open(path,'rt',newline='') as f:
            for r in csv.DictReader(f):
                k=tuple(sorted((int(r['left']),int(r['right']))));n=int(r['distance'])
                check(k not in m and k[0]!=k[1] and n>=0,'Invalid reference pair');m[k]=n
        return m
    refs={r['id']:{k:r[k] for k in ('id','source','operator','sha','group')} for r in json_rows(cat_path)}
    a,b=read(source),read(target)
    check(a.keys()==b.keys() and len(a)==132032 and len(refs)==4496,'Different reference population')
    rows=set();lost=0
    for k,x in a.items():
        l,r=refs[k[0]],refs[k[1]]
        check(l['group']==r['group'],'Different reference pools')
        y=b[k]
        if x==y:continue
        row=dict(comparator=label,study='reference-pools',arm='slotted-egraph',left=l,right=r,before=x,after=y)
        if x==0:row['reviewStatus']='REQUIRES_REVIEW';lost+=1
        rows.add(packed(row))
    check(rows==evidence(table),'Missing or incorrect Slotted reference changes')
    return dict(rows=len(a),lostZeroReview=lost,changedScores=len(rows),beforeSha256=sha(source),
                afterSha256=sha(target),catalogSha256=sha(cat_path))

def verify(bundle,repo):
    """Use each stage manifest as authority for the raw scores and every generated capability source."""
    from contextlib import ExitStack
    results=bundle.parent
    inputs=bundle/'all-arm-review/inputs'
    root=bundle/'all-arm-review'
    baselines=('v36','prepatch','intermediate','projected','replay')
    history=inputs/'history'
    history_pins=json_file(inputs/'registered-history.json')
    check(history_pins['commit']=='9551f35d0f011ef1ac2c6382eaf32574d1322ff8','Wrong historical archive')
    for name in [v[2] for v in STUDIES.values()]+['v3.4/paired-comparisons.jsonl.gz','v3.4/slotted-reference-pairs.csv.gz']:
        check(sha(history/name)==history_pins['sha256']['docs/experimental-results/'+name],'Historical arm evidence drift')
    report=json_file(root/'summary.json')
    files={p.name:sha(p) for p in root.glob('*.gz')}
    check(files==report['fileSha256'],'Different all-arm evidence files')
    compact={'v36':results/'v3.6-preview/headline','prepatch':bundle/'prepatch-headline','intermediate':bundle/'intermediate-headline','candidate':bundle/'headline','projected':bundle/'projected-headline','replay':bundle/'replay-headline'}
    current=json_file(compact['candidate']/'run-receipt.json')
    commits={'v36':V36,'prepatch':PREPATCH,'intermediate':INTERMEDIATE,'projected':PROJECTED,'replay':REPLAY,'candidate':current['git']['commit']}
    check(commits['candidate']==FINAL and FINAL!=REPLAY and current['experimentJar']['sha256']==FINAL_JAR,'Expected the frozen ordered-repair producer')
    with ExitStack() as stack:
        runs={k:Measurement(v,stack.enter_context(ZipFile(inputs/(k+'-arms.zip'))),
                            inputs/(k+('-partial-receipt.json' if k=='intermediate' else '-completion.json')),commits[k]) for k,v in compact.items()}
        verify_stopped_diagnostics(bundle/'intermediate-control/arm-review',runs,repo,history)
        after=runs['candidate']
        check(runs['prepatch'].receipt['experimentJar']['sha256']==PREPATCH_JAR and runs['intermediate'].receipt['experimentJar']['sha256']==INTERMEDIATE_JAR and runs['projected'].receipt['experimentJar']['sha256']==PROJECTED_JAR and
              runs['replay'].receipt['experimentJar']['sha256']==REPLAY_JAR and
              all(run.receipt['dataset']['sha256']==after.receipt['dataset']['sha256'] for run in runs.values()),
              'Historical experiment identity or corpus differs')
        for label in ('prepatch','intermediate','projected','replay'):
            runs[label].verify_versions(label,report['versions'][label])
        after.verify_versions('candidate',report['versions']['candidate'])
        study_keys={study+'/'+arm for study,arm,_ in member_names()}
        check(set(report)==set(baselines)|{'historical','versions','fileSha256'} and
              set(report['historical']['studies'])==study_keys|{'slottedReferences'} and
              all(set(report[label]['studies'])==study_keys for label in baselines),'Unregistered arm summary')
        changes={k:set() for k in baselines};losses={k:set() for k in baselines}
        older_losses=set();source_hashes={}
        def source(study,path):
            if study=='capability_benchmark':return after.outputs[study+'/models/'+path]
            if path not in source_hashes:source_hashes[path]=sha(repo/'classified-data'/path)
            return source_hashes[path]
        def entry(study,arm,key,x,y):
            return dict(study=study,arm=arm,**dict(zip(KEY,key)),before=x,after=y,sourceSha256=source(study,key[0]))
        for study,(arms,extent,prior_name) in STUDIES.items():
            old_path=history/prior_name
            with gzip.open(old_path,'rt',newline='') as stream:
                archived={}
                for row in csv.DictReader(stream):
                    columns=('path','status','left','right') if study=='egraph_ablation' else KEY
                    k=tuple(row[c] for c in columns)
                    check(k not in archived,'Duplicate archived selector')
                    archived[k]=tuple(int(row[arm]) for arm in arms)
            check(len(archived)==extent,'Incorrect archived cohort size')
            for index,arm in enumerate(arms):
                fname=study+('/arms/' if study=='capability_benchmark' else '/')+arm+'/pairs.csv'
                cur=after.pairs(fname);name=study+'/'+arm
                check(cur.keys()==archived.keys(),'Changed corpus selection for '+name)
                old_loss=0
                for key,y in cur.items():
                    if archived[key][index]==0 and y>0:
                        older_losses.add(packed(dict(entry(study,arm,key,0,y),comparator=prior_name,reviewStatus='REQUIRES_REVIEW')))
                        old_loss+=1
                measured=dict(rows=extent,lostZeroReview=old_loss,inputSha256=sha(old_path),observedSha256=after.outputs[fname])
                check(report['historical']['studies'][name]==measured,'Different archived loss counts for '+name)
                for label in changes:
                    run=runs[label]
                    base=run.pairs(fname)
                    stats,delta=transitions(base,cur)
                    check(report[label]['studies'][name]==stats,'Incorrect count for '+name)
                    if study=='capability_benchmark':
                        check(all(run.outputs[study+'/models/'+k[0]]==source(study,k[0]) for k in cur),
                              'Different generated capability source in '+label)
                    for key,x,y,state in delta:
                        row=dict(entry(study,arm,key,x,y),comparator=run.commit,transition=state)
                        changes[label].add(packed(row))
                        if x==0:losses[label].add(packed(dict(row,reviewStatus='REQUIRES_REVIEW')))
        check(older_losses==evidence(root/'archived-lost-zeros.jsonl.gz'),'Archived lost zeros differ')
        refs=after.compact/'inputs/references.jsonl.gz'
        v34=check_refs(history/'v3.4/slotted-reference-pairs.csv.gz',after.compact/'slotted-reference-pairs.csv.gz',refs,
                       root/'v34-slotted-reference-changes.jsonl.gz','v34')
        check(report['historical']['studies']['slottedReferences']==v34 and
              report['historical']['lostZeroReview']==len(older_losses)+v34['lostZeroReview'],'Historical Slotted recount differs')
        for label in changes:
            run=runs[label];reported=report[label]
            check(reported['before']==run.registration and reported['after']==after.registration,'Arm producer receipt differs')
            check(changes[label]==evidence(root/(label+'-arm-changes.jsonl.gz')) and
                  losses[label]==evidence(root/(label+'-lost-zeros.jsonl.gz')),'Missing, extra or incorrect arm changes: '+label)
            slotted=check_refs(run.compact/'slotted-reference-pairs.csv.gz',after.compact/'slotted-reference-pairs.csv.gz',
                               refs,root/(label+'-slotted-reference-changes.jsonl.gz'),label)
            check(slotted==reported['slottedReference'] and reported['lostZeroReview']==len(losses[label])+slotted['lostZeroReview'],
                  'Slotted references differ: '+label)
            table=root/(label+'-synthetic-outcomes.jsonl.gz')
            if run.partial:
                check(not table.exists() and reported['synthetic']=={'status':'NOT_RUN_IN_INTERMEDIATE','comparedRows':0},
                      'Unexpected synthetic comparison with stopped control')
            else:check_synthetic(run,after,table,reported['synthetic'])

def verify_stopped_diagnostics(root,runs,repo,results):
    """Independently recount all available arms and direct production rows of the retired study."""
    stop=runs['intermediate'];report=json_file(root/'summary.json')
    check(report['status']=='DIAGNOSTIC_PARTIAL_MEASUREMENT' and report['stopped']==json_file(stop.compact/'stopped.json')
          and report['commit']==INTERMEDIATE,'Diagnostic incident identity differs')
    cache={}
    def source(study,path):
        if study=='capability_benchmark':return stop.outputs[study+'/models/'+path]
        if path not in cache:cache[path]=sha(repo/'classified-data'/path)
        return cache[path]
    def records_for(a,b,study,arm,authority):
        summary,delta=transitions(a,b);rows=set();losses=set()
        for key,x,y,state in delta:
            r=dict(comparator=authority,study=study,arm=arm,**dict(zip(KEY,key)),before=x,after=y,transition=state,
                   sourceSha256=source(study,key[0]))
            rows.add(packed(r))
            if x==0:losses.add(packed(dict(r,reviewStatus='REQUIRES_REVIEW')))
        return summary,rows,losses
    changes={k:set() for k in ('v36','prepatch')};losses={k:set() for k in changes}
    historical_losses=set()
    for study,(arms,extent,prior_name) in STUDIES.items():
        old_path=results/prior_name
        with gzip.open(old_path,'rt',newline='') as f:
            columns=('path','status','left','right') if study=='egraph_ablation' else KEY
            hist={tuple(r[k] for k in columns):tuple(int(r[a]) for a in arms) for r in csv.DictReader(f)}
        for i,arm in enumerate(arms):
            file=study+('/arms/' if study=='capability_benchmark' else '/')+arm+'/pairs.csv'
            scores=stop.pairs(file);name=study+'/'+arm
            check(len(scores)==extent and scores.keys()==hist.keys(),'Historical intermediate cohort differs')
            count=0
            for key,cost in scores.items():
                if hist[key][i]==0 and cost:
                    count+=1
                    historical_losses.add(packed(dict(study=study,comparator=prior_name,arm=arm,**dict(zip(KEY,key)),before=0,
                                                      after=cost,sourceSha256=source(study,key[0]),reviewStatus='REQUIRES_REVIEW')))
            check(report['historical']['studies'][name]==dict(rows=extent,lostZeroReview=count,inputSha256=sha(old_path),
                  observedSha256=stop.outputs[file]),'Historical loss count differs for intermediate '+name)
            for k in changes:
                stats,x,y=records_for(runs[k].pairs(file),scores,study,arm,runs[k].commit)
                changes[k].update(x);losses[k].update(y)
                check(dict(stats,expected=extent,observedSha256=stop.outputs[file])==report[k][name],'Intermediate arm counts differ')
    check(report['historical']['lostZeroReview']==len(historical_losses) and
          evidence(root/'archived-lost-zeros.jsonl.gz')==historical_losses,'Intermediate archived loss identities differ')
    for k in changes:
        check(changes[k]==evidence(root/(k+'-changes.jsonl.gz')) and losses[k]==evidence(root/(k+'-lost-zeros.jsonl.gz')),
              'Intermediate arm change identities differ')
    def batch(folder):
        return {tuple(r[k] for k in ('path','status','left','right')):r['distance'] for r in json_rows(folder/'paired-comparisons.jsonl.gz')}
    scores=batch(stop.compact)
    check(len(scores)==report['batch']['observed']==61598 and report['batch']['incompleteInputReason'] is None and
          stop.outputs['distance_results/diagnostic-operations-distances.json']==report['batch']['observedSha256'],
          'Incomplete intermediate batch report')
    for k,folder in [('v34',results/'v3.4'),('v36',runs['v36'].compact),('prepatch',runs['prepatch'].compact)]:
        stats,x,y=records_for(batch(folder),scores,'canonical-batch','Fast and Certified',k)
        check(report['batch']['comparators'][k]==dict(stats,baselineSha256=sha(folder/'paired-comparisons.jsonl.gz')) and
              x==evidence(root/(k+'-batch-changes.jsonl.gz')) and y==evidence(root/(k+'-batch-lost-zeros.jsonl.gz')),
              'Intermediate production change identities differ')
