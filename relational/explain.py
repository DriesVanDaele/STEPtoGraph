"""Logic behind the relational patterns, for the viewer (any env with swipl).

    python -m relational.explain FACTS.pl ...      print the explanations as JSON

proofs(fact_files)  per file: for every distinct pattern instance its first
                    proof (relational/explain.pl), and for every feature
                    pattern the part lacks, why not (the deepest failure)
sources()           per pattern, its clauses in relational/patterns.pl as
                    written (with their comments), the helper predicates of
                    patterns.pl and the background knowledge
                    (relational/primitives.pl) they use, transitively
"""

import json
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PATTERNS = ROOT / "relational" / "patterns.pl"
ENTITIES = ROOT / "relational" / "entities.pl"
# composed instances (relational/vocabulary.pl): name -> the patterns it is made of
COMPOSED = {"surface": ["surface", "face_context"]}
PRIMITIVES = ROOT / "relational" / "primitives.pl"
EXPLAIN = ROOT / "relational" / "explain.pl"


def proofs(fact_files, chunk=20):
    """{fact file: {"proofs": {instance key: {"support": [...], "steps": [[depth, goal]]}},
                    "why_not": {pattern: {"chain": [goal, ...], "passed": [goal, ...]}}}}
    Instance keys are "name|arg|..." as relational.kernel.derive's fields joined by "|"."""
    out = {}
    files = [str(f) for f in fact_files]
    for k in range(0, len(files), chunk):
        text = subprocess.run(["swipl", str(EXPLAIN), "--", *files[k:k + chunk]],
                              capture_output=True, text=True, check=True).stdout
        cur = inst = why = None
        for line in text.splitlines():
            tag, _, rest = line.partition("\t")
            if line.startswith("# "):
                cur = out.setdefault(line[2:], {"proofs": {}, "why_not": {}})
            elif cur is None:
                continue
            elif tag == "P":
                key, _, sup = rest.partition("\t")
                inst = cur["proofs"][key] = {"support": [s for s in sup.split("+") if s], "steps": []}
            elif tag == "S":
                depth, _, goal = rest.partition("\t")
                inst["steps"].append([int(depth), goal])
            elif tag == "W":
                why = cur["why_not"][rest] = {"chain": [], "passed": []}
            elif tag == "F":
                why["chain"].append(rest.partition("\t")[2])
            elif tag == "C":
                why["passed"].append(rest)
    return {f: out.get(f, {"proofs": {}, "why_not": {}}) for f in files}


# --------------------------------------------------------------------------
#   Clause sources
# --------------------------------------------------------------------------

HEAD = re.compile(r"^([a-z][A-Za-z0-9_]*)\s*(\(|:-|\.)")
CALL = re.compile(r"\b([a-z][A-Za-z0-9_]*)\(")
META = re.compile(r"\b(?:maplist|include|exclude|partition|foldl|forall|findall|setof|bagof|aggregate_all|classes)\(\s*([a-z][A-Za-z0-9_]*)\b")


def _code(line):
    """The line without a trailing % comment (quotes are rare in patterns.pl)."""
    out, q = [], None
    for ch in line:
        if q:
            q = None if ch == q else q
        elif ch in "'\"":
            q = ch
        elif ch == "%":
            break
        out.append(ch)
    return "".join(out)


def _clauses(text):
    """[(head name, pattern name or None, clause text with leading comments)]."""
    text = re.sub(r"/\*.*?\*/", lambda m: "\n" * m.group(0).count("\n"), text, flags=re.S)
    out, doc, cur = [], [], []
    for line in text.splitlines():
        code = _code(line).rstrip()
        if not cur:
            if not code.strip():
                doc = [] if not line.strip() else doc + [line] if line.lstrip().startswith("%") else []
                continue
            if code.startswith(":-"):
                doc = []
                continue
        cur.append(line)
        if code.endswith(".") and not code.endswith(".."):      # floats always have digits after "."
            body = "\n".join(cur)
            m = HEAD.match(body)
            if m:
                pm = re.match(r"pattern\(\s*([a-z][A-Za-z0-9_]*)", body)
                out.append((m.group(1), pm.group(1) if pm and m.group(1) == "pattern" else None,
                            "\n".join(doc + cur)))
            doc, cur = [], []
    return out


def sources(paths=(ENTITIES, PATTERNS), bk=PRIMITIVES):
    """{"patterns": {name: {"clauses": [text], "helpers": [predicate names],
                             "background": [predicate names]}},
        "defs": {predicate name: text of its clauses}}
    helpers are defined in entities.pl or patterns.pl, background in
    primitives.pl. A composed instance (vocabulary.pl: surface = entities'
    surface + patterns' face_context) lists the clauses of its parts."""
    cl = [c for path in ([paths] if isinstance(paths, (str, Path)) else paths)
          for c in _clauses(Path(path).read_text())]
    defs, in_bk = {}, set()
    for head, pat, text in cl:
        if head != "pattern":
            defs.setdefault(head, []).append(text)
    for head, _, text in _clauses(Path(bk).read_text()):
        defs.setdefault(head, []).append(text)
        in_bk.add(head)

    def calls(text):
        body = text.split(":-", 1)[1] if ":-" in text else ""
        body = "\n".join(_code(x) for x in body.splitlines())
        names = CALL.findall(body) + META.findall(body)
        return [n for n in dict.fromkeys(names) if n in defs]

    pats = {}
    for head, pat, text in cl:
        if pat is None:
            continue
        p = pats.setdefault(pat, {"clauses": [], "helpers": []})
        p["clauses"].append(text)
        todo = calls(text)
        while todo:
            n = todo.pop(0)
            if n in p["helpers"]:
                continue
            p["helpers"].append(n)
            todo += [m for d in defs[n] for m in calls(d) if m not in p["helpers"]]
    for name, parts in COMPOSED.items():
        if all(q in pats for q in parts):
            pats[name] = {"clauses": [c for q in parts for c in pats[q]["clauses"]],
                          "helpers": list(dict.fromkeys(h for q in parts for h in pats[q]["helpers"]))}
    for p in pats.values():
        p["background"] = [h for h in p["helpers"] if h in in_bk]
        p["helpers"] = [h for h in p["helpers"] if h not in in_bk]
    used = {h for p in pats.values() for h in p["helpers"] + p["background"]}
    return {"patterns": pats, "defs": {n: "\n\n".join(t) for n, t in defs.items() if n in used}}


if __name__ == "__main__":
    json.dump({"sources": sources(), "proofs": proofs(sys.argv[1:])}, sys.stdout, indent=1)
