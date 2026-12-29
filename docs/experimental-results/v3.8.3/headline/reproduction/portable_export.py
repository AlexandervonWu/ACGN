#!/usr/bin/env python3
"""Rebind the verified CanDis five-stage compact to relative workspace paths.

Run with --source, --repo and a fresh --output. The original compact must be
trusted local evidence because this invokes its verifier before publication.
Use --check with the published directory and --repo to repeat the audit.
Optionally add --archive to either command to create a deterministic ZIP.
"""
import argparse
import gzip
import hashlib
import io
import json
import os
from pathlib import Path, PurePosixPath
import re
import shutil
import subprocess
import sys
import tempfile
import zipfile

INVENTORY = 'HEADLINE-SHA256SUMS'
ORIGINAL = 'reproduction/measurement-SHA256SUMS'
LINEAGE = 'reproduction/portable-lineage.json'
EXPORTER = 'reproduction/portable_export.py'
EXTRA = {ORIGINAL, LINEAGE, EXPORTER}
MANIFEST = 'run-manifest.json.gz'
IDENTITY = ('schemaVersion', 'runId', 'git', 'source', 'experimentJar',
            'dependencies', 'dataset', 'configuration', 'commands', 'runtime')


def require(test, error):
    if not test:
        raise ValueError(error)


def sha(data):
    return hashlib.sha256(data).hexdigest()


def file_sha(path):
    with path.open('rb') as stream:
        digest = hashlib.sha256()
        for data in iter(lambda: stream.read(1 << 20), b''):
            digest.update(data)
        return digest.hexdigest()


def encode(content):
    return (json.dumps(content, sort_keys=True, indent=2) + '\n').encode()


def read(path):
    data = path.read_bytes()
    return gzip.decompress(data) if path.suffix == '.gz' else data


def compressed(data):
    out = io.BytesIO()
    with gzip.GzipFile(fileobj=out, mode='wb', filename='', mtime=0, compresslevel=6) as f:
        f.write(data)
    return out.getvalue()


def safe_name(name):
    p = PurePosixPath(name)
    require(name and not p.is_absolute() and '..' not in p.parts
            and str(p) == name and '\\' not in name, 'Unsafe member ' + name)


def hashes(path):
    result = {}
    for line in path.read_text().splitlines():
        value, name = line.split('  ', 1)
        safe_name(name)
        require(re.fullmatch('[0-9a-f]{64}', value) and name not in result,
                'Invalid or duplicate inventory record ' + name)
        result[name] = value
    return result


def content_hashes(root):
    names = {}
    for p in sorted(root.rglob('*')):
        require(not p.is_symlink(), 'Unexpected symlink ' + str(p))
        if p.is_file() and p != root / INVENTORY:
            name = p.relative_to(root).as_posix()
            safe_name(name)
            names[name] = file_sha(p)
    return names


def inventory(root):
    wanted = hashes(root / INVENTORY)
    require(wanted == content_hashes(root), 'Changed, missing or extra files at ' + str(root))
    return wanted


def identity(manifest):
    data = {k: manifest[k] for k in IDENTITY}
    return sha(json.dumps(data, sort_keys=True, separators=(',', ':')).encode())


def validate_manifest(m):
    require(m['identitySha256'] == identity(m), 'Run identity')
    root = PurePosixPath(m['commands']['path']).parent
    tree = {x['path']: x for x in m['artifacts']}
    require(len(tree) == len(m['artifacts']), 'Duplicate manifest paths')
    for key in tree:
        safe_name(key)

    def verify_item(path, digest, size=None):
        item = tree[PurePosixPath(path).relative_to(root).as_posix()]
        require(item['sha256'] == digest and (size is None or item['sizeBytes'] == size),
                'Manifest source mismatch ' + str(path))

    for stage in m['stages']:
        require(stage['commandSha256'] == sha(stage['command'].encode()),
                'Stale command hash ' + stage['name'])
        for f in stage['outputs']:
            safe_name(f['path'])
            verify_item(PurePosixPath(stage['root']) / f['path'], f['sha256'], f['sizeBytes'])
    for binding in m['reportBindings']:
        verify_item(binding['report'], binding['reportSha256'])
        for source in binding['sources']:
            verify_item(source['path'], source['sha256'])
    semantic = m['semanticChecker']
    require(semantic['runIdentitySha256'] == identity(m), 'Semantic checker identity')
    for item in [m['commands'], m['experimentJar'], semantic['checkerBuild'],
                 *semantic['outputs'], *semantic['pairs']]:
        verify_item(item['path'], item['sha256'], item.get('sizeBytes'))


