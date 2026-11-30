import hashlib,json,subprocess,sys
from pathlib import Path
old="66ab1b4933e8217ef4645cfa49c7b9b627a84bf6"
new="b35202f2d84f64f12f9bc03e1992265304151d40"
out=Path(sys.argv[2]).resolve() if len(sys.argv)>2 else Path(__file__).resolve().parent
repo=Path(sys.argv[1]).resolve()
def git(*args):return subprocess.check_output(["git","-C",repo,*args])
prefix="src/is/fivefivefive/CanDis/"
runtime=[prefix+p+".java" for p in ("core/CanonicalDistance","core/SourceDependencyScope","metric/QuotientRepairDistance")]
support=[prefix+p+".java" for p in ("Canonical","Alloy4FunAugmenter","CanonicalAlloyPipeline","core/FastGroupedDeclarationOrbit","core/FastPaidDeclarationAlignment","core/GuardedDomainCarriers","core/NormalForm","metric/RepairProjection","metric/RepairView")]
changed=git("diff","--name-only",old,new,"--","src").decode().splitlines()
expected=set(runtime)|{prefix+p+".java" for p in ("DependentDeclarationScopeTest","LocalOwnerTraceTest","NativeOperationComparison")}
if set(changed)!=expected:raise ValueError(changed)
patch=git("diff","--no-ext-diff","--full-index","--no-color",old,new,"--",*runtime)
(out/"scalar-source.diff").write_bytes(patch)
rows={}
for name in sorted(set(changed+support)):
    rows[name]={commit:git("rev-parse",commit+":"+name).decode().strip() for commit in (old,new)}
    if name in support and len(set(rows[name].values()))!=1:raise ValueError(name)
data={"v45":old,"v46":new,"changedSource":changed,"scalarProductionFiles":runtime,
      "scalarPatchSha256":hashlib.sha256(patch).hexdigest(),"gitBlobIds":rows,
      "trees":{commit:{p:git("rev-parse",commit+":"+p).decode().strip() for p in ("src","lib","classified-data")} for commit in (old,new)}}
(out/"source-index.json").write_text(json.dumps(data,indent=2,sort_keys=True)+"\n")
