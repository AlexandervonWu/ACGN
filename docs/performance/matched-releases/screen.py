"""Run matched constructed Slotted or warm grid checks beside bench.py."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys

import bench

def prepare(folder, plan):
    folder.mkdir()
    bench.oom = bench.sample()['oom']
    bench.mount()
    dependencies = bench.load(bench.study/'headline/reproduction/dependencies.json')
    libs = [bench.repo/item['path'] for item in dependencies]
    for path, record in zip(libs, dependencies, strict=True):
        bench.require(bench.digest(path)==record['sha256'], path.name)
    releases = bench.load(bench.study/'regression.json')['runs']
    for side, record in zip('AB', releases, strict=True):
        jar = bench.base/'bin'/(side+'.jar')
        bench.require(bench.digest(jar)==plan['jars'][side]==record['jar'], side)
    bench.save(folder/'manifest.json', dict(plan, harness=bench.digest(Path(__file__)),
               driver=bench.digest(Path(bench.__file__)), dependencies=dependencies))
    return libs

def capability(folder, jar, libs):
    reference = bench.ref/'capability_benchmark'
    engine = 'slotted-egraph'
    result = bench.execute(['java','-Xms32m','-Xmx6g','-cp',os.pathsep.join(map(str,[jar,*libs])),
                            'is.fivefivefive.CanDis.EGraphAblationStudy','--input',reference/'models',
                            '--output',folder,'--engine',engine,'--threads','16'],folder)
    pairs = folder/'pairs.csv'
    result.update(bench.compare(bench.table(reference/'arms'/engine/'pairs.csv'),bench.table(pairs),5500,'arm'))
    metrics = dict(l.split('=',1) for l in (folder/'metrics.properties').read_text().splitlines() if '=' in l)
    bench.require(metrics['successes']=='5500' and metrics['failures']=='0' and metrics['logicalProcessors']=='16', engine)
    for k in ['wallNanos','parseCpuNanos','engineCpuNanos','totalCpuNanos']:
        result[k] = int(metrics[k])/1e9
    return dict(result, outputSha=bench.digest(pairs))

def warm(folder, jar, block):
    probe = bench.study.parent/'v3.8.3/slot-analysis/probe'
    shutil.copyfile(probe/'SlotAudit.java',folder/'SlotAudit.java')
    source = (probe/'run.py').read_text()
    pin = "json.loads((study/'run-receipt.json').read_text())['experimentJar']['sha256']"
    bench.require(source.count(pin)==1,'observer pin')
    (folder/'run.py').write_text(source.replace(pin,repr(bench.digest(jar))))
    with (folder/'run.log').open('xb') as log:
        subprocess.run([sys.executable,'-B',folder/'run.py',bench.repo,jar,folder,'warm',
                        '--workers','5','--replicate',str(block)], stdout=log,stderr=subprocess.STDOUT, check=True)
    return dict(outputSha=bench.digest(folder/'warm.csv'), observer=bench.digest(folder/'SlotAudit.java'),
                status=0, errors=[], changedValues=0)

if __name__=='__main__':
    plan = bench.load(Path(sys.argv[1]))
    root = bench.base/sys.argv[2]
    libs = prepare(root,plan)
    for i,(arm,order) in enumerate(plan['blocks']):
        bench.require(arm in ('capability','warm'),'unknown screen')
        for j,side in enumerate(order):
            trial = root/f'{i:02d}-{j}-{arm}-{side}'
            trial.mkdir()
            print(bench.now(),trial.name,'admission',flush=True)
            wait = bench.admit(False)
            jar = bench.base/'bin'/(side+'.jar')
            bench.require(bench.digest(jar)==plan['jars'][side], side)
            print(bench.now(),trial.name,'starting',flush=True)
            result = capability(trial,jar,libs) if arm=='capability' else warm(trial,jar,i)
            result.update(block=i,position=j,arm=arm,side=side,wait=wait)
            bench.save(trial/'verified.json',result)
            with (root/'rows.jsonl').open('a') as f:
                print(json.dumps(result,sort_keys=True),file=f)
            print(bench.now(),trial.name,'verified',flush=True)
    bench.save(root/'complete.json',dict(finished=bench.now(),sha=bench.digest(root/'rows.jsonl')))
