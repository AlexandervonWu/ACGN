"""Exercise reference keys, transitive components, singletons and incompatible command contexts.

Run python3 -B scripts/predicate_rules/test_pool_forms.py CLASSES with compiled Java classes.
"""
import csv
import hashlib
import itertools
import json
from pathlib import Path
import shutil
import subprocess
import sys
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parents[2]


def fixture(source):
    # Keep the original pool fixture membership after corpus corrections.
    with (ROOT / "docs/predicate-rules/reclassified.csv").open() as ledger:
        moves = {r["old_path"]:r["new_path"] for r in csv.DictReader(ledger)}
    for name in ("classroom_fol/correct/26zQNscBsyC5uxWLb_inv15.als",
                 "classroom_fol/correct/CtBnAWQniM2NLmKmp_inv15.als",
                 "classroom_fol/both/4J8sS2Kr8KrhgsN6R_inv4.als",
                 "productionLineNew/correct/2CoQSBgZaxqHQj4xN_inv4.als",
                 "productionLineNew/correct/2EbtAyho6Cz2PfkEC_inv4.als",
                 "productionLineNew/correct/3aivCTtKu8GFbMfFP_inv4.als",
                 "productionLineNew/correct/4nHmS6XbFhhamgofv_inv4.als"):
        target = source / name
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(ROOT / "classified-data" / moves.get(name,name), target)
    # The two pools have identical formulas. One member has a different
    # command in the second pool, so even the compatible subset gets no key.
    for problem in ("same", "missing"):
        directory = source / problem / "correct"
        directory.mkdir(parents=True)
        for i, body in enumerate(("#A > 0", "not no A", "some A and some A")):
            scope = 4 if problem == "missing" and i == 2 else 3
            (directory / f"abc{i}_inv1.als").write_text(
                f"sig A {{}}\npred inv1 {{\n {body}\n}}\npred inv1c {{\n some A\n}}\n"
                f"check correct {{ inv1 iff inv1c }} for {scope}\n")


def components(names, pairs, level):
    groups = {name: {name} for name in names}
    for pair in pairs:
        if pair["structuralZero"] or (level and pair["structuralRules"]) or (level == 2 and pair.get("rules")):
            merged = groups[pair["left"]] | groups[pair["right"]]
            for name in merged:
                groups[name] = merged
    return {frozenset(group) for group in groups.values()}


def check(output):
    index = json.loads((output / "index.json").read_bytes())
    counts = json.loads((output / index["defaultCorrectPoolCounts"]).read_bytes())
    forms = list(map(json.loads, (output / index["defaultCorrectPoolForms"]).read_text().splitlines()))
    edges = list(map(json.loads, (output / index["defaultCorrectPoolComparisons"]).read_text().splitlines()))
    assert counts["commandScopedComponents"] is None
    assert len(forms) == counts["normalizedStructuralClasses"]
    assert any(len(form["structuralMembers"]) > 1 for form in forms)
    assert any(not p["equivalent"] and p["leftCanonicalKey"] is not None
               and p["leftCanonicalKey"] == p["rightCanonicalKey"] for p in edges)
    assert any(p["structuralRules"] for p in edges)
    assert any(pool["references"] == 1 for pool in counts["pools"])
    for pool in counts["pools"]:
        def local(row):
            return all(row[k] == pool[k] for k in ("questionSet", "invariantId"))

        records = list(filter(local, forms))
        pairs = list(filter(local, edges))
        assert len(records) == len({r["digest"] for r in records}) == pool["normalizedStructuralClasses"]
        members = {m["name"]: m for r in records for m in r["structuralMembers"]}
        assert len(members) == pool["references"]
        assert len(pairs) == pool["pairs"]
        assert {frozenset((p["left"], p["right"])) for p in pairs} == {
            frozenset(pair) for pair in itertools.combinations(members, 2)}
        assert len(components(members, pairs, 0)) == pool["structuralClasses"]
        for rep in records:
            assert hashlib.sha256(rep["stableForm"].encode()).hexdigest() == rep["digest"]
            assert rep["structuralMembers"]
        for level, prefix, field in ((1, "Structural", "normalizedStructuralClasses"),
                                     (2, "Canonical", "commandScopedComponents")):
            blocked = level == 2 and pool["noCommonCommand"] > 0
            classes, keys = set(), {}
            for rep in records:
                group = rep[prefix.lower() + "Members"]
                if not group:
                    continue
                assert min((m["size"], m["digest"]) for m in group) == (rep["size"], rep["digest"])
                names = frozenset(m["name"] for m in group)
                assert rep["representative"] in names
                classes.add(names)
                for m in group:
                    assert m["name"] not in keys and m == members[m["name"]]
                    keys[m["name"]] = rep["digest"]
            if blocked:
                assert not keys and pool[field] is None
            else:
                assert classes == components(members, pairs, level) and len(classes) == pool[field]
            for pair in pairs:
                assert isinstance(pair["structuralRules"], list)
                assert pair["equivalent"] == bool(pair["structuralZero"] or pair.get("rules"))
                for side in ("left", "right"):
                    assert members[pair[side]]["source"] == pair[side + "Source"]
                    assert pair[side + prefix + "Key"] == (None if blocked else keys[pair[side]])


if __name__ == "__main__":
    with TemporaryDirectory(prefix="pool-forms-") as directory:
        source, output = Path(directory) / "input", Path(directory) / "output"
        fixture(source)
        subprocess.run(["java", "-ea", "-Xmx1g", "-Dorg.slf4j.simpleLogger.defaultLogLevel=warn",
                        "-cp", f"{sys.argv[1]}:{ROOT}/lib/*", "is.fivefivefive.CanDis.Alloy4FunAugmenter",
                        source, output, "--threads", "1", "--skip-rewards"], check=True)
        check(output)
    print("Verified pooled representative forms, guards and endpoint keys")
