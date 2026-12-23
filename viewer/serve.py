"""Serve the viewer and compare any two parts on demand (smartem env).

    python -m viewer.serve [--port 8000]
    # then open http://127.0.0.1:8000            (compare two parts: index.html)
    #        or http://127.0.0.1:8000/part.html  (one part in full; upload your own)

Static files as python -m http.server --directory viewer, plus

    GET /api/pair?a=KEY&b=KEY

KEY is a model's key as in the viewer data (collection/group/model). The
answer has, for that pair alone, every method's distance (and the resampling
noise of the point-cloud methods) and the DeepLog match explanation, in the
format of a group of two in data/groups/: {"dist": {method: [[..]]}, "noise":
{method: [mean, spread]}, "match": {"sim": [[..]], "pairs": {"0,1": ...}}}.

    POST /api/upload?name=FILE.stp     (body: the file) read a STEP file of your
                                       own for the part viewer (part.html)
    GET  /api/uploads                  the uploaded parts [{key, name}]
    GET  /api/model?key=uploads/...    an uploaded part, as a model of the viewer data

An upload runs what the build runs for a model (canonical extraction and STEP
content in the cadquery env, $CADQUERY_PYTHON; patterns and proofs), each step
in its own process with a time limit. Everything stays in viewer/.cache/uploads
(files/, canon/, data/ with the viewer files, served as data/<kind>/uploads/...),
keyed by the file's hash, so a file is read once. Serve on localhost only.

A distance of one pair does not depend on the other parts it was computed
with (cosine distance of the two parts' vectors, point clouds seeded by the
part's name), so it equals the precomputed one where both exist. Answers are
cached in viewer/.cache/pairs/.
"""

import argparse
import hashlib
import json
import os
import re
import subprocess
import sys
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
UPLOADS = CACHE / "uploads"
MAX_UPLOAD = 64 << 20
CADQUERY = os.environ.get("CADQUERY_PYTHON", str(Path.home() / "anaconda3/envs/cadquery/bin/python"))
UPLOAD_KEY = re.compile(r"^uploads/[0-9a-f]{12}/[\w.-]{1,80}$")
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


def run_step(args, what, timeout=900):
    p = subprocess.run(args, capture_output=True, text=True, cwd=build.ROOT, timeout=timeout)
    if p.returncode:
        tail = (p.stderr or p.stdout).strip().splitlines()[-3:]
        raise RuntimeError(f"{what} failed (exit {p.returncode}): {' / '.join(tail) or 'no output (the reader crashed)'}")


def upload(name, data):
    """Read an uploaded STEP file as the build reads a model; returns (key, cached)."""
    ext = Path(name).suffix.lower()
    if ext not in (".stp", ".step"):
        raise ValueError("not a STEP file (.stp, .step)")
    if not data.lstrip()[:20].upper().startswith(b"ISO-10303-21"):
        raise ValueError("not a STEP file: it does not start with ISO-10303-21")
    h = hashlib.sha1(data).hexdigest()[:12]
    stem_name = re.sub(r"[^\w.-]", "_", Path(name).stem)[:80] or "part"
    key = f"uploads/{h}/{stem_name}"
    rec_path = UPLOADS / "data" / "models" / f"{key}.json"
    if rec_path.exists():
        return key, True
    src = UPLOADS / "files" / h / f"{stem_name}{ext}"
    src.parent.mkdir(parents=True, exist_ok=True)
    src.write_bytes(data)
    stem = UPLOADS / "canon" / h / stem_name
    stem.parent.mkdir(parents=True, exist_ok=True)
    run_step([CADQUERY, "-m", "canon.extract", str(src), "-o", str(stem)], "canonical extraction")
    try:
        run_step([CADQUERY, "-m", "canon.content", str(src), "--canon", str(stem), "-o", f"{stem}.content.json"],
                 "STEP content")
    except (RuntimeError, subprocess.TimeoutExpired) as e:
        print(f"{key}: {e}", flush=True)                 # the part is still shown, without content
    from relational import explain
    from relational.kernel import derive
    from simbench.nist.data import canon_signature
    pl = f"{stem}.pl"
    insts = derive([pl], support=True)[pl]
    proofs = explain.proofs([pl])[pl]
    cj = json.loads(Path(f"{stem}.json").read_text())
    if not any(n["type"] == "face" for n in cj["nodes"]):
        raise ValueError("no geometry could be read from this file (no faces)")
    m = {"name": Path(name).stem, "design": {}, "export": {"uploaded": name},
         "signature": canon_signature(cj), "volume": cj["meta"].get("volume")}
    out = UPLOADS / "data"
    rec = build.model_record(key, m, src, stem, insts, proofs, lambda f: 0, out)
    rec["features"] = {}                                  # the kernel vocabulary is the build's
    if Path(f"{stem}.content.json").exists():
        (out / "content" / key).parent.mkdir(parents=True, exist_ok=True)
        (out / "content" / f"{key}.json").write_text(Path(f"{stem}.content.json").read_text())
    rec_path.parent.mkdir(parents=True, exist_ok=True)
    rec_path.write_text(json.dumps(rec, separators=(",", ":")))
    return key, False


def uploads():
    root = UPLOADS / "data" / "models"
    recs = sorted(root.rglob("*.json"), key=lambda p: p.stat().st_mtime, reverse=True) if root.exists() else []
    return [{"key": str(p.relative_to(root).with_suffix("")), "name": p.stem} for p in recs]


class Handler(SimpleHTTPRequestHandler):
    def translate_path(self, path):
        # the uploads' viewer files: data/<kind>/uploads/... -> .cache/uploads/data/<kind>/uploads/...
        p = urlparse(path).path
        m = re.match(r"^/data/(step|meshes|logic|content)/(uploads/.*)$", p)
        if m and ".." not in p:
            return str(UPLOADS / "data" / m.group(1) / m.group(2))
        return super().translate_path(path)

    def do_POST(self):
        url = urlparse(self.path)
        if url.path != "/api/upload":
            return self.reply(404, {"error": "unknown"})
        n = int(self.headers.get("Content-Length") or 0)
        if n <= 0 or n > MAX_UPLOAD:
            return self.reply(413, {"error": f"file too large (at most {MAX_UPLOAD >> 20} MB)" if n else "empty upload"})
        data = self.rfile.read(n)
        name = parse_qs(url.query).get("name", ["part.stp"])[0]
        try:
            with LOCK:
                key, cached = upload(name, data)
        except Exception as e:                  # noqa: BLE001 -- report to the page
            return self.reply(422, {"error": f"{type(e).__name__}: {e}"})
        self.reply(200, {"key": key, "cached": cached})

    def do_GET(self):
        url = urlparse(self.path)
        if url.path == "/api/uploads":
            return self.reply(200, uploads())
        if url.path == "/api/model":
            key = parse_qs(url.query).get("key", [""])[0]
            p = UPLOADS / "data" / "models" / f"{key}.json"
            if not UPLOAD_KEY.match(key) or not p.exists():
                return self.reply(404, {"error": f"unknown part: {key}"})
            return self.reply(200, json.loads(p.read_text()))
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
