"""Regenerate one or all ranking diagnostics with the selected measured binaries."""
import argparse
import csv
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
NORMAL = 'src/is/fivefivefive/CanDis/core/NormalForm.java'

def sha(p):
    digest = hashlib.sha256()
    with p.open('rb') as f:
        for block in iter(lambda:f.read(2**20),b''): digest.update(block)
    return digest.hexdigest()

def check(condition, detail):
    if not condition: raise ValueError(detail)

def run(args):
    source = json.loads((ROOT/'inputs/provenance.json').read_bytes())
    producer = {'prior-v45':'priorV45','v34':'v34'}.get(args.arm,'v35')
    identity = source['sourceCommits'][producer]
    jar, libs, dest = (p.resolve() for p in (args.jar,args.libs,args.output))
    check(sha(jar)==identity['jarSha256'],'JAR does not match '+identity['commit'])
    required={Path(r['path']).name:r['sha256'] for r in json.loads((ROOT/'inputs/libraries.json').read_bytes())}
    check({f.name:sha(f) for f in libs.glob('*.jar')}==required,'Dependency JAR hashes differ')
    dest.mkdir()
    driver=ROOT/'reproduction/ChangedRankTraces.java'
    check(sha(driver)==source['driverSha256'],'Diagnostic source differs')
    classpath=[str(jar),str(libs/'*')]
    if args.arm in ('cardinality-control','owner-probe'):
        check(args.repo is not None,'Use --repo for the exact source of the overlay')
        relative='NormalForm.java'
        src=dest/relative
        src.write_bytes(subprocess.check_output(['git','-C',args.repo,'show',identity['commit']+':'+NORMAL]))
        check(sha(src)==source['normalFormSha256'],'Wrong frozen NormalForm.java')
        patch=ROOT/'reproduction'/('cardinality-control.patch' if args.arm=='cardinality-control' else 'owner-probe.patch')
        subprocess.run(['patch','--batch','--fuzz=0',relative,str(patch)],cwd=dest,check=True)
        key='cardinalityOverlaySha256' if args.arm=='cardinality-control' else 'ownerProbeSha256'
        check(sha(src)==source[key],'Overlay source differs')
        overlay=dest/'overlay-classes'; overlay.mkdir()
        subprocess.run(['javac','--release','17','-proc:none','-sourcepath','','-encoding','UTF-8',
                        '-cp',os.pathsep.join(classpath),'-d',overlay,src],check=True)
        classpath.insert(0,str(overlay))
    classes=dest/'driver-classes';classes.mkdir()
    subprocess.run(['javac','--release','17','-proc:none','-sourcepath','','-encoding','UTF-8','-cp',
                    os.pathsep.join(classpath),'-d',classes,driver],check=True)
    selected=ROOT/('owner/pair.tsv' if args.arm=='owner-probe' else 'pairs.tsv')
    if args.first:
        first=dest/'first.tsv'
        first.write_text(selected.read_text().splitlines(keepends=True)[0])
        selected=first
    capture=dest/'traces.jsonl.gz'
    column = 7 if args.arm in ('v34','cardinality-control') else 8
    log=dest/'run.log'
    with log.open('w') as stream:
        subprocess.run(['java','-XX:ActiveProcessorCount=1','-Xmx420m','-cp',os.pathsep.join([str(classes),*classpath]),
                        'is.fivefivefive.CanDis.ChangedRankTraces',args.dataset or ROOT/'models',selected,capture,str(column)],
                       stdout=stream,stderr=subprocess.STDOUT,check=True)
    if args.arm=='owner-probe':
        lines=lambda p:[l for l in p.read_text().splitlines() if l.startswith('BIND-')]
        check(lines(log)==lines(ROOT/'owner/owner.log'),'Source-ownership checks changed')
    subprocess.run([sys.executable,'-B',ROOT/'verify.py','--replayed',args.arm,capture],check=True)
    print('Verified capture at',capture)

if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('arm',choices=('v34','v35','prior-v45','cardinality-control','owner-probe'))
    for name in ('jar','libs','output'):parser.add_argument('--'+name,type=Path,required=True)
    parser.add_argument('--repo',type=Path,help='Git checkout containing the measured v3.5 revision for overlays')
    parser.add_argument('--dataset',type=Path,help='Original classified-data directory, defaults to the bundled models')
    parser.add_argument('--first',action='store_true',help='Reproduce the representative first comparison only')
    run(parser.parse_args())
