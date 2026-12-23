"""Serve the viewer and compare any two parts on demand (smartem env).

    python -m viewer.serve [--port 8000]
    # then open http://127.0.0.1:8000

Static files as python -m http.server --directory viewer, plus

    GET /api/pair?a=KEY&b=KEY

KEY is a model's key as in the viewer data (collection/group/model). The
answer has, for that pair alone, every method's distance (and the resampling
noise of the point-cloud methods) and the DeepLog match explanation, in the
format of a group of two in data/groups/: {"dist": {method: [[..]]}, "noise":
{method: [mean, spread]}, "match": {"sim": [[..]], "pairs": {"0,1": ...}}}.

A distance of one pair does not depend on the other parts it was computed
with (cosine distance of the two parts' vectors, point clouds seeded by the
part's name), so it equals the precomputed one where both exist. Answers are
cached in viewer/.cache/pairs/.
"""

import argparse
import hashlib
import json
import os
import threading
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import parse_qs, urlparse

from relational import deeplog_client
from simbench.synthetic import evaluate as ev
from viewer import build

HERE = Path(__file__).resolve().parent
CACHE = HERE / ".cache"
LOCK = threading.Lock()          # one computation at a time: memory is the limit


def catalogue():
    """{key: (collection, group, model dict)} over all collections."""
    out = {}
    for make in build.COLLECTIONS.values():
        try:
            coll = make()
        except FileNotFoundError as e:
            print(f"left out a collection: {e}")
            continue
        for g in coll.groups:
            for m in g["models"]:
                out[f"{coll.name}/{g['name']}/{m['name']}"] = (coll, g, m)
    return out


def link(src, dst):
    dst.parent.mkdir(parents=True, exist_ok=True)
    if dst.is_symlink() or dst.exists():
        dst.unlink()
    os.symlink(src, dst)


def staged(key, entry):
    """The part under one tree (root .cache/ondemand/models, canon .cache/ondemand/canon),
    so that parts of different collections can be compared by method_distances; the
    parser's graph cache (.cache/ondemand/graphs*) persists across pairs."""
    coll, g, m = entry
    src = coll.root / m["file"]
    stem = coll.canon / Path(m["file"]).with_suffix("")
    file = f"{key}{src.suffix}"
    base = CACHE / "ondemand"
    link(src, base / "models" / file)
    for ext in (".pl", ".json", ".mesh.npz"):
        if Path(f"{stem}{ext}").exists():
            link(Path(f"{stem}{ext}"), base / "canon" / f"{key}{ext}")
    link(coll.root / m["mesh"], base / "models" / f"{key}.mesh.npz")      # the mesh the benchmark samples
    # the group of origin and the place in it seed the point clouds and d2, as in the precomputed groups
    return {"name": m["name"], "group": g["name"], "index": g["models"].index(m),
            "file": file, "mesh": f"{key}.mesh.npz"}


def compare(cat, ka, kb, methods, profiles, points, match):
    h = hashlib.sha1(json.dumps([ka, kb, methods, profiles, points, match]).encode()).hexdigest()[:16]
    path = CACHE / "pairs" / f"{h}.json"
    if path.exists():
        return json.loads(path.read_text())
    models = [staged(ka, cat[ka]), staged(kb, cat[kb])]
    root, canon = CACHE / "ondemand" / "models", CACHE / "ondemand" / "canon"
    group = [{"name": "pair", "models": models}]
    names = ev.method_names(methods, profiles)
    try:
        graph_sets = ev.parser_graphs(root, group, profiles)
    except SystemExit as e:
        print(f"{ka} / {kb}: {e}; parser-graph methods left out")
        graph_sets = {p: [] for p in profiles}
        names = [n for n in names if not n.partition("[")[0].startswith(ev.GRAPH_METHODS) or "-canon" in n]
    dist, noise = ev.method_distances(names, group, root, profiles, graph_sets, canon, points)
    out = {"dist": {nm: build.matrix(dist[nm]["pair"]) for nm in names},
           "noise": {nm: list(noise[nm]["pair"]) for nm in names}, "match": None}
    if match:
        files = [f"{canon / k}.pl" for k in (ka, kb)]
        out["match"] = deeplog_client.explain(match, [files])["groups"][0]
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(out, separators=(",", ":")))
    return out


class Handler(SimpleHTTPRequestHandler):
    def do_GET(self):
        url = urlparse(self.path)
        if url.path != "/api/pair":
            return super().do_GET()
        q = parse_qs(url.query)
        ka, kb = q.get("a", [""])[0], q.get("b", [""])[0]
        srv = self.server
        if ka not in srv.cat or kb not in srv.cat:
            return self.reply(404, {"error": f"unknown part: {ka if ka not in srv.cat else kb}"})
        try:
            with LOCK:
                res = compare(srv.cat, ka, kb, srv.opts.methods, srv.opts.features.split(","),
                              srv.opts.points, srv.opts.match)
        except Exception as e:                  # noqa: BLE001 -- report to the page
            return self.reply(500, {"error": f"{type(e).__name__}: {e}"})
        self.reply(200, res)

    def reply(self, code, obj):
        body = json.dumps(obj, separators=(",", ":")).encode()
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--port", type=int, default=8000)
    ap.add_argument("--bind", default="127.0.0.1")
    ap.add_argument("--methods", default=build.DEFAULT_METHODS)
    ap.add_argument("--features", default="none,fold,raw")
    ap.add_argument("--points", type=int, default=2048)
    ap.add_argument("--match", default=build.MATCH)
    opts = ap.parse_args()
    srv = ThreadingHTTPServer((opts.bind, opts.port), partial(Handler, directory=str(HERE)))
    srv.cat, srv.opts = catalogue(), opts
    print(f"{len(srv.cat)} parts; serving http://{opts.bind}:{opts.port}", flush=True)
    srv.serve_forever()


if __name__ == "__main__":
    main()
