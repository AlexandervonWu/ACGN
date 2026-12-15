"""Recount reference links and restrict existing rankings to fixed representatives.

Build partitions within each invariant before excluding query-specific AST identities.
A proof counts as an additional link only if the direct scalar score was positive.
Rankings use actual catalog entries, with no rescoring or synthetic endpoints.
"""
import argparse
from collections import Counter, defaultdict
import csv
import gzip
import hashlib
from itertools import combinations
import json
from math import comb
from pathlib import Path

HERE = Path(__file__).resolve().parent
HEAD = HERE.parent / "headline"
SCALARS = HERE.parent / "reference-scalars"
ORACLE = HERE / "oracle.tsv"
SUMMARY = HERE / "summary.json"


def require(condition, reason):
    if not condition:
        raise ValueError(reason)


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def rows(name):
    path = HEAD / name
    with (gzip.open if name.endswith(".gz") else open)(path, "rt", encoding="utf-8", newline="") as f:
        yield from (map(json.loads, f) if ".jsonl" in name else csv.DictReader(f))


def pool(row):
    return row["questionSet"], row["invariantId"]


def group_by(ids, key):
    groups = defaultdict(list)
    for i in ids:
        groups[key(i)].append(i)
    return list(groups.values())


def components(ids, edges):
    parent = {i: i for i in ids}

    def root(i):
        while parent[i] != i:
            parent[i] = parent[parent[i]]
            i = parent[i]
        return i

    for a, b in edges:
        parent[root(a)] = root(b)
    return group_by(ids, root)


def read_forms(aliases):
    """Equal sizes and digests retain the first entry in catalog order."""
    order, assigned = {}, {}
    for form in rows("correct-pool-forms.jsonl.gz"):
        g, digest = pool(form), form["digest"]
        require(hashlib.sha256(form["stableForm"].encode()).hexdigest() == digest, "Changed shared form")
        members = {}
        for member in form["structuralMembers"]:
            i = aliases[g, member["source"], member["name"]]
            require(i not in order, "Repeated member")
            order[i] = member["size"], member["digest"], i
            assigned[i] = digest
            members[i] = member["name"]
        best = min(members, key=order.get)
        require(order[best][:2] == (form["size"], digest) and members[best] == form["representative"],
                "Unexpected shared representative")
    require(order.keys() == set(aliases.values()), "Incomplete membership")
    return order, assigned


def read_links(aliases, oracle_ids, parity):
    """Match both scalar ledgers by unordered IDs, independently of their row order."""
    scalar = json.loads((SCALARS / "summary.json").read_bytes())
    require(scalar["status"] == "VERIFIED" and scalar["producer"]["runId"] == parity["runId"]
            and scalar["producer"]["decisions"] == sha(HEAD / "correct-pool-pairs.jsonl.gz")
            and scalar["producer"]["parity"] == sha(HEAD / "ranking-score-parity.json")
            and scalar["scoresSha256"] == sha(SCALARS / "scores.tsv.gz"), "Unbound reference scores")
    scores = {}
    with gzip.open(SCALARS / "scores.tsv.gz", "rt") as f:
        for a, b, fast, certified in (map(int, line.split("\t")) for line in f):
            key = min(a, b), max(a, b)
            require(key not in scores and fast == certified >= 0, f"Invalid scalar pair {key}")
            scores[key] = fast

    oracle = {}
    with ORACLE.open() as f:
        for a, b, fast, certified, proof in (map(int, line.split("\t")) for line in f):
            require(a < b and (a, b) not in oracle and fast == certified == scores[a, b]
                    and proof in (0, 1) and (fast > 0 or not proof), f"Invalid oracle pair {a}, {b}")
            oracle[a, b] = bool(proof)

    decisions = defaultdict(dict)
    rule_matches = 0
    for row in rows("correct-pool-pairs.jsonl.gz"):
        g = pool(row)
        pair = tuple(sorted(aliases[g, row[s + "Source"], row[s]] for s in ("left", "right")))
        zero = scores.pop(pair) == 0
        require(row["structuralZero"] is zero and isinstance(row["structuralRules"], list),
                f"Inconsistent pair decision {pair}")
        rule_matches += bool(row["structuralRules"])
        proof = not zero and bool(row["structuralRules"])
        if oracle_ids[g] in pair:
            require(oracle.pop(pair) == proof, f"Different oracle proof status {pair}")
        decisions[g][pair] = zero, proof
    require(not scores and not oracle, "Extra reference or oracle scores")
    return decisions, rule_matches


