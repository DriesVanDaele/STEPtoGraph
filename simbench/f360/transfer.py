"""Face segmentation by label transfer on the Fusion 360 Gallery segmentation
dataset (deeplog env): a test of our similarity and correspondences on varied
real designs, against networks trained for the task (BRepNet, UV-Net).

    python -m simbench.f360.transfer derive    --data D --work W [--workers 8]
    python -m simbench.f360.transfer shortlist --data D --work W [--candidates 20]
    python -m simbench.f360.transfer match     --data D --work W --model M.json [--part i --of n]
    python -m simbench.f360.transfer score     --data D --work W [--k 1,3,5]

D is the unzipped dataset (D/train_test.json, D/breps/seg/*.seg) and W the
work folder; the canonical representation of every part (canon.extract
--tree D/breps/step --out W/canon) comes first.

Method: a test part's faces take the labels of the faces they are paired with
in its most similar training parts. No training on the labels: the match
model is the one trained on our families benchmark (relational/deeplog_sim.py),
the labels only travel along the correspondence.

  derive     relational patterns of every part, cached per part (W/derived),
             in parallel chunks of one Prolog process each
  shortlist  per test part the training parts with the closest rel-log
             pattern vectors (sparse; cosine), a cheap pre-filter
  match      per test part and shortlisted training part: our match
             similarity and the joint face correspondence (explain_pair),
             one JSON line per pair (W/pairs/part_i.jsonl); --part i --of n
             splits the test parts over processes or jobs
  score      labels per test face by weighted vote of its partners in the k
             most similar training parts (weight exp(sim - best sim) times
             the pair's marginal); faces without a partner, and parts the
             pipeline could not read, fall back to the prior. Scored on the
             dataset's own faces as BRepNet does: accuracy and per-class IoU
             accumulated over all test faces, mean IoU over the classes.
             Baselines in the same table: majority class, and the prior
             (most frequent label of training faces with the same surface
             type and side), which shows what local geometry alone gives;
             --predictions adds the networks' per-face predictions
             (BRepNet eval.test --logit_dir, simbench/f360/uvnet_predict.py).
             Two tables: the test parts every method could read (the fair
             comparison; each pipeline rejects some parts) and all test
             parts, an unread part getting the majority class.

Canonical faces map back to the dataset's faces through meta.occ_faces of the
canonical JSON (OpenCascade's face order, which the .seg files follow);
merged faces take their pieces' (shared) label.
"""

import argparse
import glob
import json
import math
import os
from collections import Counter, defaultdict
from multiprocessing import Pool
from pathlib import Path

import numpy as np

NAMES = ["ExtrudeSide", "ExtrudeEnd", "CutSide", "CutEnd", "Fillet", "Chamfer", "RevolveSide", "RevolveEnd"]


# --------------------------------------------------------------------------
# data

class Data:
    def __init__(self, data, work):
        self.data, self.work = Path(data), Path(work)
        split = json.loads((self.data / "train_test.json").read_text())
        self.train, self.test = split["train"], split["test"]
        self.canon = self.work / "canon"

    def pl(self, stem):
        return self.canon / f"{stem}.pl"

    def has(self, stem):
        return self.pl(stem).exists() and (self.work / "derived" / f"{stem}.json").exists()

    def seg(self, stem):
        return [int(x) for x in (self.data / "breps" / "seg" / f"{stem}.seg").read_text().split()]

    def occ_faces(self, stem):
        """Canonical face id of each dataset face (None if the part failed)."""
        p = self.canon / f"{stem}.json"
        if not p.exists():
            return None
        return json.loads(p.read_text())["meta"].get("occ_faces")

    def face_info(self, stem):
        """{canonical face: 'surface:side'} from the canonical JSON."""
        g = json.loads((self.canon / f"{stem}.json").read_text())
        return {n["id"]: f"{n['attrs'].get('surface')}:{n['attrs'].get('side', 'none')}"
                for n in g["nodes"] if n["type"] == "face"}

    def canon_labels(self, stem):
        """{canonical face: label} of a training part (majority of its pieces)."""
        occ, seg = self.occ_faces(stem), self.seg(stem)
        if occ is None or len(occ) != len(seg):
            return None
        votes = defaultdict(Counter)
        for f, l in zip(occ, seg):
            if f is not None:
                votes[f][l] += 1
        return {f: c.most_common(1)[0][0] for f, c in votes.items()}


