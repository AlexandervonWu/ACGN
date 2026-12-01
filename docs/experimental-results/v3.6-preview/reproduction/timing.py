"""Bind the released ranking clocks to their source, measured JAR, workloads and complete logs."""
import base64
from datetime import datetime
import gzip
import hashlib
import json
import re

from common import COMMIT, JAR, PINS, check

EDITION = 'v3.6-preview'
LOG = 'supervision-evidence/augmenter.log'
STATUS = 'supervision-evidence/status.json'
SCORES = 'ranking-score-parity/rank-score-parity.json'
SOURCE = 'src/is/fivefivefive/CanDis/Alloy4FunAugmenter.java'
# The same timer source is present at all three independently registered producer commits.
TIMER_SOURCE = 'fd125ce1c08f256756784bab66a8777b2a005dfb29e38d9aba6ca565680f6ac7'
# Hashes of canonical timing metadata from the historical release manifests, their
# inventoried supervisor status/logs and scalar-parity receipts. See producer_anchor.
HISTORICAL = {
    'v3.4':'2d26b05a9a2e639f5b01203c8d985cf1b3a138da9586df6baee382d468577171',
    'v3.5':'ecd139317f1fed75ae046114f4db8ff1e7e1fe3338c36cc66c2f425bd4fac6c5',
}

def digest(raw):
    return hashlib.sha256(raw).hexdigest()

def anchor_sha(value):
    return digest(json.dumps(value,sort_keys=True,separators=(',',':')).encode())

def producer_anchor(edition,manifest,status_bytes,receipt_bytes,log_digest):
    status=json.loads(status_bytes)
    stage,=[r for r in status['stages'] if r['name']=='augmenter']
    recorded,=[r for r in manifest['stages'] if r['name']=='augmenter']
    command_sha=digest(stage['command'].encode())
    check(recorded['commandSha256']==command_sha and recorded['command']==stage['command'],'Augmenter invocation differs')
    return {
        'edition':edition,'producerCommit':manifest['git']['commit'],
        'javaSourceSha256':manifest['source']['sha256'],'experimentJarSha256':manifest['experimentJar']['sha256'],
        'datasetSha256':manifest['dataset']['sha256'],'runId':manifest['runId'],
        'augmenterLogSha256':log_digest,'startedAtUtc':stage['startedAt'],'finishedAtUtc':stage['finishedAt'],
        'commandSha256':command_sha,'scoreReceipt':dict(json.loads(receipt_bytes),sha256=digest(receipt_bytes),relativePath=SCORES),
    }

def sealed_anchor(edition,manifest,status,receipt):
    check(manifest['status']=='complete','Ranking clocks need the final manifest')
    anchors={f['path']:f['sha256'] for f in manifest['artifacts']}
    check(anchors.get(STATUS)==digest(status) and anchors.get(SCORES)==digest(receipt) and LOG in anchors,
          'Full augmenter supervisor status, log or scalar receipt is not registered')
    return producer_anchor(edition,manifest,status,receipt,anchors[LOG])

def evidence_anchor(row):
    keys=('edition','producerCommit','javaSourceSha256','experimentJarSha256','datasetSha256','runId','augmenterLogSha256')
    fields=('startedAtUtc','finishedAtUtc','commandSha256')
    return {**{k:row[k] for k in keys},**{k:row['fullAugmenter'][k] for k in fields},'scoreReceipt':row['rankScoreReceipt']}

def log_line(lines,record,pattern):
    matches=[(i,line,m) for i,line in enumerate(lines,1) if (m:=re.fullmatch(pattern,line))]
    check(len(matches)==1,'Missing/repeated timing log line')
    i,line,m=matches[0]
    check(record=={'lineNumber':i,'text':line},'Published ranking timing line differs from the complete log')
    return m.groups()

