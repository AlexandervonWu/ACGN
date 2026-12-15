"""Validate identifiers emitted by the measured engines against the registered version boundary."""
import json
import re
from pathlib import Path

ARMS = ('raw-egraph', 'raw-egraph-debruijn', 'java-egglog', 'java-egglog-debruijn',
        'slotted-egraph', 'canonical', 'typed-slotted-port-egraph')
SLOTS = ('slotted-egraph', 'slotted-egraph-typed')


def verify(art, pins):
    for name, fields in (
        ('distance_results/diagnostic-operations-distances.json',
         ('canonicalPipelineVersion', 'fastRewriteMetricVersion', 'quotientMetricVersion')),
        ('alloy4fun-augmented/index.json', ('canonicalPipelineVersion', 'quotientMetricVersion')),
    ):
        with (art / name).open('rb') as stream:
            header = stream.read(4096).decode()
        for field in fields:
            matches = re.findall(r'^  "' + field + r'": "([^"]+)",?$', header, re.M)
            if matches != [pins[field]]:
                raise ValueError(f'{name} has unexpected {field}: {matches}')
    count = 0
    for subdir, arms in (('egraph_ablation', ARMS), ('capability_benchmark/arms', ARMS),
                         ('slot-typing-natural', SLOTS)):
        for arm in arms:
            path = art / subdir / arm / 'manifest.json'
            obj = json.loads(path.read_bytes())
            engine = obj['engine']
            if obj['ruleSetVersion'] != pins['ruleSetVersion']:
                raise ValueError(f'{path} has unexpected shared rule set')
            if arm == 'typed-slotted-port-egraph':
                if engine['ruleSetId'] != 'canonical-alloy-signature-v10' or any(
                    engine[field] != pins[field] for field in ('canonicalPipelineVersion', 'quotientMetricVersion')
                ):
                    raise ValueError(f'{path} has unexpected production engine')
            elif engine['ruleSetId'] != pins['ruleSetVersion']:
                raise ValueError(f'{path} has unexpected baseline engine')
            count += 1
    return {'diagnosticHeaders': 2, 'armManifests': count, **pins}


def verify_jar(jar, pins):
    """Check the exact executable's compiled, version-bearing producer classes prior to admission."""
    from zipfile import ZipFile
    fields = {
        'augmentation/CommandComparison': ('comparisonVersion',),
        'CanonicalAlloyPipeline': ('canonicalPipelineVersion',),
        'core/CanonicalDistance': ('fastRewriteMetricVersion',),
        'metric/QuotientRepairDistance': ('quotientMetricVersion',),
        'core/egraph/AlloyRewriteSystem': ('ruleSetVersion',),
    }
    with ZipFile(jar) as archive:
        for name, names in fields.items():
            data = archive.read('is/fivefivefive/CanDis/' + name + '.class')
            for field in names:
                value = pins[field].encode()
                # Each version is an entire JVM CONSTANT_Utf8 entry.
                entry = b'\x01' + len(value).to_bytes(2, 'big') + value
                if entry not in data:
                    raise ValueError(f'{name} does not declare expected {field}')