# --------------------------------------------------------------------------
# derive (cached)

def derive_chunk(args):
    from relational.kernel import derive
    files, out = args
    try:
        res = derive(files, support=True)
    except Exception:                               # noqa: BLE001 - a bad part: retry one by one
        res = {}
        for f in files:
            try:
                res.update(derive([f], support=True))
            except Exception:                       # noqa: BLE001
                pass
    for f, insts in res.items():
        (Path(out) / f"{Path(f).stem}.json").write_text(json.dumps(insts))
    return len(res)


def cmd_derive(args):
    d = Data(args.data, args.work)
    out = d.work / "derived"
    out.mkdir(parents=True, exist_ok=True)
    todo = [str(d.pl(s)) for s in d.train + d.test
            if d.pl(s).exists() and not (out / f"{s}.json").exists()]
    chunks = [(todo[i:i + 50], str(out)) for i in range(0, len(todo), 50)]
    print(f"{len(todo)} parts to derive in {len(chunks)} chunks", flush=True)
    done = 0
    with Pool(args.workers) as pool:
        for k, n in enumerate(pool.imap_unordered(derive_chunk, chunks), 1):
            done += n
            if k % 20 == 0:
                print(f"  {k}/{len(chunks)} chunks, {done} parts", flush=True)
    print(f"derived {done}/{len(todo)}")


def cached_derive(work):
    """A drop-in for relational.kernel.derive reading W/derived."""
    def derive(fact_files, support=False):
        out = {}
        for f in fact_files:
            insts = json.loads((Path(work) / "derived" / f"{Path(f).stem}.json").read_text())
            out[str(f)] = [(tuple(i), s) for i, s in insts] if support else [tuple(i) for i, _ in insts]
        return out
    return derive


# --------------------------------------------------------------------------
# shortlist

def cmd_shortlist(args):
    from scipy import sparse
    from relational.kernel import features
    d = Data(args.data, args.work)
    train = [s for s in d.train if d.has(s)]
    test = [s for s in d.test if d.has(s)]
    derive = cached_derive(d.work)
    index, rows, cols, vals = {}, [], [], []
    for r, s in enumerate(train + test):
        c = Counter(f for inst in derive([d.pl(s)])[str(d.pl(s))] for f in features(inst))
        for k, v in c.items():
            rows.append(r)
            cols.append(index.setdefault(k, len(index)))
            vals.append(math.log1p(v))
    m = sparse.csr_matrix((vals, (rows, cols)), shape=(len(train) + len(test), len(index)))
    norm = np.sqrt(np.asarray(m.multiply(m).sum(1)).ravel())
    m = sparse.diags(1 / np.maximum(norm, 1e-12)) @ m
    A, B = m[:len(train)].T.tocsc(), m[len(train):]
    out = {}
    for i in range(0, len(test), 500):
        S = (B[i:i + 500] @ A).toarray()
        top = np.argsort(-S, axis=1)[:, :args.candidates]
        for q, row in enumerate(top):
            out[test[i + q]] = [[train[j], round(float(S[q, j]), 5)] for j in row]
    (d.work / "shortlist.json").write_text(json.dumps(out))
    print(f"{len(test)} test parts, {len(train)} training parts, {len(index)} features "
          f"-> {d.work / 'shortlist.json'}")


# --------------------------------------------------------------------------
# match

