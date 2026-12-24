"""Cross-check of relational/claudien.py against the DTAI Claudien
(bitbucket.org/antondries/claudien) on that repository's toy problems.

    PYTHONPATH=$PWD python experimental_results/2026-12-24_claudien_crosscheck/scripts/crosscheck.py \
        PROBLEM.pl THEIRS.txt [--max-body N] [--max-vars N] [--out OUT.json]

PROBLEM.pl is a problem file in their format (sections FACTS/TYPES, MODES,
BACKGROUND, CONSTANTS, CORES, then one unnamed section per example).
THEIRS.txt is the output of their `learn.py claudien PROBLEM.pl`.

Each example is grounded with SWI-Prolog (background + facts; every predicate
of the modes, arguments typed by the TYPES section). The modes become a
language for relational/claudien.py:
  * p(+) (unary)           a flag: the constant 'true' on one variable;
  * p(+, c)                a constant on one variable;
  * p(+|-, ...)            a relation between variables;
  * p (0-ary)              a flag on every entity (the problem must have one type);
  * negated modes (\\+p)    may occur in bodies, positive ones in heads.
claudien.discover then runs as Claudien proper: confidence 1, a body absent
from an example makes the clause true there (vacuous), distinct variables
bind distinct objects (object identity, as theirs).

Both clause sets are compared by theta-subsumption (type literals dropped):
for each of their clauses, is it found (equivalent), or implied by a more
general clause of ours; and the other way round.
"""
import argparse
import itertools
import json
import re
import subprocess
import tempfile
from collections import defaultdict
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from relational import claudien as C


# --------------------------------------------------------------------------
#   Their problem format
# --------------------------------------------------------------------------

def sections(path):
    """{name: [text, ...]} as their reader splits it (unnamed = examples)."""
    out = defaultdict(list)
    name, cur = "PREAMBLE", ""
    for line in Path(path).read_text().splitlines(keepends=True):
        if line.lstrip("%\t ").startswith("==="):
            if cur:
                out[name].append(cur)
            cur, name = "", line.strip("%\t =\n\r")
        else:
            cur += line
    if cur:
        out[name].append(cur)
    return out


TERM = re.compile(r"^\s*(\\\+\s*)?([a-z_#][A-Za-z0-9_]*)\s*(?:\((.*)\))?\s*\.\s*$")


def decls(text):
    """[(negated, pred, [args])] of the lines of a TYPES or MODES section."""
    out = []
    for line in text.splitlines():
        line = line.split("%")[0] if not line.lstrip().startswith("%") else ""
        m = TERM.match(line)
        if m:
            args = [a.strip().strip("'") for a in m.group(3).split(",")] if m.group(3) else []
            out.append((bool(m.group(1)), m.group(2), args))
    return out


# --------------------------------------------------------------------------
#   Ground models
# --------------------------------------------------------------------------

GROUND_PL = r"""
:- style_check(-discontiguous).
:- style_check(-singleton).
:- dynamic dom/2, got/1.
%s
%s
%s
sig_(P, Ts) :- sig(P, Ts).
add_dom(T, X) :- ( dom(T, X) -> true ; assertz(dom(T, X)) ).
%% each predicate is called with all arguments free (facts), then with arguments bound from
%% the domains (rules that need them); the mask is fixed before the enumeration (domains grow)
mask([], []).
mask([T|Ts], [B|Bs]) :- ( dom(T, _) -> B = T ; B = free ), mask(Ts, Bs).
bind([], []).
bind([free|Ts], [_|As]) :- !, bind(Ts, As).
bind([T|Ts], [A|As]) :- dom(T, A), bind(Ts, As).
one(P, Ts) :-
    length(Ts, N), functor(G, P, N), G =.. [_|As],
    mask(Ts, Ms0), findall(free, member(_, Ts), Free),
    forall(( member(Ms, [Free, Ms0]), bind(Ms, As), catch(call(G), _, fail), ground(G) ),
           ( got(G) -> true ; assertz(got(G)), forall(nth1(I, Ts, T), ( nth1(I, As, X), add_dom(T, X) )) )).
main :-
    forall(const(T, X), add_dom(T, X)),
    forall(between(1, 3, _), forall(sig_(P, Ts), one(P, Ts))),
    forall(got(G), ( G =.. [P|As], format("~w", [P]), forall(member(A, As), format("\t~w", [A])), nl )),
    forall(dom(T, X), format("~w\t~w~n", ['$type', T-X])).
:- initialization(main, main).
"""


