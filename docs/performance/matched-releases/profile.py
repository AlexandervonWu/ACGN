"""Attribute inclusive sample weights to methods, counting recursive frames once."""
from collections import Counter
import json
from pathlib import Path
import subprocess
import sys

events = ('jdk.ExecutionSample', 'jdk.ObjectAllocationSample')
weights = {'bytes':1, 'byte':1, 'B':1, 'kB':1024, 'KB':1024, 'MB':1024**2, 'GB':1024**3, 'TB':1024**4}
stats = {event: {k: Counter() for k in ('nearest', 'inclusive', 'callers', 'total')} for event in events}
cmd = ['jfr', '-J-XX:ActiveProcessorCount=1', '-J-Xmx512m', 'print', '--events', ','.join(events),
       '--stack-depth', '64', Path(sys.argv[1])]
with subprocess.Popen(cmd, stdout=subprocess.PIPE, text=True) as proc:
    for line in proc.stdout:
        if line.startswith('jdk.'):
            event = line.split()[0]
            stack = []
            weight = 1
        elif line.startswith('    is.fivefivefive.'):
            name = line.strip().split('(')[0]
            stack.append('.'.join(name.split('.')[-2:]))
        elif line.startswith('  weight = '):
            value, units = line.split(' = ')[1].split()
            weight = round(float(value)*weights[units])
        elif line.startswith('}'):
            counters = stats[event]
            counters['total']['weight'] += weight
            counters['total']['samples'] += 1
            counters['nearest'][stack[0] if stack else '(no project frame)'] += weight
            for method in set(stack):
                counters['inclusive'][method] += weight
            for child,parent in set(zip(stack,stack[1:])):
                counters['callers'][parent+' -> '+child] += weight
    if proc.wait():
        raise RuntimeError('JFR export failed')
if not all(x['total']['samples'] for x in stats.values()):
    raise RuntimeError('Missing JVM samples')
print(json.dumps(stats,sort_keys=True,indent=2))