def cmd_match(args):
    import torch
    from relational import deeplog_sim as ds
    torch.set_num_threads(1)
    d = Data(args.data, args.work)
    ds.derive = cached_derive(d.work)                # Parts derives through this name
    model, meta = ds.load_model(args.model)
    pats = None if meta.get("patterns_set", "struct") == "all" else ds.STRUCT
    opts = {k: bool(meta.get(k)) for k in ds.PARTS_OPTIONS}
    short = json.loads((d.work / "shortlist.json").read_text())
    queries = sorted(short)[args.part::args.of]
    out = d.work / "pairs" / f"part_{args.part}_of_{args.of}.jsonl"
    out.parent.mkdir(parents=True, exist_ok=True)
    done = set()
    if out.exists():
        done = {json.loads(line)["q"] for line in out.read_text().splitlines() if line.strip()}
    queries = [q for q in queries if q not in done]
    print(f"part {args.part}/{args.of}: {len(queries)} test parts to match", flush=True)
    with out.open("a") as fh:
        for qi in range(0, len(queries), args.chunk):
            chunk = queries[qi:qi + args.chunk]
            stems = list(dict.fromkeys(chunk + [c for q in chunk for c, _ in short[q]]))
            try:
                parts = ds.Parts([d.pl(s) for s in stems], pats, vocab=model.patterns, **opts)
            except Exception as e:                   # noqa: BLE001
                print(f"  chunk at {qi} failed: {type(e).__name__}: {e}", flush=True)
                continue
            m = ds.fit_model(model, parts)
            pos = {s: k for k, s in enumerate(stems)}
            with torch.no_grad():
                self_terms = {}
                for s in stems:
                    p = pos[s]
                    fm = ds.face_marginals(m, parts, p, p) if parts.joint else None
                    self_terms[p] = {t: ds.group_logz(m, parts, p, p, t, fm=fm)[0].item() for t in parts.groups[p]}
                for q in chunk:
                    rec = {"q": q, "cands": []}
                    for c, cos in short[q]:
                        a, b = pos[q], pos[c]
                        try:
                            ex = ds.explain_pair(m, parts, a, b, self_terms)
                        except Exception as e:       # noqa: BLE001
                            rec["cands"].append({"c": c, "error": f"{type(e).__name__}: {e}"})
                            continue
                        faces = [[parts.support[a][x][0], parts.support[b][y][0], pr]
                                 for t in ex if t["pattern"] == "surface" for x, y, pr, *_ in t["matches"]]
                        rec["cands"].append({"c": c, "cos": cos, "sim": round(sum(t["contrib"] for t in ex), 5),
                                             "faces": faces})
                    fh.write(json.dumps(rec) + "\n")
                    fh.flush()
            print(f"  {min(qi + args.chunk, len(queries))}/{len(queries)}", flush=True)


# --------------------------------------------------------------------------
# score

class Scores:
    def __init__(self):
        self.inter, self.union = np.zeros(len(NAMES)), np.zeros(len(NAMES))
        self.correct = self.total = 0

    def add(self, pred, true):
        pred, true = np.asarray(pred), np.asarray(true)
        ok = pred == true
        self.correct += ok.sum()
        self.total += len(true)
        for c in range(len(NAMES)):
            self.inter[c] += (ok & (pred == c)).sum()
            self.union[c] += ((pred == c) | (true == c)).sum()

    def result(self):
        iou = np.where(self.union > 0, self.inter / np.maximum(self.union, 1), np.nan)
        return {"accuracy": round(float(self.correct / max(self.total, 1)), 4),
                "mean_iou": round(float(np.nanmean(iou)), 4),
                "iou": {n: round(float(v), 4) for n, v in zip(NAMES, iou)}, "faces": int(self.total)}


def predictions_from(folder, stems):
    """{stem: labels} from a folder of per-part predictions in the dataset's face
    order: STEM.logits (BRepNet eval.test --logit_dir: one row of class
    probabilities per face) or STEM.pred (one label per line)."""
    out = {}
    for s in stems:
        for ext in (".logits", ".pred"):
            p = Path(folder) / f"{s}{ext}"
            if p.exists():
                a = np.loadtxt(p, ndmin=2 if ext == ".logits" else 1)
                out[s] = list(a.argmax(1) if ext == ".logits" else a.astype(int))
                break
    return out


