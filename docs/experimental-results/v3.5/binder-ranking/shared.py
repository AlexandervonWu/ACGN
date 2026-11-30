"""Common input checks for the scalar coverage verifier (Python 3.10 or newer)."""
from array import array
import gzip
import hashlib
import json


def require(condition, message):
    if not condition:
        raise ValueError(str(message))


def stream_digest(stream):
    checksum = hashlib.sha256()
    for block in iter(lambda: stream.read(1024 * 1024), b""):
        checksum.update(block)
    return checksum.hexdigest()


def digest(path):
    with path.open("rb") as stream:
        return stream_digest(stream)


def read(path):
    return json.loads(path.read_bytes())


def write_json(path, obj):
    path.write_text(json.dumps(obj, indent=2, sort_keys=True) + "\n")


def compact(path):
    scores = {}
    with gzip.open(path, "rt") as stream:
        for sub, ids, fast, certified in map(json.loads, stream):
            require(sub not in scores and 0 < len(ids) == len(fast) == len(certified), "published score vector")
            require(len(set(ids)) == len(ids), "repeated published reference")
            scores[sub] = (array("I", ids), array("I", fast), array("I", certified))
    return scores


def mapped(vector):
    ids, fast, certified = vector
    return {rid:(f,c) for rid,f,c in zip(ids,fast,certified,strict=True)}


def closest(scores):
    best = min(scores.values())
    return best, frozenset(rid for rid,score in scores.items() if score == best)