def ground_examples(sec, sigs, consts, jobs=8):
    """[[(pred, args)]] per example, with ('$type', (type, value)) entries."""
    bg = "\n".join(sec.get("BACKGROUND", []))
    sig_pl = "\n".join(f"sig({p}, [{', '.join(ts)}])." for p, ts in sigs.items()) or "sig(_, _) :- fail."
    const_pl = "\n".join(f"const({t}, {c})." for t, cs in consts.items() for c in cs) or "const(_, _) :- fail."
    dyn = "\n".join(f":- dynamic({p}/{len(ts)})." for p, ts in sigs.items())

    def run(ex):
        with tempfile.NamedTemporaryFile("w", suffix=".pl", delete=False) as fh:
            fh.write(GROUND_PL % (dyn, sig_pl + "\n" + const_pl, bg + "\n" + ex))
            path = fh.name
        r = subprocess.run(["swipl", path], capture_output=True, text=True, stdin=subprocess.DEVNULL, timeout=600)
        if r.returncode:
            raise RuntimeError(f"grounding failed: {r.stderr[-2000:]}")
        Path(path).unlink()
        atoms = []
        for line in r.stdout.splitlines():
            p, *args = line.split("\t")
            if p == "$type":
                t, v = args[0].split("-", 1)
                atoms.append(("$type", (t, v)))
            else:
                atoms.append((p, tuple(args)))
        return atoms
    with ThreadPoolExecutor(jobs) as ex:
        return list(ex.map(run, sec.get("", [])))


# --------------------------------------------------------------------------
#   Language from the modes
# --------------------------------------------------------------------------

def language(sec):
    types = {p: ts for _, p, ts in decls("".join(sec.get("TYPES", []) + sec.get("FACTS", [])))}
    modes = decls("".join(sec.get("MODES", [])))
    consts = defaultdict(list)
    for _, t, (c,) in [d for d in decls("".join(sec.get("CONSTANTS", []))) if len(d[2]) == 1]:
        consts[t].append(c)
    used = {p for _, p, _ in modes}
    ent_types = sorted({t for p in used for t, m in zip(types[p], next(ms for _, q, ms in modes if q == p)) if m != "c"})
    letters, prefix = set(), {}
    for t in ent_types:
        cand = [t[0].upper()] + [chr(c) for c in range(ord("A"), ord("Z") + 1)]
        L = next(c for c in cand if c not in letters and c != "H")
        letters.add(L)
        prefix[t] = L
    kind, body, head = {}, set(), set()
    for neg, p, ms in modes:
        ts = types[p]
        if not ts:
            if len(ent_types) != 1:
                raise ValueError(f"0-ary {p} needs a single entity type")
            kind[p] = ("flag0", ent_types[0])
        elif len(ts) == 1:
            kind[p] = ("flag", ts[0])
        elif len(ts) == 2 and "c" in ms:
            i = ms.index("c")
            kind[p] = ("const", ts[1 - i], i, ts[i])
        else:
            if "c" in ms:
                raise ValueError(f"mode {p}{ms}: constants only as p(+, c)")
            kind[p] = ("rel", tuple(ts))
        (body if neg else head).add(p)
    return types, prefix, kind, body, head, consts


