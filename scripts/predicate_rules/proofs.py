"""Rebuild and kernel-check the v3.8 whole-predicate Lean proofs offline.

Run python3 -B scripts/predicate_rules/proofs.py with Lean 4.36.0 installed.
The development ledger is used only to audit coverage of the statement index.
"""
import argparse
from collections import Counter
import csv
import gzip
import io
import json
from pathlib import Path
import re
import sys
from tempfile import TemporaryDirectory

if __package__:
    from . import audit_lean as audit
else:
    import audit_lean as audit


ROOT = Path(__file__).resolve().parents[2]
DOC = ROOT / "docs/predicate-rules"
GENERATED = DOC / "generated"
# The dictionary order is a topological ordering of the imports.
MODULES = dict(EscapeLaws=10, EscapeLawsV37=14, SideRules=27, RankedRules=232, MoreRules=271,
               ResidualLemmas=8, FiniteWalks=7, OrderedRules=3, OpenGraph=12, OpenLine=5,
               OpenTime=3, OpenSets=5, OpenCount=5, Countermodels=7, OpenCertificates=83,
               GeneralCount=10, PastPatterns=14, LaterTimeCounterexamples=21)
BATCHES = {f"Statements{i:05d}": min(72, 1158 - i) for i in range(0, 1158, 72)}
EMITTED = dict(BATCHES, Continuation=87, OrderedPairs=28, Products=2)
KEYED = dict(EMITTED, OpenCertificates=83)
ROLES = dict(RESIDUAL=1158, CONTINUATION=87, ORDERED=28, PRODUCT=2,
             OPEN_CERTIFICATE=76, FOUR_BIT_CERTIFICATE=3, WIDER_SAT=4)
HEADER = re.compile(r"^theorem r([a-f0-9]{64}) (.*?) := by", re.MULTILINE | re.DOTALL)


def sources():
    files = {}
    for folder, modules in ((DOC / "proofs", MODULES), (GENERATED, EMITTED)):
        paths = {m: folder / (m + ".lean") for m in modules}
        audit.require(set(folder.rglob("*.lean")) == set(paths.values()),
                      f"Unexpected source set in {folder}")
        for m, size in modules.items():
            code = paths[m].read_bytes().decode("utf-8")
            names = audit.source_check(m, code)
            audit.require(len(names) == size, f"Changed theorem inventory in {m}")
            files[m] = code
    return files


def namespace(module):
    return "Certified" if module in BATCHES or module == "Products" else module


def disposition(module, statement):
    if statement.startswith(": ∃ "):
        audit.require(module == "OpenCertificates" and " ↔\n    " not in statement,
                      "Unexpected countermodel")
        return "WIDER_SAT"
    audit.require(statement.count(" ↔\n    ") == 1, "Missing equivalence")
    if module == "OpenCertificates":
        if "CountEq " in statement or "BelowTwo " in statement:
            return "FOUR_BIT_CERTIFICATE"
        return "OPEN_CERTIFICATE"
    if module in BATCHES:
        return "RESIDUAL"
    return {"Continuation": "CONTINUATION", "OrderedPairs": "ORDERED", "Products": "PRODUCT"}[module]


def statement_index(files=None):
    """Index exact Lean headers, including premises. Refutations have basis WIDER_SAT."""
    if files is None:
        files = sources()
    index = {}
    for m, size in KEYED.items():
        pairs = HEADER.findall(files[m])
        audit.require(len(pairs) == size, f"Malformed statement headers in {m}")
        for key, statement in pairs:
            audit.require(key not in index and key == audit.digest(statement.encode()),
                          f"Repeated or incorrect theorem digest in {m}: {key}")
            index[key] = dict(module=m, namespace=namespace(m), basis=disposition(m, statement))
    audit.require(Counter(v["basis"] for v in index.values()) == ROLES, "Changed statement roles")
    return index


