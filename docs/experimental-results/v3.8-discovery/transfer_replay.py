"""Source replay for the indexed seed exclusion experiment. See transfer.py."""
import csv
import gzip
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import sys
from collections import Counter, defaultdict

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
GEN = ROOT / 'scripts/predicate_rules'
RULES = ROOT / 'src/is/fivefivefive/CanDis/augmentation/rules'
LEDGER = HERE.parent / 'v3.8/headline/ablation-distances.csv.gz'
JAR = 'c778e589a6a52d4afb44ac472c15ca24a5768542abfab2d557384a010351f0ce'
CORPUS = '12443944f3545e4dc1fa49d5ad27017541a40a13a713d7a21b32088a72446af3'
PINS = {
    LEDGER: '5ff0e42ad061e2dc280d84ac9af264b43e5df4814288d3e9a5b3afa4a1a967b3',
    GEN / 'IndexedTemplates.java': '15b2e66a05705d2d0cef5f299a551a6c2266384621e67c7c8cd9c74cfe5687f0',
    GEN / 'indexed_alternatives.py': 'dca38714ad07a21953c94cb787c26d87ed631ff7dbd3bbd6a03912a4c54871bd',
    GEN / 'proofs.py': '4706079d531aa9a913b5b8f121f449d9d455bf21923e8d031826154ce66e2ade',
    ROOT / 'docs/predicate-rules/development.csv.gz': '2f50c4e4256f70637d17ad9dc2bc04d20b50142d29c9abcb07cd5fa4d98db8b8',
    ROOT / 'docs/predicate-rules/reclassified.csv': '707cc94f2053f401226a4c72deb4b82777dff16828c6819555e09058c86fe43e',
    RULES / 'IndexedAlternatives.java': '66712db101a7709abc29d0ceef522281193a7f348ade62b89d6c5d19d144d2c6',
    RULES / 'PredicateTheorems.java': '96337f36cf034dbb7be3eabdf137b874948108070f613a24e6ab9e847f886b33',
    RULES / 'IndexedPatterns.java': '630f2ca89008754e4c32d42340014b70f77cf0513caa9eefd29ec172bf75a299',
    RULES / 'TheoremIndex.java': '09b30e29396d5bc13fd497f5f44f92298f757619eddb930cbef8b17be10ae647',
}


def require(ok, why):
    if not ok:
        raise ValueError(why)


def pin(path, expected):
    data = path.read_bytes()
    require(hashlib.sha256(data).hexdigest() == expected, f'Changed input {path}')
    return data


def inputs():
    for path, checksum in PINS.items():
        pin(path, checksum)
    sys.path.insert(0, str(GEN))
    import indexed_alternatives as generator
    with gzip.open(LEDGER, 'rt') as data:
        rows = list(csv.DictReader(data))
    folds = {r['path']: r['path'].split('/')[0] + '/' + r['left'] for r in rows}
    positives = [(r['path'], r['left'], r['right']) for r in rows if r['status'] == 'CORRECT']
    require(len(rows) == len(folds) == 61598 and len(positives) == 18778
            and len({folds[p] for p, _, _ in positives}) == 176, 'Different cohort')
    keys = dict(re.findall(r'values.put\("([0-9a-f]{64})", "(\w+)"\);',
                           (RULES / 'TheoremIndex.java').read_text()))
    # The same original statement audit and post-reclassification witness paths as the generator.
    witnesses = [s.rstrip('\n') for s in generator.witnesses()]
    expected = {}
    for witness in witnesses:
        path, proof = witness.split('\t')
        basis, key = proof.split(':')
        require(path in folds and keys[key] == basis and path not in expected, 'Unexpected seed ' + path)
        expected[path] = key
    require(set(expected.values()) == keys.keys() and len(keys) == 1354
            and len(expected) == 3340, 'Incomplete law inventory')
    lines = generator.DEST.read_text()
    templates = [json.loads(s.strip().rstrip(',')) for s in lines.splitlines() if s.lstrip().startswith('"')]
    require(templates == sorted(set(templates)) and len(templates) == 2812
            and generator.render(templates) == lines, 'Unexpected template inventory')
    return generator.JARS, folds, positives, witnesses, expected, templates


def donors(seed_text, expected, folds, templates):
    """Each retained item needs at least one seed outside the evaluated fold."""
    by_key, by_template = defaultdict(set), defaultdict(set)
    directions = Counter()
    structural = set()
    for row, (path, key) in zip(seed_text.splitlines(), expected.items(), strict=True):
        actual, digest, ids = row.split('\t')
        require((actual, digest) == (path, key), 'Misaligned seed ' + path)
        by_key[key].add(folds[path])
        if ids:
            structural.add(key)
            ordinals = [int(i) for i in ids.split(',')]
            require(len(set(ordinals)) == len(ordinals) and all(0 <= i < len(templates) for i in ordinals),
                    'Invalid template ordinals ' + path)
            for i in ordinals:
                by_template[templates[i]].add(folds[path])
            directions[len(ordinals)] += 1
    require(len(structural) == 1331 and directions == {1: 92, 2: 3186}
            and set(by_template) == set(templates), 'Missing structural key or directed template')
    return by_key, by_template, structural


def replace(text, before, after, count=1):
    require(text.count(before) == count, 'Unexpected overlay input ' + before)
    return text.replace(before, after)