def models(examples, prefix, kind, consts):
    """claudien.Model per example, and the CONST/REL tables."""
    CONST, REL = {}, {}
    cvals = defaultdict(set)
    for ex in examples:
        for p, args in ex:
            k = kind.get(p)
            if k and k[0] == "const":
                cvals[p].add(args[k[2]])
    for p, k in kind.items():
        if k[0] in ("flag", "flag0"):
            CONST[p] = (k[1], ["true"])
        elif k[0] == "const":
            CONST[p] = (k[1], sorted(cvals[p] | set(consts.get(k[3], []))))
        else:
            REL[p] = (k[1], False)
    out = []
    for ex in examples:
        atoms = []
        ents = defaultdict(set)
        for p, args in ex:
            if p == "$type" and args[0] in prefix:
                ents[args[0]].add(args[1])
        for t, es in ents.items():
            atoms += [(t, (e,)) for e in es]
        for p, args in ex:
            k = kind.get(p)
            if not k:
                continue
            if k[0] == "flag":
                atoms.append((p, (args[0], "true")))
            elif k[0] == "flag0":
                atoms += [(p, (e, "true")) for e in ents[k[1]]]
            elif k[0] == "const":
                atoms.append((p, (args[1 - k[2]], args[k[2]])))
            else:
                atoms.append((p, args))
        out.append(atoms)
    return CONST, REL, out


# --------------------------------------------------------------------------
#   Clauses as signed literal sets, theta-subsumption
# --------------------------------------------------------------------------

def parse_theirs(path):
    """[(body lits, head lits)] from their output lines '[n] b /\\ b -> h \\/ h'."""
    out = []
    for line in Path(path).read_text().splitlines():
        m = re.match(r"^\[\d+\]\s*(.*)$", line.strip())
        if not m:
            continue
        s = m.group(1)
        if "->" in s:
            b, h = s.split("->")
        else:
            b, h = "", s
        lit = lambda x: _lit(x.strip())
        body = [lit(x) for x in b.split("/\\") if x.strip()]
        head = [] if h.strip() == "false" else [lit(x) for x in h.split("\\/") if x.strip()]
        out.append((tuple(body), tuple(head)))
    return out


def _lit(s):
    m = re.match(r"^([a-z_#][A-Za-z0-9_]*)(?:\((.*)\))?$", s)
    args = tuple(a.strip() for a in _split(m.group(2))) if m.group(2) else ()
    return (m.group(1), args)


def _split(s):
    out, depth, cur = [], 0, ""
    for ch in s:
        if ch == "," and depth == 0:
            out.append(cur)
            cur = ""
            continue
        depth += ch == "("
        depth -= ch == ")"
        cur += ch
    return out + [cur]


def ours_as_lits(body, head, kind):
    """Drop type literals and the flag constant; 0-ary flags lose their argument."""
    def conv(l):
        p, args = l
        k = kind.get(p)
        if k and k[0] == "flag":
            return (p, args[:1])
        if k and k[0] == "flag0":
            return (p, ())
        if k and k[0] == "const":
            a = [None, None]
            a[k[2]] = args[1]
            a[1 - k[2]] = args[0]
            return (p, tuple(a))
        return l
    b = tuple(conv(l) for l in body if l[0] not in C.PREFIX)
    h = tuple(dict.fromkeys(conv(l) for l in head)) if head else ()
    return b, h


def isvar(a):
    return a[:1].isupper()


OI_SUB = True          # both systems use object identity: substitutions are injective


def subsumes(c, d):
    """Clause c theta-subsumes clause d under object identity (bodies and heads
    as literal tuples): one injective substitution of c's variables maps c's body into d's body and c's head
    into d's head (a constraint, empty head, subsumes any clause with a
    matching body)."""
    cb, ch = c
    db, dh = d
    lits_c = [("-",) + l for l in cb] + [("+",) + l for l in ch]
    lits_d = set([("-",) + l for l in db] + [("+",) + l for l in dh])

    def go(k, sub):
        if k == len(lits_c):
            return True
        s, p, args = lits_c[k]
        for t in lits_d:
            if t[0] != s or t[1] != p or len(t[2]) != len(args):
                continue
            s2 = dict(sub)
            ok = True
            for a, b in zip(args, t[2]):
                if isvar(a):
                    if s2.setdefault(a, b) != b or (OI_SUB and list(s2.values()).count(b) > 1):
                        ok = False
                        break
                elif a != b:
                    ok = False
                    break
            if ok and go(k + 1, s2):
                return True
        return False
    return go(0, {})


