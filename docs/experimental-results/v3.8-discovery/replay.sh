#!/usr/bin/env bash
# From the repository root. Requires the measured release JAR and its dependencies.
set -euo pipefail
here=docs/experimental-results/v3.8-discovery
out=$(mktemp -d)
trap 'rm -rf -- "$out"' EXIT
jar=${1:?supply the release acgn-experiments.jar}
deps=(lib/{AlloyASG-Release,slf4j-simple-2.0.20,commons-cli-1.11.0,json-java,slf4j-api-2.0.20,AlloyParser,AlloyASG,alloy}.jar)
cp_arg="$jar:$(IFS=:; echo "${deps[*]}")"
echo "c778e589a6a52d4afb44ac472c15ca24a5768542abfab2d557384a010351f0ce  $jar" | sha256sum -c -
python3 -B - "$out" "${deps[@]}" <<'PY'
import csv, gzip, hashlib, json, pathlib, sys
P = pathlib.Path
out = P(sys.argv[1])
def pin(file, expected):
    data = P(file).read_bytes()
    if hashlib.sha256(data).hexdigest() != expected:
        raise SystemExit(f"Changed input {file}")
    return data
libs = json.loads(pin('lib/dependencies.json', 'f322366cf73dcd8ba1b65fe585c5748ae2007e65b893a75ee830bcf03be0a4a8'))
for lib in sys.argv[2:]:
    pin(lib, libs[P(lib).name]['sha256'])
corpus = P('classified-data')
digest = hashlib.sha256()
for path in sorted(corpus.rglob('*.als'), key=lambda p: p.as_posix()):
    digest.update(path.relative_to(corpus).as_posix().encode() + b'\0' + path.read_bytes() + b'\xff')
if digest.hexdigest() != '12443944f3545e4dc1fa49d5ad27017541a40a13a713d7a21b32088a72446af3':
    raise SystemExit('Expected the corrected v3.8 corpus')
ledger = 'docs/experimental-results/v3.8/headline/ablation-distances.csv.gz'
pin(ledger, '5ff0e42ad061e2dc280d84ac9af264b43e5df4814288d3e9a5b3afa4a1a967b3')
with gzip.open(ledger, 'rt') as f, (out / 'inputs').open('w') as g:
    for r in csv.DictReader(f):
        print(r['path'], r['left'], r['right'], sep='\t', file=g)
# Compile a single overlay in a separate directory. Suppress the indexed
# proposals, their proof admission, and the independent joint-edge lookup.
src = 'src/is/fivefivefive/CanDis/augmentation/rules/PredicateNormalizer.java'
text = pin(src, '121cde4a0327409052cadf0ffc64700a982471139c2aea3bcdd7e69c065f1d70').decode()
text = text.replace('IndexedAlternatives.candidates(m,term)', 'List.<FormulaShape>of()')
text = text.replace('proofs.addAll(PredicateTheorems.atRoot(m,left.getBody(),right.getBody(),profile.bitwidth()>0));', '')
text = text.replace('PredicateTheorems.atRoot(m,expr,body,profile.bitwidth()>0)', 'List.of()')
if 'PredicateTheorems' in text or 'IndexedAlternatives' in text:
    raise SystemExit('Unaccounted indexed path')
(out / 'PredicateNormalizer.java').write_text(text)
PY
javac --release 17 -proc:none -cp "$cp_arg" -d "$out/driver" "$here/RuleTiers.java"
javac --release 17 -proc:none -cp "$cp_arg" -d "$out/overlay" "$out/PredicateNormalizer.java"
args=(-ea -Xmx6g -XX:ActiveProcessorCount=16 -Dorg.slf4j.simpleLogger.defaultLogLevel=warn)
main=is.fivefivefive.CanDis.RuleTiers
java "${args[@]}" -cp "$out/overlay:$out/driver:$cp_arg" "$main" "$out/inputs" "$out/middle" middle
java "${args[@]}" -cp "$out/driver:$cp_arg" "$main" "$out/inputs" "$out/full" full
python3 -B "$here/tiers.py" --replay "$out/middle" "$out/full" "${@:2}"
