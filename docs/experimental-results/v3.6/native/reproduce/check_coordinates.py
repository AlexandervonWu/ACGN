"""Exercise reciprocal occurrence transports using two genuine v3.6 native captures."""
import argparse
from copy import deepcopy
from pathlib import Path
import gzip
import json
import subprocess
import sys
import tempfile

import replay


def capture(work, dest, jobs):
    for sub in ('inflight','incidents'):
        (dest/sub).mkdir(parents=True)
    lines = []
    for name, shard, ordinal in jobs:
        path = dest/(name+'.tsv')
        selected = (work/'cohort/jobs'/(shard+'.tsv')).read_text().splitlines()[ordinal]
        path.write_text(selected+'\t'+str(ordinal)+'\n')
        lines.append(f'{name}\t{path}\t0\n')
    command = ['java','-Xms160m','-Xmx400m','-XX:+UseParallelGC','-XX:ParallelGCThreads=1',
               '-XX:ActiveProcessorCount=1','-cp',f'{work}/runner-classes:{work}/engine/candidate.jar:{work}/original-inputs/lib/*',
               'is.fivefivefive.CanDis.ExhaustiveNativeReplay',str(work/'original-inputs/classified-data'),str(dest),'2']
    subprocess.run(command,input=''.join(lines),text=True,capture_output=True,check=True)
    last, _, ordinal = jobs[-1]
    file = dest/'temporal-witnesses'/last/(str(ordinal)+'.json.gz')
    row = json.loads((dest/'inflight'/(last+'.jsonl')).read_bytes())
    replay.require(row['ordinal'] == ordinal and row['checked'] is True and
                   row['temporalWitnessSha256'] == replay.sha(file), 'Unbound measured native control')
    return row, gzip.decompress(file.read_bytes())


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('output',type=Path,help='Prepared full-corpus workspace')
    parser.add_argument('--repo',type=Path,help='Full release checkout')
    args = parser.parse_args()
    repo = (args.repo or Path(subprocess.check_output(['git','rev-parse','--show-toplevel'],text=True).strip())).resolve()
    work = args.output.resolve()/'run'
    baseline = repo/'docs/experimental-results/v3.5/native'
    sys.path.insert(0,str(baseline/'reproduce/checks'))
    helper = replay.occurrences_helper(baseline)
    with tempfile.TemporaryDirectory() as directory:
        target = ('shard-0023','shard-0023',47)
        warmup = ('shard-0025','shard-0025',308)
        cold, cold_raw = capture(work,Path(directory)/'cold',[target])
        warm, warm_raw = capture(work,Path(directory)/'warm',[warmup,target])
    keys = ('kind','left','leftPredicate','right','rightPredicate','expected','ordinal')
    replay.require(all(cold[k] == warm[k] for k in keys), 'Different control selectors')
    forward = replay.verify_translation(helper,cold_raw,warm_raw,cold,warm)
    backward = replay.verify_translation(helper,warm_raw,cold_raw,warm,cold)
    replay.require(forward and forward == -backward, 'Expected a genuine nonzero occurrence shift')
    # Alter the same operation in both arms and recompute their commitments, keeping source and replay flags.
    altered = json.loads(warm_raw)
    for arm in ('fast','certified'):
        altered[arm+'Blocks'][0]['component'] += '_different'
    damaged = deepcopy(warm)
    from native_commitment import SerializedNumber
    altered_raw = json.dumps(altered).encode()
    hashed = json.loads(altered_raw,parse_float=SerializedNumber)
    digest = helper.digest([[b['component'],b['effect']] for b in hashed['fastBlocks']])
    damaged['fastSequenceSha256'] = damaged['certifiedSequenceSha256'] = digest
    try:
        replay.verify_translation(helper,cold_raw,altered_raw,cold,damaged)
    except ValueError as error:
        replay.require('Changed effect or source authority' in str(error), error)
    else:
        raise ValueError('A changed temporal component passed the occurrence check')
    result = dict(status='VERIFIED',shard=target[0],ordinal=target[2],submission=cold['left'],
                  reference=cold['right'],score=cold['expected'],blocks=cold['fastBlockCount'],
                  coldProgramSha256=cold['fastSequenceSha256'],warmProgramSha256=warm['fastSequenceSha256'],
                  coldToWarm=forward,warmToCold=backward,changedEditRejected=True,
                  measuredJarSha256=replay.sha(work/'engine/candidate.jar'))
    print(json.dumps(result,indent=2,sort_keys=True))


if __name__=='__main__':
    main()