def at_time(statement):
    """Lift the evaluation time. The origin in a previous-state guard 0 < t stays fixed."""
    lifted, times = re.subn(r"\b0\b(?! < )", "k", statement)
    audit.require(times > 0 and lifted.startswith("{U : Type} "), "Missing temporal evaluation point")
    return lifted.replace("{U : Type}", "{U : Type} (k : Nat)", 1)


def later_time_refutations(files, guards):
    """Audit the negated universal statements separately from the permitted rewrites."""
    index = statement_index(files)
    headers = {key: s for m in KEYED for key, s in HEADER.findall(files[m])}
    rejected = set()
    pattern = re.compile(r"^theorem c([a-f0-9]{64}) (.*?) := by", re.MULTILINE | re.DOTALL)
    for key, negated in pattern.findall(files["LaterTimeCounterexamples"]):
        audit.require(key in index and key not in rejected and key not in guards and index[key]["basis"] in
                      {"RESIDUAL", "CONTINUATION", "OPEN_CERTIFICATE"}, "Unexpected temporal refutation " + key)
        parameters, proposition = at_time(headers[key]).split(" :\n", 1)
        expected = ": ¬ (∀ " + parameters + ",\n" + proposition + ")"
        audit.require(negated == expected, "Changed later-time refutation " + key)
        rejected.add(key)
    audit.require(len(rejected) == MODULES["LaterTimeCounterexamples"], "Incomplete temporal refutations")
    return sorted(rejected)


def generalizations(files):
    """Check lifted headers against their exact indexed originals and expose the new guards."""
    index = statement_index(files)
    headers = {key: s for m in KEYED for key, s in HEADER.findall(files[m])}
    result = {}
    for key, lifted in HEADER.findall(files["PastPatterns"]):
        audit.require(key in index and key not in result and index[key]["basis"] in
                      {"RESIDUAL", "CONTINUATION", "OPEN_CERTIFICATE"}, "Unexpected temporal law " + key)
        audit.require(lifted == at_time(headers[key]), "Changed temporal generalization " + key)
        result[key] = "ANY_TIME"
    # Reconstruct rather than guess the guard from the count syntax. Signed
    # comparison to 2 requires three bits even when a row has no elements.
    arithmetic = {
        "workerCover": ("31ef12d023a6620039ec61c269155676d98248308e877646a2ac9dc3ef1411a7", "0 < w"),
        "workstationLine": ("86b7ef3655fe32fb79aca29e1bed5447895663a59b674019af185b70e90f2e8b", "0 < w"),
        "functionalLink": ("380e694e4c7ed61e0c44ce0e8daa22c0b17d01958ba24cef58d613302312ac97", "3 ≤ w"),
    }
    for name, (key, guard) in arithmetic.items():
        audit.require(key in index and index[key]["basis"] == "FOUR_BIT_CERTIFICATE",
                      "Missing indexed count law " + name)
        expected = headers[key].replace("{U : Type}", "{U : Type} (w : Nat) (hw : " + guard + ")", 1)
        expected = expected.replace("(CountEq ", "(CountEq w ").replace("(BelowTwo ", "(BelowTwo w ")
        actual = re.findall(r"^theorem " + name + r" (.*?) := by", files["GeneralCount"], re.M | re.S)
        audit.require(actual == [expected], "Changed count generalization " + name)
        result[key] = "POSITIVE_WIDTH" if guard == "0 < w" else "WIDTH_AT_LEAST_THREE"
    audit.require(Counter(result.values()) == dict(ANY_TIME=12, POSITIVE_WIDTH=2, WIDTH_AT_LEAST_THREE=1),
                  "Incomplete generalization inventory")
    return result


