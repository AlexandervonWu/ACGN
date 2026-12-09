"""Hold the global lock across measurement, independent audits and compact export."""
from settings import *
from admit import admission
from datetime import datetime,timezone
import fcntl,sys
commit,digest=sys.argv[1:]
env=environment()
env['ACGN_HISTORY_COMMIT']=commit
def record(label,code=None):
    now=datetime.now(timezone.utc).isoformat()
    data=dict(at=now,stage=label,commit=commit,jarSha256=digest,exitCode=code,systemdInvocation=os.environ.get('INVOCATION_ID'))
    with (HERE/'service-events.jsonl').open('a') as f: f.write(json.dumps(data)+'\n')
    print(now,label,code,flush=True)
with LOCK.open('a+') as lock:
    fcntl.flock(lock,fcntl.LOCK_EX|fcntl.LOCK_NB)
    admission(commit,digest)
    for label,cmd in (('measure',['run-once.py',commit,digest]),('arm-review',[HERE.parent/'comparison/review-arms.py']),('independent',['postrun.py']),
                     ('compact',['export/stage_headline.py','--headline',HERE,'--source',REPO,'--output',HERE/'compact','--edition','v3.7'])):
        record(label)
        with (HERE/(label+'.log')).open('x') as log:
            r=subprocess.run(['/usr/bin/python3','-B',*cmd],cwd=HERE,env=env,stdout=log,stderr=subprocess.STDOUT)
        record(label,r.returncode)
        if r.returncode:
            if label=='measure' and (HERE/'run/artifacts').is_dir():
                with (HERE/'incident-review.log').open('x') as log:
                    result=subprocess.run(['/usr/bin/python3','-B',HERE.parent/'comparison/incident-review.py'],cwd=HERE,env=env,stdout=log,stderr=subprocess.STDOUT)
                record('partial-review',result.returncode)
            sys.exit(r.returncode)
    record('COMPLETE',0)