def verify(root, repo):
    inventory(root)
    validate_manifest(json.loads(read(root / MANIFEST)))
    subprocess.run([sys.executable, '-B', root / 'verify_headline.py', '--repo', repo,
                    '--results', root], check=True, cwd=root)


def compact_id(root):
    m = json.loads(read(root / MANIFEST))
    return dict(inventorySha256=file_sha(root / INVENTORY),
                manifestSha256=sha(read(root / MANIFEST)),
                identitySha256=identity(m),
                stageCommandHashes={s['name']: s['commandSha256'] for s in m['stages']},
                controlFreezeSha256=file_sha(root / 'reproduction/freeze.json'),
                verificationSha256=file_sha(root / 'independent/result.json'))


def producer_id(m):
    return dict(commit=m['git']['commit'], runId=m['runId'],
                javaSource=m['source'], jarSha256=m['experimentJar']['sha256'],
                dependencies=m['dependencies'],
                dataset={k: m['dataset'][k] for k in ('fileCount', 'byteCount', 'sha256')})


def no_local_names(name, data, forbidden=()):
    lower = data.lower()
    require(not any(t.lower() in lower for t in forbidden),
            'Local name remains in ' + name)
    require(not re.search(rb'/(?:home|media|users)/[^\s/\'"]+/', lower),
            'Absolute user path remains in ' + name)


def scan(root, forbidden=()):
    for path in root.rglob('*'):
        if not path.is_file():
            continue
        name = path.relative_to(root).as_posix()
        no_local_names(name, name.encode(), forbidden)
        if path.suffix == '.zip':
            with zipfile.ZipFile(path) as z:
                require(len(z.namelist()) == len(set(z.namelist())), 'Duplicate archive members')
                for item in z.infolist():
                    safe_name(item.filename)
                    require(item.filename.endswith('.csv'), 'Unexpected nested contents')
                    no_local_names(name, item.filename.encode(), forbidden)
                    no_local_names(item.filename, z.read(item), forbidden)
        else:
            no_local_names(name, read(path), forbidden)


def check_lineage(root):
    current = inventory(root)
    old = hashes(root / ORIGINAL)
    info = json.loads((root / LINEAGE).read_bytes())
    measured = info['measured']
    published = info['portable']
    require(set(current) == set(old) | EXTRA and not set(old).intersection(EXTRA),
            'Wrong inventory bridge')
    require(measured['inventorySha256'] == current[ORIGINAL], 'Lost measured inventory')
    require(info['producer'] == producer_id(json.loads(read(root / MANIFEST))),
            'Producer changed during export')
    for k, digest in compact_id(root).items():
        if k != 'inventorySha256':
            require(published[k] == digest, 'Changed portable identity ' + k)
    unchanged = ('verify_headline.py', 'reproduction/audit_natural.py',
                 'reproduction/audit_ranking.py', 'reproduction/audit_grid.py',
                 'reproduction/audit_common.py', 'reproduction/synthetic_report.py',
                 'reproduction/independent-checks.json', 'reproduction/plan.json',
                 'reproduction/cohort.json', 'independent/natural.json',
                 'independent/ranking.json', 'arms/inputs.zip',
                 'paired-comparisons.jsonl.gz', 'ranking-scores.jsonl.gz')
    require(all(current[k] == old[k] for k in unchanged), 'Verifier or scientific records changed')
    require(info['changed'] == {n: dict(measured=old[n], portable=current[n])
                               for n in old if old[n] != current[n]},
            'Unrecorded delivery transformation')
    require(measured['controlFreezeSha256'] == old['reproduction/freeze.json']
            and measured['verificationSha256'] == old['independent/result.json'],
            'Measured control links changed')
    changed = info['reboundArtifacts']
    items = {p['path']: p for p in json.loads(read(root / MANIFEST))['artifacts']}
    for name, digest in changed.items():
        require(items[name] == digest['portable'], 'Changed rebound artifact ' + name)
    scan(root)


