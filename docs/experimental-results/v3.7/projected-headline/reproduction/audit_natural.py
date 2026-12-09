"""Identity-level recount of fresh paired, ablation, capability, slot, structural and scoped cohort outcomes."""
import argparse,csv,gzip,hashlib,json,sys
from collections import Counter,defaultdict
from pathlib import Path
from audit_common import require,sha,write
ARMS=('raw-egraph','raw-egraph-debruijn','java-egglog','java-egglog-debruijn','slotted-egraph','canonical','typed-slotted-port-egraph')
def records(p):
    with (gzip.open(p,'rt') if p.suffix=='.gz' else p.open()) as f:yield from map(json.loads,f)
def table(p):
    with (gzip.open(p,'rt',newline='') if p.suffix=='.gz' else p.open(newline='')) as f:yield from csv.DictReader(f)
def packed(v):return json.dumps(v,separators=(',',':'),sort_keys=True)
def indexed(xs,key):
    result={}
    for x in xs:
        k=key(x);require(k not in result,'Duplicate endpoint '+str(k));result[k]=x
    return result
def arm_compare(root,old,arms,short,dataset):
    names=('path','status','left','right') if short else ('relativePath','status','leftPredicate','rightPredicate')
    key=lambda r:tuple(r[k] for k in names)
    baseline=indexed(table(old),key);totals={}
    for arm in arms:
        seen=set();z=Counter();delta=Counter();losses=[]
        for r in table(root/arm/'pairs.csv'):
            k=tuple(r[c] for c in ('relativePath','status','leftPredicate','rightPredicate'))
            require(k not in seen and k in baseline and r['success']=='true' and r['error']=='','Invalid '+str(k));seen.add(k)
            value=int(r['distance']);expected=int(baseline[k][arm]);require(value>=0 and (r['equivalent']=='true')==(value==0),'Invalid scalar '+str(k))
            if value==0:z[r['status']]+=1
            if value!=expected:
                delta['changed']+=1;delta['lostZeros']+=expected==0;delta['gainedZeros']+=value==0
                if expected==0:
                    losses.append(dict(path=k[0],status=k[1],leftPredicate=k[2],rightPredicate=k[3],
                        arm=arm,before=expected,after=value,baseline=old.name,
                        sourceSha256=sha(dataset/k[0]),reviewStatus='REQUIRES_REVIEW'))
        require(seen==set(baseline),'Missing pair for '+arm)
        require(not any(n for k,n in z.items() if k!='CORRECT'),'Incorrect zero in '+arm)
        if arm in ('canonical','typed-slotted-port-egraph'):
            require(not losses,'Historical production zero lost for '+arm+': '+str(losses))
        totals[arm]=dict(pairs=len(seen),correctZeros=z['CORRECT'],changedScalars=delta['changed'],gainedZeros=delta['gainedZeros'],lostZeros=delta['lostZeros'],lostZeroReview=losses)
    return totals