def check_ledger(index):
    table = gzip.decompress((DOC / "development.csv.gz").read_bytes())
    audit.require(audit.digest(table) == "153247ca41373a2f1d17585f43df2debcb10647ce8dd6a3fd111ea3148ee01d8",
                  "Changed development ledger")
    counts, seen = Counter(), set()
    for row in csv.DictReader(io.StringIO(table.decode())):
        key = row["rule_or_schema"]
        if not re.fullmatch("[a-f0-9]{64}", key):
            continue
        audit.require(index[key]["basis"] == row["basis"], "Wrong use of theorem " + key)
        counts[row["basis"]] += 1
        seen.add(key)
    audit.require(seen == index.keys() and counts == dict(RESIDUAL=2908, CONTINUATION=246, ORDERED=81,
                  PRODUCT=6, OPEN_CERTIFICATE=96, FOUR_BIT_CERTIFICATE=3, WIDER_SAT=7),
                  "Incomplete theorem coverage")


def rebuild(out, files):
    toolchain = audit.run(["lean", "--version"], out).strip()
    audit.require(toolchain.startswith("Lean (version 4.36.0,"), toolchain)
    for m, code in files.items():
        print("Checking", m, file=sys.stderr, flush=True)
        (out / (m + ".lean")).write_bytes(code.encode())
        diagnostics = audit.run(["lean", "-j1", "-DwarningAsError=true", "-o",
                                 m + ".olean", m + ".lean"], out)
        audit.require(not diagnostics, diagnostics[:1000])
        replay = audit.run(["leanchecker", "-v", m], out)
        audit.require(replay.strip() == "replaying " + m, replay[:500])
    inventory = audit.inspect(out, files)
    stats = {}
    for m, decls in inventory.items():
        names = audit.source_check(m, files[m])
        for n in names:
            audit.require(decls[namespace(m) + "." + n][0] == "theorem", f"Missing theorem {m}.{n}")
        stats[m] = dict(source_sha256=audit.digest(files[m].encode()),
                        inventory_sha256=audit.digest(json.dumps(decls, sort_keys=True).encode()),
                        declarations=len(decls), named_theorems=len(names),
                        runtime_helpers=sorted(k for k, v in decls.items() if v[0] == "unsafe"),
                        axiom_union=sorted({a for _, deps in decls.values() for a in deps}))
    guards = generalizations(files)
    return dict(lean="4.36.0", modules=stats, kernel_replay=True,
                named_theorems=sum(s["named_theorems"] for s in stats.values()),
                declarations=sum(s["declarations"] for s in stats.values()),
                statement_counts=ROLES, generalizations=guards,
                later_time_refutations=later_time_refutations(files, guards),
                allowed_axioms=sorted(audit.ALLOWED),
                compiled_negative_controls=2, source_negative_controls=5)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--report", action="store_true", help="emit the full declaration audit")
    args = parser.parse_args()
    files = sources()
    expected = json.loads((GENERATED / "audit.json").read_bytes())
    audit.require({m: audit.digest(code.encode()) for m, code in files.items()} ==
                  {m: v["source_sha256"] for m, v in expected["modules"].items()},
                  "Proof sources differ from the audit")
    check_ledger(statement_index(files))
    guards = generalizations(files)
    audit.require(guards == expected["generalizations"], "Changed generalization guards")
    audit.require(later_time_refutations(files, guards) == expected["later_time_refutations"],
                  "Changed temporal refutations")
    with TemporaryDirectory(prefix="predicate-controls-") as tmp:
        audit.controls(Path(tmp))
    with TemporaryDirectory(prefix="predicate-lean-") as tmp:
        receipt = rebuild(Path(tmp), files)
    audit.require(files == sources(), "Proof inputs changed during verification")
    audit.require(receipt == expected, "Different declarations or proof inputs")
    if args.report:
        print(json.dumps(receipt, indent=2, sort_keys=True))
    else:
        print(f"Verified {len(files)} Lean modules, {receipt['named_theorems']} named theorems and "
              f"{receipt['declarations']} declarations. Checked 1,354 equivalence headers, "
              f"{len(receipt['generalizations'])} generalizations, 4 indexed countermodels "
              f"and {len(receipt['later_time_refutations'])} later-time refutations.")


if __name__ == "__main__":
    main()
