"""Identity and storage shared by the v3.8 workstation run."""
from pathlib import Path
import hashlib
import json
import os
import shutil
import subprocess

HERE = Path(__file__).resolve().parent
REPO = Path(os.environ.get('ACGN_HISTORY_REPO', HERE.parent / 'producer')).resolve()
MOUNT = Path(os.environ.get('ACGN_HISTORY_MOUNT', HERE.parent / 'storage')).resolve()
BULK = MOUNT / 'experiments' / HERE.parent.name / 'headline'
JAR = HERE.parent / 'acgn-experiments.jar'
LOCK = HERE.parent.parent / 'execution.lock'
DEPS = json.loads((HERE/'preflight/dependencies.json').read_text())
DEPENDENCIES = tuple(HERE/'runtime'/item['path'] for item in DEPS)
CLASSPATH = os.pathsep.join(map(str,DEPENDENCIES))
GIB = 1024**3

def sha(path):
    with path.open('rb') as stream:
        return hashlib.file_digest(stream, 'sha256').hexdigest()

def check(condition, message):
    if not condition:
        raise RuntimeError(message)

def check_mount():
    info = json.loads(subprocess.check_output(['findmnt','--json','--target',str(BULK.parent),'--output','TARGET,UUID,FSTYPE']))
    filesystems = info['filesystems']
    check('rw' in subprocess.check_output(['findmnt','-nro','VFS-OPTIONS','-T',str(BULK.parent)],text=True).strip().split(','), 'Volume is not writable')
    check(len(filesystems)==1 and filesystems[0] == dict(target=str(MOUNT),uuid='0DFB11BC0DFB11BC',fstype='ntfs3'), 'Bulk mount identity changed')
    check(BULK.parent.resolve()==BULK.parent and (HERE/'run').is_symlink() and (HERE/'run').resolve()==BULK, 'Run path redirected')

def check_dependencies():
    check((HERE/"archive-v3.4/lib").resolve(strict=True) == (HERE/"runtime/lib").resolve(strict=True), "Historical control library target changed")
    for directory in (HERE/'runtime/lib', REPO/'lib'):
        check({item.name for item in directory.glob('*.jar')}=={f.name for f in DEPENDENCIES}, 'Dependency inventory changed '+str(directory))
        for record in DEPS:
            file=directory/Path(record['path']).name
            check(file.stat().st_size==record['sizeBytes'] and sha(file)==record['sha256'], 'Changed dependency '+str(file))

def memory_available():
    return int(next(l for l in Path('/proc/meminfo').read_text().splitlines() if l.startswith('MemAvailable:')).split()[1])*1024

def startup():
    check_mount()
    check(shutil.disk_usage(BULK.parent).free >= 32*GIB and shutil.disk_usage(HERE).free >= 10*GIB,'Insufficient free disk')
    minimum=json.loads((HERE/'preflight/plan.json').read_bytes())['resourceGuard']['startupAvailableGiB']
    check(memory_available() >= minimum*GIB,f'Natural run admission requires {minimum} GiB host MemAvailable')

def environment():
    return dict(os.environ,PATH=str(HERE/'bin')+':/usr/bin:/bin',ACGN_HISTORY_REPO=str(REPO),PYTHONDONTWRITEBYTECODE='1',
                ACGN_V3_PREFLIGHT=str(HERE/'preflight'),ACGN_APPROVED_JAR=str(JAR),TMPDIR=str(HERE/'work'),
                OPENBLAS_NUM_THREADS='1',OMP_NUM_THREADS='1',MPLCONFIGDIR=str(HERE/'work/matplotlib'),XDG_CACHE_HOME=str(HERE/'work/cache'))