def link_counts(ids, edges):
    zeros = {pair for pair, (zero, _) in edges.items() if zero}
    links = {pair for pair, (zero, proof) in edges.items() if zero or proof}
    first, shared = components(ids, zeros), components(ids, links)
    counts = dict(pairs=len(edges), structuralZeros=len(zeros), positive=len(edges) - len(zeros),
                  modelProofs=len(links) - len(zeros), links=len(links),
                  zeroClosureOnly=sum(comb(len(c), 2) for c in first) - len(zeros),
                  closureOnly=sum(comb(len(c), 2) for c in shared) - len(links))
    return counts, first, shared


def pool_analysis(pools, oracle_ids, decisions, order, assigned):
    counts = {pool(r): r for r in rows("correct-pools.csv")}
    classes, report = {}, []
    for g, ids in sorted(pools.items()):
        edges = decisions[g]
        require(edges.keys() == set(combinations(ids, 2)), f"Incomplete pool {g}")
        star = {pair: status for pair, status in edges.items() if oracle_ids[g] in pair}
        full, zero, shared = link_counts(ids, edges)
        oracle, _, connected = link_counts(ids, star)
        require(len(star) == len(ids) - 1 and len(shared) == len(connected) == 1
                and len({assigned[i] for i in ids}) == 1, f"Disconnected pool {g}")
        require(len(ids) == int(counts[g]["references"]) and len(zero) == int(counts[g]["structuralClasses"])
                and len(shared) == int(counts[g]["normalizedStructuralClasses"]), f"Component drift {g}")
        groups = dict(ownDigest=group_by(ids, lambda i: order[i][1]), zeroComponent=zero, sharedClass=shared)
        classes[g] = {k: [sorted(c, key=order.get) for c in v] for k, v in groups.items()}
        # A symmetric zero relation is transitive exactly when every component is a clique.
        report.append(dict(questionSet=g[0], invariantId=g[1], references=len(ids),
                           **{k: len(v) for k, v in groups.items()}, nontransitive=full["zeroClosureOnly"] > 0,
                           exhaustive=full, oracle=oracle))
    return classes, report


def restrict(groups, values, best, stats):
    """Apply preselected aliases. Separately count a first-eligible fallback in each class."""
    eligible = [[i for i in group if i in values] for group in groups]
    fixed = [values[group[0]] for group in groups if group[0] in values]
    fallback = [values[group[0]] for group in eligible if group]
    changed = sum(len({values[i] for i in group}) > 1 for group in eligible)
    stats["queriesWithMultiMemberClass"] += any(len(group) > 1 for group in eligible)
    stats["variableQueries"] += changed > 0
    stats["variableQueryClasses"] += changed
    stats["missingFixedAliases"] += len(groups) - len(fixed)
    stats["incompleteFixedQueries"] += len(groups) != len(fixed)
    stats["unavailableQueries"] += not fixed
    stats["fixedScores"] += len(fixed)
    stats["fallbackScores"] += len(fallback)
    stats["fallbackIncreases"] += min(fallback) > best
    stats["fallbackSum"] += min(fallback)
    if fixed:
        nearest = min(fixed)
        stats["fixedSum"] += nearest
        stats["baselineSumForFixed"] += best
        stats["fixedIncreases"] += nearest > best
        stats["fixedIncreaseSum"] += nearest - best
        stats["fixedIncreaseMax"] = max(stats["fixedIncreaseMax"], nearest - best)
        stats["fixedLoseRadius10"] += best <= 10 < nearest
    return changed > 0, bool(fixed) and min(fixed) > best


