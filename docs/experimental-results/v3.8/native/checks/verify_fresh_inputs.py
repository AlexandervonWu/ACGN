"""Reconstruct both measured arms, all current directed assignments and all native selectors."""
from collections import defaultdict
from array import array
from pathlib import Path
import csv,hashlib,json
from verify_inputs import check, sha, jsonfile, tsv, jrows
from verify_compact import source_hashes
from registry import select

def batch_rows(path, section):
    with path.open() as stream:
        for line in stream:
            if line.strip()==f'"{section}": [':break
        else:raise ValueError(f'Missing {section} array in {path}')
        for line in stream:
            if line.strip() in (']','],'):return
            check(line.strip()=='{',f'Unexpected result in {path}: {line[:80]}')
            fields=[line]
            for field in stream:
                fields.append(field)
                if field.startswith('    }'):break
            yield json.loads(''.join(fields).strip().rstrip(','))
        raise ValueError(f'Unterminated result array in {path}')

def verify_fresh(workspace):
    _,pin,identity=select(workspace/'runner-identity.json')
    cohort=workspace/'cohort'
    manifest=jsonfile(cohort/'manifest.json')
    binding=jsonfile(workspace/'fresh/score-binding.json')
    check(sha(cohort/'manifest.json')==pin['cohort'] and sha(cohort/'fresh-ranking-scores.jsonl.gz')==pin['freshScoresSha256']==manifest['publishedScoreSha256'], 'Measured ranking inputs changed')
    check(sha(cohort/'score-binding.json')==pin['scoreBindingSha256']==sha(workspace/'fresh/score-binding.json'), 'Binding differs from registered authority')
    for name,digest in manifest['supportingFiles'].items():check(sha(cohort/name)==digest,'Changed catalog '+name)
    sources=source_hashes(workspace/'original-inputs',manifest['dataset'])
    models={};negative=set()
    for row in tsv(cohort/'source-catalog.tsv'):
        p=row['source']
        check(p not in models and row['sourceSha256']==sources[p],'Unbound or repeated model '+p)
        models[p]=(row['studentPredicate'],row['oraclePredicate'])
        check((row['status']=='CORRECT')==(p.split('/')[1]=='correct'),'Wrong classification '+p)
        if row['status']!='CORRECT':negative.add(p)
    check(len(models)==manifest['selectedSourceFiles']==61598 and len(negative)==manifest['submissions']==42820,'Wrong current enrollment')
    raw=workspace.resolve().parents[1]/'headline/run/artifacts/alloy4fun-augmented/index.json'
    check(sha(raw)==pin['rawAugmenterSha256'],'Augmenter checksum changed since registration')
    catalog=iter(tsv(cohort/'reference-catalog.tsv'))
    refs={};pools=defaultdict(set);aliases={}
    for obj in batch_rows(raw,'questions'):
        q=(obj['questionSet'],obj['invariantId'])
        check(q not in pools,'Duplicate pool')
        for r in obj['references']:
            row=next(catalog);i=len(refs);p=r['source'];name=r['name'];kind=r['kind'];oracle=kind=='oracle'
            check(oracle or kind=='correct-student' and p not in negative,'Wrong reference type')
            pred=models[p][int(oracle)]
            check((str(i),*q,name,kind,p,pred,sources[p])==tuple(row[k] for k in ('referenceId','questionSet','invariantId','name','kind','source','predicate','sourceSha256')),'Different selector in current catalog')
            check(q==(p.split('/')[0],models[p][0]) and (q,name) not in aliases,'Reference outside current pool')
            aliases[q,name]=i;refs[i]=(p,pred,sources[p]);pools[q].add(i)
    check(next(catalog,None) is None and len(pools)==manifest['pools']==181 and len(refs)==manifest['references'],'Incomplete current catalog')
    skip=defaultdict(set);excluded=[]
    with raw.with_name('ast_identical_cross_file_comparisons.csv').open(newline='') as f:
        for row in csv.DictReader(f):
            p=row['incorrectPath'];q=(row['questionSet'],row['invariantId']);i=aliases[q,row['referenceName']]
            check(i not in skip[p] and refs[i][0]==row['referenceSource'] and p in negative and q==(p.split('/')[0],models[p][0]),'Incorrect suppression '+p)
            skip[p].add(i);excluded.append((p,i))
    check(len(excluded)==manifest['astIdenticalExclusions'] and sorted(excluded)==[(x['source'],x['referenceId']) for x in jsonfile(cohort/'ast-identical-exclusions.json')],'Wrong exclusion list')
    scores={}
    for p,ids,fast,certified in jrows(cohort/'fresh-ranking-scores.jsonl.gz'):
        q=p.split('/')[0],models[p][0]
        check(p not in scores and p in negative and ids==sorted(pools[q]-skip[p]) and len(ids)==len(fast)>0 and fast==certified and all(type(x) is int and x>0 for x in fast+certified),'Incomplete, zero or disagreeing current ranking '+p)
        scores[p]=(array('I',ids),array('I',fast))
    check(scores.keys()==negative,'Wrong measured submission population')
    seen=set()
    for obj in batch_rows(raw,'incorrectNearest'):
        p=obj['relativePath'];q=(obj['questionSet'],obj['invariantId'])
        check(p in scores and p not in seen and models[p]==(obj['leftPredicate'],obj['rightPredicate']) and q==(p.split('/')[0],models[p][0]),'Missing, repeated or misassigned submission in current ranking')
        seen.add(p);expected=dict(zip(*scores[p],strict=True))
        for axis in ('legacyCanonicalRanking','canonicalRanking'):
            other={}
            for leaf in obj[axis]:
                i=aliases[q,leaf['referenceName']];value=leaf['distance']
                check(i not in other and refs[i][0]==leaf['referenceSource'] and type(value) is int,'Invalid measured reference selector')
                other[i]=value
            check(other==expected,'Ranking leaf score or identity differs from measured '+axis+' for '+p)
    check(seen==negative,'Missing measured submission')
    combined=hashlib.sha256();total=0
    for shard in manifest['shards']:
        digest=hashlib.sha256();count=summed=largest=submissions=0
        with (cohort/shard['path']).open('rb') as stream:
            while line:=stream.readline():
                p=line.split(b'\t')[1].decode()
                check(p in scores and list((p.split('/')[0],models[p][0]))==shard['pool'],'Unexpected source or job pool')
                submissions+=1
                for j,(i,n) in enumerate(zip(*scores.pop(p),strict=True)):
                    if j:line=stream.readline()
                    check(line==('\t'.join(('paid',p,models[p][0],sources[p],*refs[i],str(n)))+'\n').encode(),'Native selector, source or expected score differs from both-arm results')
                    digest.update(line);combined.update(line);count+=1;summed+=n;largest=max(largest,n)
        check((count,submissions,summed,largest,digest.hexdigest())==(shard['rows'],shard['submissions'],shard['expectedScoreSum'],shard['expectedScoreMax'],shard['sha256']),'Shard identity differs')
        total+=count
    check(not scores and total==manifest['rows']==binding['rows'] and combined.hexdigest()==manifest['combinedInputsSha256']==pin['combined'],'Job ledger does not cover all measured comparisons')
    check(binding['bothArmNumericDisagreements']==binding['zeroScoreRows']==0,'Fresh scalar disagreements')
    return dict(status='VERIFIED',rows=total,submissions=len(seen),references=len(refs),rawAugmenterSha256=pin['rawAugmenterSha256'],freshScalarDisagreements=0,zeroScoreRows=0,manifestSha256=pin['cohort'],combinedInputsSha256=pin['combined'],checkerSha256=sha(Path(__file__)))
