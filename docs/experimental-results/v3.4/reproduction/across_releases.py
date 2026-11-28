"""Bind the same-source, cross-release program comparison to the two within-run native archives."""
import csv
import hashlib
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

COMPARER = "485997e053bd92d786d44e33bcd1c6e870d2a511b7a2cf9595f172158c5bc7ca"
EXPECTED_TEMPORAL_SCHEMA = "acgn-v34-native-temporal-occurrence-comparison-v1"


def need(value, message):
    if not value:
        raise ValueError(message)


def load(path):
    return json.loads(path.read_bytes())


def sha(path):
    h=hashlib.sha256()
    with path.open("rb") as stream:
        for block in iter(lambda:stream.read(1<<20),b""):
            h.update(block)
    return h.hexdigest()


def inspect(repo, release, replay=False):
    root=repo/"docs/experimental-results/exhaustive-ranking-replay"
    before_dir=root/"repaired"
    before=load(before_dir/"summary.json")
    after_dir=release/"independent/native"
    after=load(after_dir/"summary.json")
    receipt=load(release/"run-receipt.json")
    need(before["status"]==after["status"]=="VERIFIED" and before["nonconforming"]==after["nonconforming"]==0,"Ineligible native archive")
    need(after["sourceRunId"]==receipt["runId"] and after["measuredCommit"]==receipt["git"]["commit"] and after["measuredJarSha256"]==receipt["experimentJar"]["sha256"],"Wrong release JAR")
    need(before["measuredCommit"]==load(root/"headlines.json")["measuredCommit"],"Wrong prior commit")
    compared=release/"independent/native-comparison"
    need(compared.is_dir(),"Missing signed cross-release comparison from the composed independent bundle")
    raw=load(compared/"summary.json")
    need(sha(compared/"compare.py")==COMPARER,"Changed registered cross-release comparator")
    need(raw["status"]=="VERIFIED_SOURCE_BINDING" and raw["priorSummarySha256"]==sha(before_dir/"summary.json") and raw["freshSummarySha256"]==sha(after_dir/"summary.json"),"Cross-release native archive identity")
    unchanged,different=raw["rawOrderedEqual"],raw["rawOrderedDifferent"]
    need(raw["rows"]==unchanged+different==before["rows"]==after["rows"]==raw["freshWithinRunMatched"]==after["checkedOrderedNativeWitnesses"],"Incomplete ordinal pairing")
    need(raw["nativeRunId"]==after["candidateRunId"] and sha(compared/"differences.csv")==raw["differenceRowsSha256"] and sum(raw["differencesByCategory"].values())==different,"Raw difference record")
    with (compared/"differences.csv").open(newline="") as f:
        details=list(csv.DictReader(f))
    need(len(details)==different,"Incomplete cross-release difference table")
    if replay:
        with tempfile.TemporaryDirectory() as temp:
            subprocess.run([sys.executable,"-B",str(compared/"compare.py"),str(repo),str(after_dir),temp],check=True)
            temp=Path(temp)
            need(sha(temp/"summary.json")==sha(compared/"summary.json") and sha(temp/"differences.csv")==sha(compared/"differences.csv"),"Cross-release source and ordinal replay failed")
    result=dict(rows=raw["rows"],literalProgramCommitmentsEqual=unchanged,literalProgramCommitmentsDifferent=different,
                differenceCategories=raw["differencesByCategory"],priorCommit=before["measuredCommit"],priorJarSha256=before["measuredJarSha256"],
                freshCommit=after["measuredCommit"],freshJarSha256=after["measuredJarSha256"],freshNativeRunId=after["candidateRunId"],
                priorNativeSummarySha256=raw["priorSummarySha256"],freshNativeSummarySha256=raw["freshSummarySha256"],
                sourceComparisonSha256=sha(compared/"summary.json"),differenceRowsSha256=raw["differenceRowsSha256"],
                table=(compared.relative_to(release)/"differences.csv").as_posix(),comparison=(compared.relative_to(release)/"summary.json").as_posix())
    eligible=[d for d in (compared/"verified-temporal",release/"temporal-analysis/verified-temporal") if d.is_dir()]
    need(len(eligible)<=1,"Duplicate temporal reconstruction packages")
    if not eligible:
        need(not different,"Changed cross-release commitments require source-bound explanation")
        return result
    path=eligible[0]
    t=load(path/"summary.json")
    need(t["schema"]==EXPECTED_TEMPORAL_SCHEMA and t["status"]=="VERIFIED","Incomplete cross-release explanation")
    need(t["comparisonSummarySha256"]==result["sourceComparisonSha256"] and t["differenceRowsSha256"]==result["differenceRowsSha256"] and t["priorSummarySha256"]==raw["priorSummarySha256"] and t["freshSummarySha256"]==raw["freshSummarySha256"],"Unbound temporal difference explanation")
    need(t["fiveStageRunId"]==receipt["runId"] and t["nativeRunId"]==after["candidateRunId"] and t["measuredCommit"]==after["measuredCommit"] and t["jarSha256"]==after["measuredJarSha256"],"Wrong source for temporal evidence")
    need(t["rows"]==raw["rows"] and t["literalRawEqual"]==unchanged and t["literalRawDifferent"]==t["exactFreshAndPriorReconstructions"]==different and t["unexplainedDifferences"]==0,"Temporal preimages leave unexplained changes")
    for file,field in (("offsets.json","offsetRecordsSha256"),("fresh-cold-receipts.zip","freshColdReceiptsSha256"),("verify.py","verifierSha256")):
        need(t[field]==sha(path/file),"Temporal reconstruction digest for "+file)
    if replay:
        subprocess.run([sys.executable,"-B",str(path/"verify.py"),"--repo",str(repo),"--archive",str(after_dir),"--comparison",str(compared),"--package",str(path)],check=True)
    result.update(reconstructedTemporalLabelDifferences=different,unexplainedDifferences=0,temporalEvidence=(path.relative_to(release)/"README.md").as_posix(),temporalSummarySha256=sha(path/"summary.json"))
    return result


def stage(repo,release,temporal):
    need((release/"independent/native-comparison/summary.json").is_file(),"Cross-release source comparison has not closed")
    need(not (release/"independent/native-comparison/verified-temporal").exists(),"Keep the verified temporal evidence in its separate signed package")
    if temporal:
        shutil.copytree(temporal,release/"temporal-analysis/verified-temporal")
    return inspect(repo,release,replay=True)
