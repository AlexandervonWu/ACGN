import datetime,json,os,time,threading
from pathlib import Path
def start():
    cg=Path('/sys/fs/cgroup') / Path('/proc/self/cgroup').read_text().strip().split('::')[1].lstrip('/')
    out=Path(__file__).with_name('cpu.jsonl')
    def fields(p):return {k:int(v) for k,v in (line.split()[:2] for line in Path(p).read_text().splitlines())}
    def sample():
        vm=fields('/proc/vmstat')
        data=dict(at=datetime.datetime.now(datetime.timezone.utc).isoformat(),monotonic=time.monotonic(),hz=os.sysconf('SC_CLK_TCK'),host=list(map(int,Path('/proc/stat').read_text().splitlines()[0].split()[1:9])),availableKiB=fields('/proc/meminfo')['MemAvailable:'],service=fields(cg/'cpu.stat'),memBytes=int((cg/'memory.current').read_text()),events=fields(cg/'memory.events'),pswpin=vm['pswpin'],pswpout=vm['pswpout'],cpuPressure=Path('/proc/pressure/cpu').read_text().splitlines()[0],load=Path('/proc/loadavg').read_text().strip())
        with out.open('a') as f:f.write(json.dumps(data)+'\n')
    def run():
        while True:
            time.sleep(10)
            try:sample()
            except Exception as e:print('monitor error',repr(e),flush=True)
    sample()
    threading.Thread(target=run,daemon=True).start()