class Export:
    def __init__(self, source, dest):
        self.source, self.dest = source, dest
        self.measured = json.loads(read(source / MANIFEST))
        self.old = inventory(source)
        require(not set(self.old).intersection(EXTRA), 'Expected original compact')
        self.replacements = {}
        self.updated_sizes = {}
        self.rebound = {}
        fr = json.loads((source / 'reproduction/freeze.json').read_bytes())
        self.control = Path(fr['source']).parent
        bulk = Path(fr['bulk'])
        require(self.control.is_absolute() and bulk.is_absolute()
                and self.control.name == bulk.parent.name
                and bulk.name == 'headline', 'Unexpected measured source layout')
        self.storage = bulk.parent.parent
        self.mount = self.storage.parent
        owner = self.control.parts[2]
        self.host = self.measured['runtime']['host']
        self.forbidden = (self.host.encode(), owner.encode(), self.mount.name.encode())
        baseline = json.loads((source / 'reproduction/baseline.json').read_bytes())
        base = Path(baseline['dataset']['root'])
        require('worktrees' in base.parts and base.name == 'classified-data',
                'Unknown baseline input path')
        self.paths = [
            (base.as_posix(), '/'.join(base.parts[base.parts.index('worktrees'):])),
            (str(self.control), 'runs/' + self.control.name),
            (str(self.storage), 'storage/experiments'),
            (str(Path(*self.control.parts[:3]) / 'anaconda3/bin/python3'), 'python3'),
            (self.host, 'workstation')]
        self.paths = [(k.encode(), v.encode()) for k, v in self.paths]

    def localize(self, name, data):
        if name == 'reproduction/settings.py':
            setup = ("REPO = HERE.parent / 'producer'\n"
                     f"BULK = Path('{self.storage}') / HERE.parent.name / 'headline'\n"
                     f"MOUNT = Path('{self.mount}')").encode()
            require(data.count(setup) == 1, 'Unknown service settings')
            data = data.replace(setup, b"""REPO = Path(os.environ.get('ACGN_HISTORY_REPO', HERE.parent / 'producer')).resolve()
MOUNT = Path(os.environ.get('ACGN_HISTORY_MOUNT', HERE.parent / 'storage')).resolve()
BULK = MOUNT / 'experiments' / HERE.parent.name / 'headline'""")
        for old, new in self.paths:
            data = data.replace(old, new)
        no_local_names(name, data, self.forbidden)
        return data

    def remember(self, old, new):
        if old != new:
            require(self.replacements.setdefault(old, new) == new, 'Ambiguous hash mapping')

    def save(self, name, data):
        path = self.source / name
        old = read(path)
        if old == data:
            return
        if name.endswith('.py'):
            compile(data, name, 'exec')
        if name.endswith(('.json', '.json.gz')):
            json.loads(data)
        packed = compressed(data) if path.suffix == '.gz' else data
        (self.dest / name).write_bytes(packed)
        self.remember(sha(old), sha(data))
        self.remember(self.old[name], sha(packed))
        self.updated_sizes[sha(old)] = (len(old), len(data))
        self.updated_sizes[self.old[name]] = (path.stat().st_size, len(packed))

    def rewrite(self, value):
        if isinstance(value, dict):
            result = {k: self.rewrite(v) for k, v in value.items()}
            digest = value.get('sha256')
            if 'sizeBytes' in value and digest in self.updated_sizes:
                before, after = self.updated_sizes[digest]
                require(value['sizeBytes'] == before, 'Incorrect size for ' + digest)
                result['sizeBytes'] = after
            return result
        if isinstance(value, list):
            return [self.rewrite(v) for v in value]
        if isinstance(value, str):
            return self.replacements.get(value, value)
        return value

    def transformed(self, name):
        return self.rewrite(json.loads(self.localize(name, read(self.source / name))))

    def manifest(self):
        m = self.transformed(MANIFEST)
        for stage in m['stages']:
            previous = stage['commandSha256']
            stage['commandSha256'] = sha(stage['command'].encode())
            self.remember(previous, stage['commandSha256'])
        before = m['identitySha256']
        self.remember(before, identity(m))
        m = self.rewrite(m)
        validate_manifest(m)
        require(producer_id(m) == producer_id(self.measured), 'Producer mismatch')
        for old, new in zip(self.measured['artifacts'], m['artifacts'], strict=True):
            require(old['path'] == new['path'], 'Changed artifact membership')
            if old != new:
                self.rebound[old['path']] = dict(measured=old, portable=new)
        self.save(MANIFEST, encode(m))

    def build(self):
        deps = ['synthetic/plots/surface-data.json', 'reproduction/driver-hashes.json',
                'reproduction/freeze.json', MANIFEST, 'run-receipt.json',
                'reproduction/completion.json', 'five-stage-headlines.json',
                'independent/grid.json', 'independent/result.json']
        shutil.copytree(self.source, self.dest)
        for name in sorted(set(self.old).difference(deps)):
            if not name.endswith('.zip'):
                self.save(name, self.localize(name, read(self.source / name)))
        for name in deps:
            if name == MANIFEST:
                self.manifest()
            else:
                self.save(name, encode(self.transformed(name)))
        current = content_hashes(self.dest)
        require(set(self.old) == set(current), 'Unexpected output names')
        measured = compact_id(self.source)
        new = compact_id(self.dest)
        del new['inventorySha256']  # The final inventory also covers this record.
        info = dict(schema='candis-portable-compact-v1',
                    producer=producer_id(self.measured), measured=measured, portable=new,
                    paths={'runs/': 'Recorded control workspaces and source checkout',
                           'storage/experiments/': 'Recorded external experiment store',
                           'worktrees/': 'Historical baseline checkout',
                           'workstation': 'Local host', 'python3': 'Plotting interpreter'},
                    note=('The measured inventory and original manifest commitments describe the '
                          'private run. The public manifest binds relative paths and delivered '
                          'bytes. Original hashes remain for external files absent from this compact. '
                          'The measured JAR, dependencies, Java sources, dataset, scores, trial '
                          'timings and full verifier are unchanged.'),
                    changed={n: dict(measured=self.old[n], portable=current[n])
                             for n in self.old if self.old[n] != current[n]},
                    reboundArtifacts=self.rebound)
        (self.dest / LINEAGE).write_bytes(encode(info))
        shutil.copyfile(self.source / INVENTORY, self.dest / ORIGINAL)
        shutil.copyfile(Path(__file__).resolve(), self.dest / EXPORTER)
        final = content_hashes(self.dest)
        ledger = ''.join(f'{final[n]}  {n}\n' for n in sorted(final))
        (self.dest / INVENTORY).write_text(ledger)
        scan(self.dest, self.forbidden)
        check_lineage(self.dest)
        require(inventory(self.source) == self.old, 'Original changed during export')
        print('Rebound', len(info['changed']), 'files and', len(self.rebound),
              'artifact records across', len(self.measured['stages']), 'stages.', flush=True)