def cmd_score(args):
    d = Data(args.data, args.work)
    ks = [int(k) for k in args.k.split(",")]
    # prior over training faces: label by surface type and side
    prior, overall = defaultdict(Counter), Counter()
    train_labels = {}
    for s in d.train:
        if not (d.canon / f"{s}.json").exists():
            continue
        lab = d.canon_labels(s)
        if lab is None:
            continue
        train_labels[s] = lab
        info = d.face_info(s)
        for f, l in lab.items():
            prior[info.get(f)][l] += 1
            overall[l] += 1
    majority = overall.most_common(1)[0][0]
    pairs = {}
    for p in sorted(glob.glob(str(d.work / "pairs" / "*.jsonl"))):
        for line in Path(p).read_text().splitlines():
            if line.strip():
                r = json.loads(line)
                pairs[r["q"]] = [c for c in r["cands"] if "sim" in c]
    truth = {s: d.seg(s) for s in d.test}
    preds = {"majority": {s: [majority] * len(t) for s, t in truth.items()}, "prior": {},
             **{f"transfer k={k}": {} for k in ks}}
    unmatched = 0
    for s in d.test:
        occ = d.occ_faces(s)
        if occ is None or len(occ) != len(truth[s]):
            continue
        info = d.face_info(s)
        pri = {f: (prior[k].most_common(1)[0][0] if prior[k] else majority) for f, k in info.items()}
        preds["prior"][s] = [pri.get(f, majority) for f in occ]
        if s not in pairs:
            continue
        cands = sorted(pairs[s], key=lambda c: -c["sim"])
        for k in ks:
            top = [c for c in cands[:k] if c["c"] in train_labels]
            best = top[0]["sim"] if top else 0.0
            votes = defaultdict(Counter)
            for c in top:
                w = math.exp(c["sim"] - best)
                lab = train_labels[c["c"]]
                for fa, fb, pr in c["faces"]:
                    if fb in lab:
                        votes[fa][lab[fb]] += w * pr
            pred = []
            for f in occ:
                if votes.get(f):
                    pred.append(votes[f].most_common(1)[0][0])
                else:
                    pred.append(pri.get(f, majority))
                    unmatched += (k == ks[-1])
            preds[f"transfer k={k}"][s] = pred
    for spec in args.predictions or []:
        name, _, folder = spec.partition("=")
        preds[name] = predictions_from(folder, d.test)
    for name, ps in preds.items():                    # a wrong face count counts as unread
        for s in [s for s, p in ps.items() if len(p) != len(truth[s])]:
            del ps[s]
    common = [s for s in d.test if all(s in ps for ps in preds.values())]
    res = {"test_parts": len(d.test), "common_parts": len(common),
           "coverage": {n: len(ps) for n, ps in preds.items()},
           "faces_without_partner": unmatched, "common": {}, "all": {}}
    for subset, stems in (("common", common), ("all", d.test)):
        for name, ps in preds.items():
            sc = Scores()
            for s in stems:
                sc.add(ps.get(s, [majority] * len(truth[s])), truth[s])
            res[subset][name] = sc.result()
    (d.work / "scores.json").write_text(json.dumps(res, indent=1))
    print(f"{len(d.test)} test parts; read by every method: {len(common)}; "
          f"{unmatched} faces without a partner (transfer k={ks[-1]}: prior)")
    print("parts read: " + ", ".join(f"{n} {c}" for n, c in res["coverage"].items()))
    for subset, title in (("common", "parts every method read"),
                          ("all", "all test parts (an unread part: majority class)")):
        print(f"\n{title}")
        print(f"{'method':16} {'acc':>6} {'mIoU':>6}  " + " ".join(f"{n[:8]:>8}" for n in NAMES))
        for n, r in res[subset].items():
            print(f"{n:16} {r['accuracy']:6.3f} {r['mean_iou']:6.3f}  "
                  + " ".join(f"{r['iou'][c]:8.3f}" for c in NAMES))


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    for name in ("derive", "shortlist", "match", "score"):
        p = sub.add_parser(name)
        p.add_argument("--data", required=True)
        p.add_argument("--work", required=True)
        if name == "derive":
            p.add_argument("--workers", type=int, default=os.cpu_count())
        if name == "shortlist":
            p.add_argument("--candidates", type=int, default=20)
        if name == "match":
            p.add_argument("--model", required=True)
            p.add_argument("--part", type=int, default=0)
            p.add_argument("--of", type=int, default=1)
            p.add_argument("--chunk", type=int, default=10)
        if name == "score":
            p.add_argument("--k", default="1,3,5")
            p.add_argument("--predictions", nargs="*", metavar="NAME=DIR",
                           help="other methods' per-part predictions (BRepNet .logits, .pred)")
    args = ap.parse_args()
    {"derive": cmd_derive, "shortlist": cmd_shortlist, "match": cmd_match, "score": cmd_score}[args.cmd](args)


if __name__ == "__main__":
    main()
