"""Compare compact student, reference and ablation ledgers by source path and selected predicate."""
import argparse
import csv
import gzip
import hashlib
import json
from collections import Counter
from pathlib import Path


def rows(path, csv_file=False):
    with gzip.open(path,'rt',newline='') as stream:
        yield from (csv.DictReader(stream) if csv_file else map(json.loads,stream))

def sha(path):
    with path.open('rb') as stream:
        digest=hashlib.sha256()
        for block in iter(lambda:stream.read(2**20), b''):
            digest.update(block)
        return digest.hexdigest()

def key_pair(r):
    return r['path'],r['left'],r['right'],r['status']

def score_pair(r):
    return {k:r[k] for k in ('distance','rawAstDistance','decisions')}

def key_reference(r):
    inv=r['invariantId']
    def endpoint(side):
        label=r[side]
        if label==inv+'_oracle':
            predicate=inv+'c'
        elif label.startswith(inv+'_correct_') and label[len(inv+'_correct_'):].isdigit():
            predicate=inv
        else:
            raise ValueError('Unknown selected reference '+label)
        return (r[side+'Source'],predicate)
    return (r['questionSet'],inv,*sorted((endpoint('left'),endpoint('right'))))

def score_reference(r):
    return {k:v for k,v in r.items() if k not in ('questionSet','invariantId','left','right','leftSource','rightSource')}

def score_arm(r):
    return {k:int(v) for k,v in r.items() if k not in ('path','left','right','status')}

def compare(prior,fresh,output):
    output.mkdir()
    stats={}
    pairs=(('students','paired-comparisons.jsonl.gz',key_pair,score_pair,False),('ablation','ablation-distances.csv.gz',key_pair,score_arm,True),('references','correct-pool-pairs.jsonl.gz',key_reference,score_reference,False))
    for label,filename,key,measure,tabular in pairs:
        base,actual=prior/filename,fresh/filename
        stored={}
        for row in rows(base,tabular):
            identity=key(row)
            if identity in stored:raise ValueError('Duplicate historical '+str(identity))
            stored[identity]=measure(row)
        expected=len(stored)
        counts=Counter()
        details=output/(label+'-changes.jsonl.gz')
        with gzip.GzipFile(filename='',fileobj=details.open('xb'),mode='wb',mtime=0) as stream:
            for row in rows(actual,tabular):
                identity=key(row)
                before=stored.pop(identity)
                after=measure(row)
                if before.keys()!=after.keys():raise ValueError('Schema mismatch '+str(identity))
                delta={name:[before[name],after[name]] for name in after if before[name]!=after[name]}
                if delta:
                    counts['changedPairs']+=1
                    counts.update('changed_'+k for k in delta)
                    stream.write((json.dumps(dict(pair=identity,changes=delta),separators=(',',':'))+'\n').encode())
        if stored:raise ValueError('Missing endpoints in '+label)
        stats[label]=dict(compared=expected,changedPairs=counts['changedPairs'],changedByField={k[8:]:n for k,n in counts.items() if k.startswith('changed_')},beforeSha256=sha(base),afterSha256=sha(actual),changesSha256=sha(details))
    (output/'summary.json').write_text(json.dumps(stats,indent=2,sort_keys=True)+'\n')
    return stats

if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    for flag in ('prior','fresh','output'):parser.add_argument('--'+flag,type=Path,required=True)
    args=parser.parse_args();compare(args.prior,args.fresh,args.output)