def run(repo,art):
    sys.path.insert(0,str(repo/'scripts'));from verify_historical_pair_coverage import batch_rows
    a=repo/'docs/experimental-results';h=a/'v3.4';older=a/'2026-11-21-studies/measurements';aug=art/'alloy4fun-augmented'
    m=json.loads((art/'run-manifest.json').read_bytes());hist=indexed(records(h/'paired-comparisons.jsonl.gz'),lambda r:r['path']);matrix=Counter();seen=set();rewards=Counter();paid_changes=[];changed_commands=[];changed_ref_pairs=[]
    for r in batch_rows(art/'distance_results/diagnostic-operations-distances.json'):
        path=r['relativePath'];old=hist[path];require(path not in seen,'Duplicate batch '+path);seen.add(path)
        require(r.get('success') is True and r.get('nativeOperationStatus')=='MATCHED' and r.get('nativeOperationReason')=='CHECKED_NATIVE_ACTIONS_EQUAL','Native replay not checked '+path)
        require((r['leftPredicate'],r['rightPredicate'],r['statusFolder'],r['rawAstTreeDistance'])==(old['left'],old['right'],old['status'],old['rawAstDistance']) and r['distance']==r['legacyCanonicalDistance'],'Paired source/score regression '+path)
        if r['distance']!=old['distance']:
            require(old['distance']>0 and (r['distance']>0 or r['statusFolder']=='CORRECT'),'Lost or incorrect paired zero '+path)
            paid_changes.append(dict(path=path,previous=old['distance'],current=r['distance']))
        if r['commandComparisons']!=old['decisions']:
            changed_commands.append(path)
        for decision in r['commandComparisons']:
            if decision['basis']=='FIXED_COMMAND_RULE':
                require(decision['native']=='UNSAT' and decision['rules'] and r['statusFolder']=='CORRECT','Unverified fixed-command match '+path)
        require(r.get('rewardError') is None and all(type(r.get(v)) in (float,int) for v in ('candidateReward','groundTruthReward','rewardGap')),'Missing paired reward '+path)
        matrix[r['statusFolder']]+=1;rewards[r['rewardPoolSize']]+=1
    require(seen==set(hist) and len(seen)==61598,'Missing paired sources')
    seven=arm_compare(art/'egraph_ablation',h/'ablation-distances.csv.gz',ARMS,True,repo/'classified-data')
    slots=arm_compare(art/'slot-typing-natural',older/'natural-slot-typing/pair-distances.csv.gz',('slotted-egraph','slotted-egraph-typed'),False,repo/'classified-data')
    capability=arm_compare(art/'capability_benchmark/arms',older/'capability/pair-distances.csv.gz',ARMS,False,art/'capability_benchmark/models')
    # Compare fresh decisions by true file/selector and full fixed-command obligation, independent of generation order.
    catalog=list(records(a/'2026-11-25/references.jsonl.gz'))
    refs={(*r['group'],r['source'],r['operator']):r['id'] for r in catalog};pools=defaultdict(set)
    for r in catalog:pools[tuple(r['group'])].add(r['id'])
    def pairkey(row):
        g=(row['questionSet'],row['invariantId']);ids=[]
        for s in ('left','right'):
            alias=row[s];inv=g[1]
            op=inv+'c' if alias==inv+'_oracle' else inv if alias.startswith(inv+'_correct_') and alias.removeprefix(inv+'_correct_').isdigit() else None
            ids.append(refs[(*g,row[s+'Source'],op)])
        require(ids[0]!=ids[1],'Repeated reference selector');return tuple(sorted(ids))
    def salient(r):return packed({k:v for k,v in r.items() if k not in ('left','right','leftSource','rightSource')})
    prior={};fresh={};scoped={};oldslotted={}
    for row in records(h/'correct-pool-pairs.jsonl.gz'):
        k=pairkey(row);require(k not in prior,'Duplicate archived ref pair');prior[k]=salient(row)
    for row in records(aug/'default_correct_pool_equivalences.jsonl'):
        k=pairkey(row);require(k not in fresh and k in prior,'Foreign or repeated direct structural/fixed outcome '+str(k))
        if salient(row)!=prior[k]:changed_ref_pairs.append(k)
        require(row['equivalent']==(row['structuralZero'] or row['scopeStatus']=='FIXED_COMMAND_RULE'),'Wrong combined judgment')
        fresh[k]=row['structuralZero'];scoped[k]=row['scopeStatus']=='FIXED_COMMAND_RULE'
    require(len(fresh)==len(prior)==132032 and len(refs)==4496 and len(pools)==181,'Incomplete within-pool cohort')
    def slotted_scores(path):
        observations={}
        for row in table(path):
            pair=tuple(sorted((int(row['left']),int(row['right']))))
            value=int(row['distance'])
            require(pair not in observations and value>=0 and pair[0]!=pair[1],'Invalid or duplicate Slotted pair '+str(pair))
            observations[pair]=value
        return observations
    oldslotted=slotted_scores(h/'slotted-reference-pairs.csv.gz')
    slotted=slotted_scores(art/'slotted-reference-pairs.csv.gz')
    require(oldslotted.keys()==slotted.keys()==fresh.keys(),'Slotted reference cohort differs')
    old_zeros={k for k,v in oldslotted.items() if v==0}
    fresh_zeros={k for k,v in slotted.items() if v==0}
    changes=[dict(pair=k,previous=oldslotted[k],current=slotted[k]) for k in sorted(slotted) if oldslotted[k]!=slotted[k]]
    slotted_comparison=dict(previousEdition='v3.4',pairs=len(slotted),changedScores=len(changes),
        preservedZeros=len(old_zeros&fresh_zeros),lostZeros=len(old_zeros-fresh_zeros),gainedZeros=len(fresh_zeros-old_zeros),changes=changes)
    oldzero={k for k,v in slotted.items() if v==0};pure={k for k,v in fresh.items() if v};fixed={k for k,v in scoped.items() if v}
    require(oldzero<pure,'Slotted zero set is not a strict subset')
    pc=json.loads((aug/'default_correct_pool_counts.json').read_bytes());reported={(r['questionSet'],r['invariantId']):r for r in pc['pools']}
    totals=Counter()
    def components(pairset):
        parent=list(range(len(catalog)))
        def find(i):
            while parent[i]!=i:parent[i]=parent[parent[i]];i=parent[i]
            return i
        for l,r in pairset:parent[find(l)]=find(r)
        return find
    find1=components(pure);find2=components(pure|fixed)
    for g,ids in pools.items():
        c1=Counter(find1(i) for i in ids);c2=Counter(find2(i) for i in ids);rec=reported[g]
        require((len(ids),len(c1),len(c2))==(rec['references'],rec['structuralClasses'],rec['commandScopedComponents']),'Wrong component census '+str(g))
        totals['structuralClasses']+=len(c1);totals['fixedCommandComponents']+=len(c2)
        totals['structuralImpliedPairs']+=sum(v*(v-1)//2 for v in c1.values());totals['fixedCommandImpliedPairs']+=sum(v*(v-1)//2 for v in c2.values())
    hist_gate=json.loads((art/'historical-coverage/historical-coverage.json').read_bytes());require(hist_gate['status']=='PASS' and hist_gate['historicalSatControls']==105 and not hist_gate['connectedSatControls'] and not any(x['lost'] for x in hist_gate['metrics'].values()),'Historical ratchet failed')
    solver=json.loads((art/'historical-native-controls/receipt.json').read_bytes());solverraw=art/'historical-native-controls/verified-controls.jsonl'
    require(solver['jarSha256']==m['experimentJar']['sha256'] and solver['controlsSha256']==sha(solverraw) and Counter(r['native'] for r in records(solverraw))==solver['matched']=={'SAT':105,'UNSAT':1234},'Wrong archived command gate')
    raw=art/'historical-rank-witnesses/native-replays.jsonl';receipt=json.loads((art/'historical-rank-witnesses/paid-rank-witnesses.json').read_bytes())
    require(receipt['status']=='PASS' and receipt['runId']==m['runId'] and receipt['jarSha256']==m['experimentJar']['sha256'] and receipt['replaysSha256']==sha(raw),'Wrong paid directions')
    required={(r['submission'],r['predicate'],r['reference'],r['referencePredicate']) for r in records(repo/'docs/historical-pair-coverage/paid-ranking-witnesses.jsonl')};direction=set()
    for row in records(raw):
        k=tuple(row[t] for t in ('submission','predicate','reference','referencePredicate'));d=row['direction'];require(k in required and d in {'forward','reverse'} and (k,d) not in direction,'Foreign or repeated direction')
        require(row['status']=='MATCHED' and row['reason']=='CHECKED_NATIVE_ACTIONS_EQUAL' and row['fastDistance']==row['certifiedDistance']==row['expected'] and all(row.get(v) is True for v in ('endpointCorrespondenceChecked','sourceCertificatesChecked','fixedChoiceReplaysChecked','passed')),'Incorrect native direction');direction.add((k,d))
    require(len(direction)==2*len(required)==938,'Incomplete permanent paid floor')
    return dict(status='VERIFIED',slottedReferenceScoreComparison=slotted_comparison,sourceRunId=m['runId'],commit=m['git']['commit'],jarSha256=m['experimentJar']['sha256'],pairedNativeMatched=len(seen),historicalPairedScoreChanges=paid_changes,changedPairedCommandRows=changed_commands,changedReferenceRows=changed_ref_pairs,pairedByStatus=dict(matrix),preparedRewardPoolSizes=dict(rewards),ablation=seven,naturalSlottedTyping=slots,capability=capability,refPairs=len(fresh),refs=len(refs),naturalQuestionPools=len(pools),slottedRefZeros=len(oldzero),structuralRefZeros=len(pure),referenceGainsOverSlotted=len(pure-oldzero),fixedCommandDirect=len(fixed),fixedCommandDirectOnly=len(fixed-pure),**totals,semanticControlOutcomes=solver['matched'],historicalPaidDirections=len(direction),historicalGateSha256=sha(art/'historical-coverage/historical-coverage.json'))
if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('repo',type=Path);p.add_argument('artifacts',type=Path);p.add_argument('output',type=Path);a=p.parse_args();write(a.output,run(a.repo.resolve(),a.artifacts.resolve()))