def verify_rows(evidence,preview):
    expected={*HISTORICAL,EDITION}
    runs=evidence['runs']
    logs=evidence['completeAugmenterLogs']
    check(evidence['schema']=='acgn-headline-ranking-timing-v1' and evidence['status']=='VERIFIED'
          and evidence['timerSourcePath']==SOURCE,'Wrong ranking timing schema')
    check(len(runs)==len(expected) and {r['edition'] for r in runs}==set(logs)==expected,'Incomplete or duplicate timing editions')
    check(preview['producerCommit']==COMMIT and preview['experimentJarSha256']==JAR
          and preview['javaSourceSha256']==PINS['source_sha256'],'Wrong preview timing producer')
    for row in runs:
        edition=row['edition']
        check(row['status']=='VERIFIED' and row['timerSourceSha256']==TIMER_SOURCE and row['timerBeginLine']==152,'Wrong ranking timer source')
        anchor=evidence_anchor(row)
        if edition==EDITION:
            check(anchor==preview,'Ranking timing differs from preview run identity, log, supervisor interval or scalar receipt')
        else:
            check(anchor_sha(anchor)==HISTORICAL[edition],'Ranking timing differs from sealed historical producer '+edition)
        log=logs[edition]
        check(log['encoding']=='gzip+base64','Unknown embedded timing log encoding')
        raw=gzip.decompress(base64.b64decode(log['data'],validate=True))
        check(len(raw)==log['sizeBytes'] and digest(raw)==log['sha256']==anchor['augmenterLogSha256'],'Complete timing log digest/size differs '+edition)
        lines=raw.decode().splitlines()
        r=row['ranking']
        seconds,=log_line(lines,r['timerLogLine'],r'\[Alloy4FunAugmenter\] Ranking incorrect predicates completed in (\d+\.\d{3}) s')
        workers=log_line(lines,r['workerLogLine'],r'Alloy4FunAugmenter/ranking: processing ([\d,]+) tasks with (\d+) workers and (\d+) canonical builders\.')
        workload=log_line(lines,r['workloadLogLine'],r'\[Alloy4FunAugmenter\] Ranking workload: (\d+) incorrect predicates, (\d+) unique representations, (\d+) logical comparisons, (\d+) potential deduplicated comparisons, (\d+) AST-identical comparisons skipped\.')
        submissions,unique,logical,potential,skipped=map(int,workload)
        worker_args=tuple(int(i.replace(',','')) for i in workers)
        check(worker_args==(r['submissions'],r['workers'],r['canonicalBuilders'])==(42386,16,16),'Wrong ranking worker enrollment '+edition)
        check((submissions,unique,logical,potential,skipped)==(r['submissions'],r['uniqueRepresentations'],r['logicalPairs'],r['potentialDeduplicatedPairs'],r['astIdenticalPairsSkipped']),'Wrong ranking workload '+edition)
        check(r['seconds']==float(seconds) and r['workloadLogLine']['lineNumber']<r['workerLogLine']['lineNumber']<r['timerLogLine']['lineNumber'],'Wrong measured ranking timer '+edition)
        score=anchor['scoreReceipt']
        check(score['status']=='PASS' and score['positiveScoreMismatches']==0 and score['incorrectModels']==submissions and score['referenceScores']==logical-skipped==r['scoredPairs']==1894168,'Ranking scalar cohort differs '+edition)
        wall=row['fullAugmenter']
        elapsed=datetime.fromisoformat(anchor['finishedAtUtc'])-datetime.fromisoformat(anchor['startedAtUtc'])
        micros=(elapsed.days*86400+elapsed.seconds)*1000000+elapsed.microseconds
        check(micros==wall['elapsedMicroseconds'] and micros/1000000==wall['seconds'] and wall['seconds']>r['seconds'],'Wrong full augmenter wall time '+edition)

def verify(bundle,manifest):
    check((bundle/'README.md').is_file() and (bundle/'ranking-timing.json').is_file(),
          'The published release requires its overview and measured ranking clocks')
    status=(bundle/'run'/STATUS).read_bytes()
    receipt=(bundle/'headline/ranking-score-parity.json').read_bytes()
    verify_rows(json.loads((bundle/'ranking-timing.json').read_bytes()),sealed_anchor(EDITION,manifest,status,receipt))
