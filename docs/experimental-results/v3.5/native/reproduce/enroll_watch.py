"""Register the approved build and start one persistent waiting service after the headline has started."""
import argparse
from datetime import datetime,timezone
import json
import os
from pathlib import Path
import subprocess
from admit import ROOT,Q2,SOURCE,UUID,require,read,sha,write_json


def main():
    args=argparse.ArgumentParser(description=__doc__)
    for opt in ('commit','jar-sha','headline-unit'):args.add_argument('--'+opt,required=True)
    a=args.parse_args();frozen=Q2/'preflight/freeze.json';q=read(frozen)
    require(q['commit']==a.commit and q['approvedJarSha256']==a.jar_sha==sha(ROOT.parent/'acgn-experiments.jar'), 'Headline was not launched on approved source and binary')
    require(subprocess.check_output(['git','-C',SOURCE,'rev-parse','HEAD'],text=True).strip()==a.commit,'Checkout is not frozen revision')
    require(subprocess.check_output(['systemctl','--user','show',a.headline_unit,'--property=ActiveState','--value'],text=True).strip()=='active','Headline service is not active')
    registration=ROOT/'enrollment.json';unit='acgn-v35-native-'+UUID[:8]+'.service';unitfile=ROOT/unit
    service=f'''[Unit]
Description=ACGN v3.5 exhaustive native replay {UUID}
ConditionPathExists=!{ROOT}/compact/SHA256SUMS
[Service]
Type=exec
WorkingDirectory={ROOT}
ExecStart=/usr/bin/python3 -B {ROOT}/watch.py
Restart=no
TimeoutStopSec=40
KillMode=control-group
OOMPolicy=continue
MemoryHigh=17G
MemoryMax=20G
TasksMax=1600
Nice=8
[Install]
WantedBy=default.target
'''
    if unitfile.exists():require(unitfile.read_text()==service,'Unit changed after enrollment')
    else:unitfile.write_text(service)
    files=sorted([*ROOT.glob('*.py'),*(ROOT/'runner').glob('*'),*(ROOT/'checks').glob('*.py'),*(ROOT/'lib').glob('*.py'),*(ROOT/'reachability').glob('*'),*(ROOT/'analysis').glob('*'),ROOT/'fault-controls.json',ROOT/'run-id',unitfile])
    controls={str(p.relative_to(ROOT)):sha(p) for p in files if p.is_file()}
    spec=dict(schema='acgn-v3.5-native-wait-registration-v1',nativeRunId=UUID,commit=a.commit,jarSha256=a.jar_sha,headlineFreezeSha256=sha(frozen),headlineUnit=a.headline_unit,nativeUnit=unit,controls=controls)
    if registration.exists():require(all(read(registration)[k]==v for k,v in spec.items()),'Conflicting existing registration')
    else:write_json(registration,dict(**spec,registeredAt=datetime.now(timezone.utc).isoformat()))
    subprocess.run(['systemctl','--user','link',str(unitfile)],check=True)
    subprocess.run(['systemctl','--user','daemon-reload'],check=True)
    subprocess.run(['systemctl','--user','enable','--now',unit],check=True)
    print(subprocess.check_output(['systemctl','--user','show',unit,'--property=ActiveState,SubState,MainPID,InvocationID'],text=True))

if __name__=='__main__':main()
