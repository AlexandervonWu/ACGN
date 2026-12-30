"""Pure preflight; validation does not create a run or a freeze."""
import json,sys,fcntl,subprocess
from pathlib import Path
from settings import *
def admission(commit,digest):
    import re
    check(re.fullmatch('[0-9a-f]{40}',commit) and re.fullmatch('[0-9a-f]{64}',digest),'Invalid source/JAR pin')
    startup()
    check((not BULK.exists()) and not (HERE/'preflight/freeze.json').exists(), 'Run already present')
    check_dependencies()
    check(JAR.is_file() and sha(JAR)==digest,'Independent JAR digest differs')
    def git(*args):return subprocess.check_output(['git','-C',REPO,*args],text=True).strip()
    check(git('rev-parse','HEAD')==commit and git('status','--porcelain','--untracked-files=all')=='','Expected pinned clean source')
    enrollment=json.loads((HERE/'preflight/cohort.json').read_bytes())
    check(git('rev-parse','HEAD:classified-data')==enrollment['tree'] and git('rev-parse','HEAD:synthetic-data/slot-typing-grid')=='2627b069f2e48599dff1d941dfdd771b8027cc37','Cohort tree differs')
    for name,wanted in json.loads((HERE/'preflight/driver-hashes.json').read_bytes()).items():
        check(sha(HERE/name)==wanted,'Driver changed '+name)
    print('Admitted '+commit+' '+digest,flush=True)
if __name__=='__main__':
    with LOCK.open('a+') as lock:
        fcntl.flock(lock,fcntl.LOCK_EX|fcntl.LOCK_NB)
        admission(*sys.argv[1:])
