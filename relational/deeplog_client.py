"""Call relational.deeplog_sim (deeplog env) from other envs.

Method names: deeplog:RULE[-all][:MODEL], RULE explains or match, -all for all
patterns (default: the model's pattern set, else structural only), MODEL a
JSON path or a short name (match_all_s0 = relational/deeplog_match_all_s0.json).
The interpreter is $DEEPLOG_PYTHON, default ~/anaconda3/envs/deeplog/bin/python.
"""

import json
import os
import subprocess
import tempfile
from pathlib import Path

import numpy as np

REPO = Path(__file__).resolve().parent.parent


def python():
    return os.environ.get("DEEPLOG_PYTHON", str(Path.home() / "anaconda3/envs/deeplog/bin/python"))


def model_path(model):
    if not model:
        return None
    if "/" in model or model.endswith(".json"):
        return model
    return str(REPO / "relational" / f"deeplog_{model}.json")


def parse(name):
    """deeplog:RULE[-all][:MODEL] -> (rule, patterns or None, model path or None)."""
    rule, _, model = name[len("deeplog:"):].partition(":")
    rule, _, pats = (rule or "match").partition("-")
    return rule, pats or None, model_path(model)


def _options(rule, pats, model):
    opt = ["--rule", rule]
    if pats:
        opt += ["--patterns", pats]
    if model:
        opt += ["--model", model]
    return opt


def similarity(name, facts):
    """(n, n) similarity matrix of the fact files under method `name`."""
    with tempfile.TemporaryDirectory() as tmp:
        out = Path(tmp) / "sim.npy"
        cmd = [python(), "-m", "relational.deeplog_sim", "similarity", *_options(*parse(name)), "--out", str(out)]
        subprocess.run(cmd + [str(f) for f in facts], check=True, cwd=REPO, stdout=subprocess.DEVNULL)
        return np.load(out)


def similarity_pairs(name, facts, pairs):
    """Similarity of the given (a, b) index pairs of the fact files (match rule), as a vector."""
    with tempfile.TemporaryDirectory() as tmp:
        out, src = Path(tmp) / "sim.npy", Path(tmp) / "pairs.json"
        src.write_text(json.dumps([[int(a), int(b)] for a, b in pairs]))
        cmd = [python(), "-m", "relational.deeplog_sim", "similarity", *_options(*parse(name)),
               "--pairs", str(src), "--out", str(out)]
        subprocess.run(cmd + [str(f) for f in facts], check=True, cwd=REPO, stdout=subprocess.DEVNULL)
        return np.load(out)


def explain(name, groups):
    """Per group of fact files: similarity matrix and per-pair explanations (match rule).
    A group {"files": [...], "pairs": [[a, b], ...]} explains only those pairs."""
    with tempfile.TemporaryDirectory() as tmp:
        src, out = Path(tmp) / "groups.json", Path(tmp) / "explain.json"
        src.write_text(json.dumps([{"files": [str(f) for f in g["files"]], "pairs": g["pairs"]}
                                   if isinstance(g, dict) else [str(f) for f in g] for g in groups]))
        rule, pats, model = parse(name)
        cmd = [python(), "-m", "relational.deeplog_sim", "explain", *_options("match", pats, model),
               "--groups", str(src), "--out", str(out)]
        subprocess.run(cmd, check=True, cwd=REPO, stdout=subprocess.DEVNULL)
        return json.loads(out.read_text())