def archive(root, target):
    if target is None:
        return
    target = target.expanduser().absolute()
    require(not target.resolve().is_relative_to(root)
            and not target.exists() and not target.is_symlink(),
            'Choose a fresh ZIP outside the compact')
    members = inventory(root)
    members[INVENTORY] = file_sha(root / INVENTORY)
    target.parent.mkdir(exist_ok=True, parents=True)
    with tempfile.TemporaryDirectory(dir=target.parent) as tmp:
        pack = Path(tmp) / 'headline.zip'
        with zipfile.ZipFile(pack, 'x') as z:
            for name in sorted(members):
                entry = zipfile.ZipInfo('headline/' + name, (2000, 1, 1, 0, 0, 0))
                entry.create_system = 3
                entry.external_attr = 0o100644 << 16
                # Keep sealed gzip and ZIP streams byte-for-byte intact.
                mode = zipfile.ZIP_STORED if name.endswith(('.gz', '.zip', '.png', '.pdf')) else zipfile.ZIP_DEFLATED
                z.writestr(entry, (root / name).read_bytes(), compress_type=mode)
        with zipfile.ZipFile(pack) as z:
            require(z.namelist() == ['headline/' + n for n in sorted(members)], 'ZIP roster')
            for name, digest in members.items():
                require(sha(z.read('headline/' + name)) == digest, 'ZIP altered ' + name)
        require(not target.exists(), 'ZIP already exists')
        pack.rename(target)
    print('Verified ZIP', file_sha(target), target.name, flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--repo', type=Path, required=True)
    parser.add_argument('--source', type=Path)
    parser.add_argument('--output', type=Path)
    parser.add_argument('--check', type=Path)
    parser.add_argument('--archive', type=Path)
    args = parser.parse_args()
    repo = args.repo.resolve(strict=True)
    if args.check:
        require(not args.source and not args.output, 'Use either check or export')
        root = args.check.resolve(strict=True)
        check_lineage(root)
        verify(root, repo)
        print('Verified measurement lineage and portable scientific recount.')
        archive(root, args.archive)
        return
    require(args.source and args.output, 'Provide --source and --output')
    source = args.source.resolve(strict=True)
    output = args.output.resolve()
    require(not output.exists() and not args.output.is_symlink() and not output.is_relative_to(source),
            'Choose a fresh output outside the source')
    verify(source, repo)
    output.parent.mkdir(exist_ok=True, parents=True)
    with tempfile.TemporaryDirectory(prefix='.candis-export-', dir=output.parent) as work:
        dest = Path(work) / 'headline'
        Export(source, dest).build()
        verify(dest, repo)
        require(not output.exists(), 'Output already exists')
        dest.rename(output)
    print('Verified portable compact', file_sha(output / INVENTORY), flush=True)
    archive(output, args.archive)


if __name__ == '__main__':
    main()