def overlay(out):
    # Retain each directed pattern until filtering, before instantiating or deduplicating destinations.
    permit = 'is.fivefivefive.CanDis.Transfer.permitted'
    text = (RULES / 'IndexedAlternatives.java').read_text()
    text = replace(text, 'private static Map<String,List<FormulaShape>> index()',
                   'private record Candidate(String row, FormulaShape destination) {}\n'
                   '    private static Map<String,List<FormulaShape>> index()')
    text = replace(text, 'Map<String,List<FormulaShape>>', 'Map<String,List<Candidate>>', 3)
    text = replace(text, '.add(destination);', '.add(new Candidate(row, destination));')
    text = replace(text, 'matches.stream().map(slots::instantiate)',
                   f'matches.stream().filter(c -> {permit}(c.row())).map(Candidate::destination)'
                   '.map(slots::instantiate)')
    (out / 'IndexedAlternatives.java').write_text(text)
    # This single lookup guards both joint proof edges and admission of reconstructed proposals.
    text = (RULES / 'PredicateTheorems.java').read_text()
    text = replace(text, 'if (group == null) return null;',
                   f'if (group == null || !{permit}(hash)) return null;')
    (out / 'PredicateTheorems.java').write_text(text)


def replay(jar, out):
    names, folds, positives, witnesses, expected, templates = inputs()
    pin(jar, JAR)
    lib = ROOT / 'lib'
    manifest = json.loads(pin(lib / 'dependencies.json',
                              'f322366cf73dcd8ba1b65fe585c5748ae2007e65b893a75ee830bcf03be0a4a8'))
    for name in names:
        pin(lib / name, manifest[name]['sha256'])
    corpus = ROOT / 'classified-data'
    digest = hashlib.sha256()
    for p in sorted(corpus.rglob('*.als'), key=lambda f: f.as_posix()):
        digest.update(p.relative_to(corpus).as_posix().encode() + b'\0' + p.read_bytes() + b'\xff')
    require(digest.hexdigest() == CORPUS, 'Expected the corrected corpus')
    out = out.resolve()
    cp = os.pathsep.join(map(str, [jar.resolve(), *(lib / name for name in names)]))
    compiler = ['javac', '-J-XX:ActiveProcessorCount=6', '-J-Xmx1g', '--release', '17', '-proc:none',
                '-encoding', 'UTF-8', '-cp', cp]
    java = ['java', '-ea', '-XX:ActiveProcessorCount=6', '-Xmx4g', '-Djava.io.tmpdir=' + str(out),
            '-Dorg.slf4j.simpleLogger.defaultLogLevel=warn', '-cp']
    # Keep all the generator's guards. Replace only the final aggregate print with per-seed output.
    code = (GEN / 'IndexedTemplates.java').read_text()
    code = replace(code, 'rows.forEach(System.out::println);',
                   'for (int i=0; i<input.size(); i++) System.out.println(input.get(i) + "\\t"'
                   ' + String.join("\\t", results.get(i).rows()));')
    source = out / 'IndexedTemplates.java'
    source.write_text(code)
    subprocess.run([*compiler, '-d', out / 'instrument', source], check=True, cwd=ROOT)
    run = subprocess.run([*java, str(out / 'instrument') + os.pathsep + cp,
                         'is.fivefivefive.CanDis.augmentation.rules.IndexedTemplates'],
                         input='\n'.join(witnesses) + '\n', text=True, stdout=subprocess.PIPE,
                         check=True, cwd=ROOT)
    index = {item: i for i, item in enumerate(templates)}
    seeds = []
    for row, witness in zip(run.stdout.splitlines(), witnesses, strict=True):
        require(row.startswith(witness + '\t'), 'Misaligned generator output')
        path, proof = witness.split('\t')
        fields = row[len(witness)+1:].split('\t') if row[len(witness)+1:] else []
        ids = [str(index[x + '\t' + y]) for x, y in zip(fields[::2], fields[1::2], strict=True)]
        seeds.append(path + '\t' + proof.split(':')[1] + '\t' + ','.join(ids) + '\n')
    seed_text = ''.join(seeds)
    with (out / 'jobs').open('w') as f:
        for triple in positives:
            print(*triple, sep='\t', file=f)
    overlay(out)
    subprocess.run([*compiler, '-d', out / 'overlay', HERE / 'Transfer.java',
                    out / 'PredicateTheorems.java', out / 'IndexedAlternatives.java'], check=True, cwd=ROOT)
    scores = {}
    for unit in ('exercise', 'model'):
        labels = partition(folds, unit)
        keys, patterns, _ = donors(seed_text, expected, labels, templates)
        # An item with multiple donors always has another fold as a witness.
        with (out / 'donors').open('w') as f:
            for item, sources in {**keys, **patterns}.items():
                print(next(iter(sources)) if len(sources) == 1 else '*', item, sep='\t', file=f)
        print('Excluding exclusive seeds by', unit, file=sys.stderr, flush=True)
        subprocess.run([*java, str(out / 'overlay') + os.pathsep + cp, 'is.fivefivefive.CanDis.Transfer',
                        out / 'donors', out / 'jobs', out / unit, unit], check=True, cwd=ROOT)
        scores[unit] = (out / unit).read_text()
    return seed_text, scores


def partition(folds, unit):
    require(unit in ('exercise', 'model'), 'Unknown fold unit')
    if unit == 'exercise':
        return folds
    return {p: name.split('/')[0] for p, name in folds.items()}