def text(c, conj=False):
    """Their heads are disjunctions (;), ours conjunctions with existential variables (,)."""
    b, h = c
    f = lambda l: f"{l[0]}({', '.join(l[1])})" if l[1] else l[0]
    return f"{(', ' if conj else ' ; ').join(map(f, h)) if h else 'false'} :- {', '.join(map(f, b)) or 'true'}."


# --------------------------------------------------------------------------

def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("problem")
    ap.add_argument("theirs")
    ap.add_argument("--max-body", type=int, default=None, help="our body literals incl. the type literal "
                    "(default: their longest body + 1)")
    ap.add_argument("--max-vars", type=int, default=None, help="default: their most variables")
    ap.add_argument("--out")
    a = ap.parse_args()

    sec = sections(a.problem)
    types, prefix, kind, body_p, head_p, consts = language(sec)
    sigs = dict(types)            # every typed predicate: the domains (only the modes' predicates enter the language)
    exs = ground_examples(sec, sigs, consts)
    CONST, REL, atoms = models(exs, prefix, kind, consts)
    C.set_language(prefix, CONST, REL, body_preds=body_p, head_preds=head_p)
    C.OI = True
    ms = [C.Model(x) for x in atoms]

    theirs = parse_theirs(a.theirs)
    tv = [len({x for l in b + h for x in l[1] if isvar(x)}) for b, h in theirs] or [0]
    max_body = a.max_body or (max([len(b) for b, _ in theirs] or [0]) + 1)
    max_vars = a.max_vars or max(tv)
    r = C.discover(ms, max_lits=max_body, max_vars=max_vars, vacuous=True)
    ours = [ours_as_lits(b, C.hkey_lits(h), kind) for b, h, *_ in r["rules"]] + \
           [ours_as_lits(b, None, kind) for b in r["constraints"]]
    ours = list(dict.fromkeys(ours))                 # 0-ary flags: the same clause from each variable
    flag0 = {p for p, k in kind.items() if k[0] == "flag0"}
    ours = [c for c in ours if not (len(c[1]) > 1 and any(l[0] in flag0 for l in c[1]))]   # rel(V, Wh), p0: restates p0 :- body
    existential = [c for c in ours if any(isvar(x) and "h" in x for l in c[1] for x in l[1])]
    ours_rr = [c for c in ours if c not in existential]

    rows = []
    for c in theirs:
        eq = [o for o in ours_rr if subsumes(o, c) and subsumes(c, o)]
        gen = [o for o in ours_rr if subsumes(o, c)]
        rows.append({"theirs": text(c), "status": "same" if eq else "implied" if gen else "missing",
                     "by": text((eq or gen)[0]) if (eq or gen) else None,
                     "disjunctive head": len(c[1]) > 1})
    extra = []
    for o in ours_rr:
        if not any(subsumes(c, o) for c in theirs):
            extra.append(text(o))
    summary = {
        "problem": Path(a.problem).name, "examples": len(ms), "types": prefix,
        "settings": {"max_body": max_body, "max_vars": max_vars, "conf": 1.0, "vacuous": True, "oi": True},
        "theirs": len(theirs), "ours": len(ours), "ours range-restricted": len(ours_rr),
        "ours existential head": len(existential),
        "theirs found": {s: sum(r_["status"] == s for r_ in rows) for s in ("same", "implied", "missing")},
        "ours not implied by theirs": len(extra),
    }
    print(json.dumps(summary, indent=1))
    for r_ in rows:
        print(f"  [{r_['status']:7s}] {r_['theirs']}" + (f"   <= {r_['by']}" if r_["status"] == "implied" else ""))
    print("ours, not implied by theirs:")
    for e in extra:
        print("  ", e)
    if existential:
        print("ours with existential heads (not in their language):")
        for c in existential[:20]:
            print("  ", text(c, conj=True))
    if a.out:
        Path(a.out).write_text(json.dumps({"summary": summary, "theirs": rows, "ours_extra": extra,
                                           "ours_existential": [text(c, conj=True) for c in existential]}, indent=1))


if __name__ == "__main__":
    main()
