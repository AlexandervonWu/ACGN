"""Recount the 954 supplemental directions against authentic, enrollment-bound v48 observations."""
import csv
import gzip
import hashlib
import json
from common import HERE, check, read, rows, sha

# Original raw v48 rigid capture and that cohort's separately registered sorted-program commitment.
RIGID_ROWS='356f45d7d6a8a55758710d353b43b1914d6e84bc9cafe5bc6382dcf82a84b41d'
RIGID_PROGRAMS='15e5c0795cb5c7a2c2057d1578b22fd8657549210d4de51f312c07b2e556112d'
OFFGRID='99f44bc58e73e19dce71d29673bb57a10050a02f40609adb0231d90cc781362b'
GRAPHS='6abf44fd68c71f08fbedb6162417f85df41dfff5168f2870f220e27983ab4c3a'

def history(supplement,checker):
    archive=HERE/'supplement-v48'
    graph=supplement/'reproduction'
    check(sha(graph/'inventory.json')==GRAPHS,'Unregistered supplemental v48 graph cohorts')
    result={}
    # These endpoints and job lists were captured with v48, before the preview fix.
    for name,sources,jobs in [
        ('rigid','d36b0d7e2f615f307a33281311b3088405ba2dc6eb90d5fe6eca7df3b6d7c87e',
         'ae068a3e01fc5003c128ed857fe95f9fcc814f12a597acf9a346069609cec024'),
        ('offgrid','b766cdab08f3bfee48a216f22bc23c0141a85530bc4d1bf04dbaa4d9fd8e24ff',
         '29c11eee3695b2cd60a30ef18cd9dacf7ccb8252663cc739c09d372b32b0e0e3'),
    ]:
        check(sha(supplement/name/'endpoints.json')==sources and sha(supplement/name/'pairs.tsv')==jobs,
              'Original v48 source enrollment differs: '+name)
    for name,enroll in read(graph/'inventory.json').items():
        d=graph/name
        check(sha(d/'v48.jsonl')==enroll['prior'] and sha(d/'endpoints.json')==enroll['endpoints']
              and sha(d/'pairs.tsv')==enroll['pairs'],'Historical graph enrollment or programs changed: '+name)
        native=supplement/'holdouts'/name
        check(sha(native/'endpoints.json')==enroll['endpoints'] and sha(native/'pairs.tsv')==enroll['pairs'],'Current graph enrollment differs: '+name)
        old={tuple(r['pair']):r for r in rows(d/'v48.jsonl')}
        check(len(old)==enroll['directions'],'Duplicate or missing historical graph direction: '+name)
        result[name]=old
    off=archive/'co-scope-stress-v48.tsv'
    check(sha(off)==OFFGRID,'Historical off-grid enrollment changed')
    old={}
    with off.open() as stream:
        for r in csv.DictReader(stream,delimiter='\t'):
            k=r['source'],r['target']
            check(k not in old,'Duplicate historical off-grid pair')
            old[k]={'status':r['v48_status'],'fast':list(map(int,r['v48_fast'].split(','))),
                    'certified':list(map(int,r['v48_certified'].split(','))),'programSha256':r['v48_program_sha256']}
    result['offgrid']=old
    raw=gzip.decompress((archive/'rigid-rows.jsonl.gz').read_bytes())
    check(hashlib.sha256(raw).hexdigest()==RIGID_ROWS,'Original v48 rigid capture changed')
    old={}
    for r in map(json.loads,raw.splitlines()):
        k=r['a'],r['b']
        check(k not in old and r['version'].startswith('typed-fast-distance-v48-'),'Wrong rigid baseline')
        saved={v:r[v] for v in ('status','fast','certified')}
        if r['status']=='MATCHED':
            checker.validate_row(r,None)
            saved['programSha256']=hashlib.sha256(checker.native_program(k,r)).hexdigest()
        old[k]=saved
    result['rigid']=old
    return result

def compare(row,old,program):
    kept=old['status']=='MATCHED'
    if kept:
        check(old['fast']==row['fast'] and old['certified']==row['certified']
              and hashlib.sha256(program).hexdigest()==old['programSha256'],'Prior supplemental score or ordered program changed: '+str((row['a'],row['b'])))
    return int(kept),int(old['fast']!=old['certified'])