def rankings(pools, aliases, decisions, classes, parity):
    excluded = defaultdict(set)
    for r in rows("ast-identical-cross-file.csv"):
        excluded[r["incorrectPath"]].add(aliases[pool(r), r["referenceSource"], r["referenceName"]])
    sources = {r["path"]: (r["path"].split("/")[0], r["left"])
               for r in rows("paired-comparisons.jsonl.gz") if r["status"] != "CORRECT"}
    require(excluded.keys() <= sources.keys() and len(sources) == parity["incorrectModels"]
            and sum(map(len, excluded.values())) == parity["astIdenticalExclusions"], "Wrong query universe")
    stats = {k: Counter(classes=sum(len(c[k]) for c in classes.values()),
                        oneClassPools=sum(len(c[k]) == 1 for c in classes.values()))
             for k in ("ownDigest", "zeroComponent", "sharedClass")}
    variable, increased = defaultdict(set), defaultdict(set)
    available = {g: set(ids) for g, ids in pools.items()}
    queries, hits = Counter(), Counter()
    scores = total = conflict = 0
    for (path, ids, fast, certified), row in zip(rows("ranking-scores.jsonl.gz"),
                                                rows("nearest-distances.csv.gz"), strict=True):
        g = sources.pop(path)
        require(path == row["path"] and ids == sorted(set(pools[g]) - excluded.get(path, set()))
                and len(fast) == len(ids) > 0 and fast == certified, f"Invalid ranking {path}")
        best = min(fast)
        require(best > 0 and best == int(row["canonicalDistance"]), f"Wrong nearest score {path}")
        scores += len(ids)
        total += best
        values = dict(zip(ids, fast))
        queries[g] += 1
        available[g].intersection_update(ids)
        hits.update(i for i in ids if values[i] == best)
        if len(set(fast)) > 1:
            conflict += any(zero and a in values and b in values and values[a] != values[b]
                            for (a, b), (zero, _) in decisions[g].items())
        for key, groups in classes[g].items():
            varies, rises = restrict(groups, values, best, stats[key])
            if varies:
                variable[key].add(g)
            if rises:
                increased[key].add(g)
    require(not sources and scores == parity["referenceScores"], "Missing ranking records")
    for k, counts in stats.items():
        counts.update(variablePools=len(variable[k]), increasedPools=len(increased[k]))
    # Even in hindsight, one fixed reference must be eligible for every query in its pool.
    losses = [n - max(hits[i] for i in available[g]) for g, n in queries.items()]
    stats["sharedClass"].update(bestPossibleFixedIncreases=sum(losses),
                                poolsWithUnavoidableIncreases=sum(n > 0 for n in losses))
    return dict(queries=sum(queries.values()), scores=scores, nearestSum=total,
                directZeroConflictQueries=conflict, partitions=stats, excludedQueries=len(excluded),
                excludedPairs=parity["astIdenticalExclusions"])


def measure():
    inventory = {n: d for d, n in (s.split("  ", 1) for s in (HEAD / "HEADLINE-SHA256SUMS").read_text().splitlines())}
    for name in ("ranking-score-parity.json", "correct-pool-forms.jsonl.gz", "correct-pools.csv",
                 "correct-pool-pairs.jsonl.gz", "inputs/references.jsonl.gz", "ast-identical-cross-file.csv",
                 "paired-comparisons.jsonl.gz", "ranking-scores.jsonl.gz", "nearest-distances.csv.gz"):
        require(sha(HEAD / name) == inventory[name], f"Changed compact input {name}")
    parity = json.loads((HEAD / "ranking-score-parity.json").read_bytes())
    pools, aliases, oracle_ids = defaultdict(list), {}, {}
    for i, row in enumerate(rows("inputs/references.jsonl.gz")):
        g = tuple(row["group"])
        require(i == row["id"], "Wrong catalog order")
        pools[g].append(i)
        aliases[g, row["source"], row["name"]] = i
        if row["kind"] == "oracle":
            require(g not in oracle_ids, "Multiple oracles")
            oracle_ids[g] = i
    require(len(aliases) == parity["references"] and len(pools) == len(oracle_ids) == parity["pools"],
            "Incomplete catalog")
    order, assigned = read_forms(aliases)
    decisions, rule_matches = read_links(aliases, oracle_ids, parity)
    classes, report = pool_analysis(pools, oracle_ids, decisions, order, assigned)
    totals = {k: {field: sum(row[k][field] for row in report) for field in report[0][k]}
              for k in ("exhaustive", "oracle")}
    require(totals["exhaustive"]["pairs"] == parity["referencePairs"], "Incomplete pair ledger")
    return dict(runId=parity["runId"], refs=len(aliases), pools=len(pools), byPool=report,
                structuralRuleMatches=rule_matches,
                nontransitivePools=sum(row["nontransitive"] for row in report), oracleSha256=sha(ORACLE),
                **totals, **rankings(pools, aliases, decisions, classes, parity))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="Compare the saved summary without rewriting it")
    args = parser.parse_args()
    data = json.dumps(measure(), indent=2, sort_keys=True) + "\n"
    if args.check:
        require(SUMMARY.read_text() == data, "Comparison summary differs")
        print("Verified", SUMMARY.name)
    else:
        SUMMARY.write_text(data)
