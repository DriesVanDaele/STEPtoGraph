// Similarity viewer: two models side by side, every method's verdict, and why.
// Data: viewer/data/ (index.json, per-group files, loaded when shown), written by `python -m viewer.build`.

import * as THREE from "three";
import { OrbitControls } from "three/addons/controls/OrbitControls.js";
import { toCreasedNormals } from "three/addons/utils/BufferGeometryUtils.js";

const $ = (id) => document.getElementById(id);
const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]));
const fmt = (x, d = 3) => (x == null ? "–" : Math.abs(x) >= 1000 ? x.toFixed(0) : Number(x.toPrecision(d)).toString());

// group: what A and B are compared in, a and b index it. With B from another group
// (state.other), group is a pair computed on demand and ia, ib index home and other.
const state = { data: null, coll: null, group: null, a: 0, b: 1, home: null, other: null, ia: 0, ib: 1 };

// ---------------------------------------------------------------- 3D views

const CREASE = (30 * Math.PI) / 180;
const NONE = 0xffffffff;
const meshCache = new Map();

async function loadMesh(url) {
  // see viewer/build.py for the binary layout
  if (!meshCache.has(url)) {
    meshCache.set(url, fetch("data/" + url).then((r) => r.arrayBuffer()).then((buf) => {
      const [nv, nt, nep, ne] = new Uint32Array(buf, 0, 4);
      let o = 16;
      const take = (T, n) => { const a = new T(buf, o, n); o += n * 4; return a; };
      const pos = take(Float32Array, nv * 3), idx = take(Uint32Array, nt * 3), tfid = take(Uint32Array, nt);
      const epts = take(Float32Array, nep * 3), eoff = take(Uint32Array, ne + 1);
      // face id per vertex: OpenCascade triangulates face by face, so vertices are not shared
      const vfid = new Float32Array(nv);
      for (let t = 0; t < nt; t++) for (let k = 0; k < 3; k++) vfid[idx[3 * t + k]] = tfid[t] === NONE ? -1 : tfid[t];
      const g = new THREE.BufferGeometry();
      g.setAttribute("position", new THREE.BufferAttribute(pos, 3));
      g.setAttribute("fid", new THREE.BufferAttribute(vfid, 1));
      g.setIndex(new THREE.BufferAttribute(idx, 1));
      g.computeBoundingBox();
      const shaded = toCreasedNormals(g, CREASE);          // non-indexed, keeps fid
      let edges, eid;
      if (ne > 0) {
        edges = new THREE.BufferGeometry();
        edges.setAttribute("position", new THREE.BufferAttribute(epts, 3));
        eid = new Int32Array(nep);
        for (let e = 0; e < ne; e++) eid.fill(e, eoff[e], eoff[e + 1]);
      } else {
        edges = new THREE.EdgesGeometry(g, 30);
        eid = new Int32Array(edges.getAttribute("position").count).fill(-1);
      }
      return { shaded, edges, eid, box: g.boundingBox };
    }));
  }
  return meshCache.get(url);
}

const BASE_EDGE = new THREE.Color(0x1d2330), HI = new THREE.Color(0xffc21a), HI_EDGE = new THREE.Color(0xd0201b);

class View {
  constructor(el, color, side) {
    this.el = el;
    this.side = side;
    this.color = new THREE.Color(color);
    this.dim = this.color.clone().lerp(new THREE.Color(0xffffff), 0.55);
    this.renderer = new THREE.WebGLRenderer({ antialias: true });
    this.renderer.setPixelRatio(window.devicePixelRatio);
    this.renderer.setClearColor(0xffffff);
    el.appendChild(this.renderer.domElement);
    this.scene = new THREE.Scene();
    this.camera = new THREE.PerspectiveCamera(35, 1, 0.01, 1e5);
    this.camera.position.set(1, -1.4, 1).multiplyScalar(3);
    this.camera.up.set(0, 0, 1);
    this.controls = new OrbitControls(this.camera, this.renderer.domElement);
    this.controls.addEventListener("change", () => { this.render(); this.onChange?.(this); });
    this.scene.add(new THREE.HemisphereLight(0xffffff, 0x8890a0, 1.6));
    const sun = new THREE.DirectionalLight(0xffffff, 1.6);
    sun.position.set(2, -3, 4);
    this.camera.add(sun);
    this.scene.add(this.camera);
    this.group = new THREE.Group();
    this.scene.add(this.group);
    this.radius = 1;
    this.framed = 1;
    this.raycaster = new THREE.Raycaster();
    const canvas = this.renderer.domElement;
    canvas.addEventListener("pointerdown", (e) => { this.down = [e.clientX, e.clientY]; });
    canvas.addEventListener("pointerup", (e) => {
      if (!this.down || Math.hypot(e.clientX - this.down[0], e.clientY - this.down[1]) > 4) return;
      this.onPick?.(this, this.pick(e));
    });
    new ResizeObserver(() => this.resize()).observe(el);
  }
  resize() {
    const { clientWidth: w, clientHeight: h } = this.el;
    this.renderer.setSize(w, h);
    this.camera.aspect = w / h;
    this.camera.updateProjectionMatrix();
    this.render();
  }
  async show(url) {
    this.url = url;
    const loading = document.createElement("div");
    loading.className = "loading";
    loading.textContent = "loading…";
    this.el.appendChild(loading);
    const m = await loadMesh(url);
    loading.remove();
    if (this.url !== url) return;
    this.group.clear();
    const center = m.box.getCenter(new THREE.Vector3());
    this.radius = m.box.getSize(new THREE.Vector3()).length() / 2 || 1;
    // own colour buffers, shared positions (the same model may be on both sides)
    const geo = new THREE.BufferGeometry();
    for (const k of ["position", "normal", "fid"]) geo.setAttribute(k, m.shaded.getAttribute(k));
    geo.setAttribute("color", new THREE.BufferAttribute(new Float32Array(geo.getAttribute("position").count * 3), 3));
    const lgeo = new THREE.BufferGeometry();
    lgeo.setAttribute("position", m.edges.getAttribute("position"));
    lgeo.setAttribute("color", new THREE.BufferAttribute(new Float32Array(lgeo.getAttribute("position").count * 3), 3));
    this.fid = geo.getAttribute("fid").array;
    this.eid = m.eid;
    this.mesh = new THREE.Mesh(geo, new THREE.MeshStandardMaterial({
      vertexColors: true, roughness: 0.55, metalness: 0.05,
      polygonOffset: true, polygonOffsetFactor: 1, polygonOffsetUnits: 1,
    }));
    this.lines = new THREE.LineSegments(lgeo, new THREE.LineBasicMaterial({ vertexColors: true }));
    this.lines.visible = $("edges").checked;
    for (const o of [this.mesh, this.lines]) { o.position.copy(center).negate(); this.group.add(o); }
    this.highlight(this.current ?? null);
  }
  // nodes: null, a Set of canonical node ids ("f3", "e12") to highlight, or a
  // Map from node id to a colour (THREE.Color) for multi-colour highlighting
  highlight(nodes) {
    this.current = nodes;
    if (!this.mesh) return;
    const faces = new Map(), edges = new Map();
    if (nodes) for (const n of nodes instanceof Map ? nodes.keys() : nodes) {
      const c = nodes instanceof Map ? nodes.get(n) : null;
      if (n[0] === "f") faces.set(+n.slice(1) - 1, c ?? HI);
      else if (n[0] === "e") edges.set(+n.slice(1) - 1, c ?? HI_EDGE);
    }
    const any = faces.size + edges.size > 0;
    const col = this.mesh.geometry.getAttribute("color");
    for (let i = 0; i < this.fid.length; i++) {
      const c = faces.get(this.fid[i]) ?? (any ? this.dim : this.color);
      col.setXYZ(i, c.r, c.g, c.b);
    }
    col.needsUpdate = true;
    const lc = this.lines.geometry.getAttribute("color");
    for (let i = 0; i < this.eid.length; i++) {
      const c = edges.get(this.eid[i]) ?? BASE_EDGE;
      lc.setXYZ(i, c.r, c.g, c.b);
    }
    lc.needsUpdate = true;
    this.render();
  }
  pick(e) {
    if (!this.mesh) return null;
    const r = this.renderer.domElement.getBoundingClientRect();
    const p = new THREE.Vector2(((e.clientX - r.left) / r.width) * 2 - 1, -((e.clientY - r.top) / r.height) * 2 + 1);
    this.raycaster.setFromCamera(p, this.camera);
    const hit = this.raycaster.intersectObject(this.mesh)[0];
    if (!hit) return null;
    const f = this.fid[hit.face.a];
    return f >= 0 ? `f${f + 1}` : null;
  }
  frame(radius) {
    const dir = this.camera.position.clone().sub(this.controls.target).normalize();
    const dist = radius / Math.sin((this.camera.fov * Math.PI) / 360) * 1.05;
    this.controls.target.set(0, 0, 0);
    this.camera.position.copy(dir.multiplyScalar(dist));
    this.camera.near = dist / 100;
    this.camera.far = dist * 100;
    this.camera.updateProjectionMatrix();
    this.controls.update();
    this.render();
  }
  copyFrom(other) {
    // same direction and relative zoom; distances follow each view's framing radius
    const k = this.framed / other.framed;
    this.camera.position.copy(other.camera.position).multiplyScalar(k);
    this.camera.quaternion.copy(other.camera.quaternion);
    this.controls.target.copy(other.controls.target).multiplyScalar(k);
    this.controls.update();
    this.render();
  }
  render() { this.renderer.render(this.scene, this.camera); }
}

const views = [new View($("canvas-a"), 0x6f9be0, 0), new View($("canvas-b"), 0xe5a464, 1)];
let syncing = false;
for (const v of views) {
  v.onChange = (src) => {
    if (syncing || !$("sync").checked) return;
    syncing = true;
    for (const o of views) if (o !== src) o.copyFrom(src);
    syncing = false;
  };
  v.onPick = (view, node) => inspect(view.side, node);
}

async function updateViews() {
  const g = state.group;
  await Promise.all([views[0].show(g.models[state.a].mesh), views[1].show(g.models[state.b].mesh)]);
  const common = Math.max(views[0].radius, views[1].radius);
  syncing = true;
  for (const v of views) { v.framed = $("common-scale").checked ? common : v.radius; v.frame(v.framed); }
  syncing = false;
}

// ---------------------------------------------------------------- highlighting
// A sticky selection (click) per side; hovering previews and restores it.

const sticky = [null, null];
const preview = (sets) => views.forEach((v, i) => v.highlight(sets[i] ?? sticky[i]));
const unpreview = () => views.forEach((v, i) => v.highlight(sticky[i]));
function stick(sets) {
  for (const i of [0, 1]) sticky[i] = sets[i] ?? null;
  unpreview();
  graphHighlight?.(sticky.map((s) => s instanceof Set ? s : new Set()));
}
const sideModel = (side) => state.group.models[side === 0 ? state.a : state.b];

// ---------------------------------------------------------------- helpers

function rankOf(row, a, b) {
  // 1-based rank of b among a's neighbours; ties share the average rank
  const d = row[b];
  if (d == null) return null;
  let less = 0, equal = 0, n = 0;
  row.forEach((x, j) => {
    if (j === a || x == null) return;
    n++;
    if (Math.abs(x - d) <= 1e-9 * Math.max(1, Math.abs(d))) equal++;
    else if (x < d) less++;
  });
  return { rank: less + (equal + 1) / 2, n };
}

const maxCache = new WeakMap();
function groupMax(m) {
  if (maxCache.has(m)) return maxCache.get(m);
  let mx = 0;
  m.forEach((row, i) => row.forEach((x, j) => { if (i !== j && x != null) mx = Math.max(mx, x); }));
  maxCache.set(m, mx || 1);
  return mx || 1;
}

function agreeColor(p) {
  // diverging around chance: red below, green above
  const t = Math.max(-1, Math.min(1, (p - 0.5) * 2));
  return t >= 0 ? `rgba(46,160,67,${0.12 + 0.5 * t})` : `rgba(207,34,46,${0.12 - 0.5 * t})`;
}

const methodNotes = () => Object.fromEntries(state.data.methods.map((m) => [m.name, m]));

// ---------------------------------------------------------------- similarity table

function renderSimilarity() {
  const { coll, group: g, a, b } = state;
  const notions = coll.notions;
  const meta = methodNotes();
  const head = `<tr><th>method</th><th class="num">distance</th><th></th><th class="num">rank</th>
    <th>group agreement (${notions.map((t) => t[0]).join(" / ")})</th></tr>`;
  const row = (label, title, m, extra, scale = 1, suffix = "") => {
    const r = g.name === "pair" ? null : rankOf(m[a], a, b);
    const mx = groupMax(m);
    const d = m[a][b];
    return `<tr><td class="method"><span title="${esc(title)}">${esc(label)}</span></td>
      <td class="num">${d == null ? "–" : fmt(d / scale) + suffix}</td>
      <td><div class="bar"><div style="width:${d == null ? 0 : (100 * d) / mx}%"></div></div></td>
      <td class="num">${r ? `${fmt(r.rank, 2)}/${r.n}` : "–"}</td><td>${extra}</td></tr>`;
  };
  let html = head + `<tr class="section"><td colspan="5">Ground truth</td></tr>`;
  for (const t of notions) html += row(t, coll.notion_notes[t], g.truth[t], "");
  html += `<tr class="section"><td colspan="5">Methods</td></tr>`;
  for (const name of Object.keys(g.dist)) {
    const sc = g.score[name];
    if (!meta[name]) continue;
    const cells = notions.map((t) => {
      const [s, c] = sc[t];
      return c ? `<span class="agree" style="background:${agreeColor(s / c)}" title="${t}: ${c} triplets">${Math.round((100 * s) / c)}%</span>`
               : `<span class="agree" title="${t} decides no triplets here">–</span>`;
    }).join(" ");
    const noise = g.noise[name][0];
    html += row(name, meta[name].description, g.dist[name], cells, noise || 1, noise ? "×" : "");
  }
  $("similarity").innerHTML = html;
}

// ---------------------------------------------------------------- relational patterns

function fmtArg(x) {
  const n = Number(x);
  if (x === "" || Number.isNaN(n)) return x;
  return Number.isInteger(n) && !x.includes(".") ? x : Number(n.toPrecision(3)).toString();
}
const fmtInst = (inst) => `${inst[0]}(${inst.slice(1).map(fmtArg).join(", ")})`;

// Pattern kernel variants, as relational/kernel.py weigh(): the breakdown below
// reproduces the selected variant's cosine similarity exactly.
const KERNELS = {
  "rel": { log: false, block: false },
  "rel-log": { log: true, block: false },
  "rel-block": { log: false, block: true },
  "rel-log-block": { log: true, block: true },
};

function kernelBreakdown(A, B, kernel) {
  const { log, block } = KERNELS[kernel];
  const vocab = state.data.feature_vocab, w = state.data.pattern_weights ?? {};
  const pname = (k) => vocab[k].slice(0, vocab[k].indexOf("("));
  const tf = (f) => {
    const out = new Map();
    for (const [k, n] of Object.entries(f)) out.set(+k, log ? Math.log1p(n) : n);
    return out;
  };
  const ta = tf(A.features), tb = tf(B.features);
  const norms = (t) => {                      // per pattern and overall squared norms
    const per = new Map();
    let all = 0;
    for (const [k, x] of t) { per.set(pname(k), (per.get(pname(k)) ?? 0) + x * x); all += x * x; }
    return { per, all };
  };
  const na = norms(ta), nb = norms(tb);
  const dots = new Map();
  for (const [k, x] of ta) if (tb.has(k)) dots.set(pname(k), (dots.get(pname(k)) ?? 0) + x * tb.get(k));
  const contrib = new Map();
  if (!block) {
    const d = Math.sqrt(na.all * nb.all) || 1;
    for (const [p, s] of dots) contrib.set(p, s / d);
  } else {
    const W = (n) => [...n.per.keys()].reduce((s, p) => s + (w[p] ?? 1), 0);
    const d = Math.sqrt(W(na) * W(nb)) || 1;
    for (const [p, s] of dots) contrib.set(p, ((w[p] ?? 1) * s) / Math.sqrt(na.per.get(p) * nb.per.get(p)) / d);
  }
  return contrib;
}

// identical instances collapse into one entry; each entry lists its instance indices
function groupInstances(m, idxs) {
  const map = new Map();
  for (const i of idxs) {
    const t = fmtInst(m.patterns[i]);
    (map.get(t) ?? map.set(t, []).get(t)).push(i);
  }
  return [...map].map(([text, is]) => ({ text, is }));
}

function supportText(m, i, omit) {
  const s = m.support[i].filter((n) => n !== omit);
  return s.length > 6 ? `${s.slice(0, 6).join(", ")}, … (${s.length} nodes)` : s.join(", ");
}

function instItems(side, m, groups, omit) {
  return groups.map((g) => {
    const data = `data-side="${side}" data-is="${g.is.join(",")}"`;
    const label = `${esc(g.text)}${g.is.length > 1 ? ` <span class="count">×${g.is.length}</span>` : ""}${g.note ?? ""}`;
    if (g.is.length === 1)
      return `<li class="inst ${g.cls ?? ""}" ${data} title="support: ${esc(supportText(m, g.is[0]))}">${label}</li>`;
    return `<li class="group"><details><summary class="inst ${g.cls ?? ""}" ${data}>${label}</summary><ul>${
      g.is.map((i) => `<li class="inst sub" data-side="${side}" data-is="${i}">${esc(supportText(m, i, omit))}</li>`).join("")
    }</ul></details></li>`;
  }).join("") || "<li class='shared'>none</li>";
}

function renderPatterns() {
  const { group: g, a, b } = state;
  const A = g.models[a], B = g.models[b];
  const kernel = $("rel-kernel")?.value ?? "rel-log";
  const contrib = kernelBreakdown(A, B, kernel);
  const byPattern = new Map();
  const get = (p) => byPattern.get(p) ?? byPattern.set(p, { a: [], b: [] }).get(p);
  A.patterns.forEach((inst, i) => get(inst[0]).a.push(i));
  B.patterns.forEach((inst, i) => get(inst[0]).b.push(i));
  const sim = [...contrib.values()].reduce((s, x) => s + x, 0);

  // collapsed entries of one side, compared with the other side's counts
  const entries = (m, mine, other, otherIdx) => {
    const theirs = new Map(groupInstances(other, otherIdx).map((x) => [x.text, x.is.length]));
    return groupInstances(m, mine).map((x) => {
      const n = theirs.get(x.text) ?? 0;
      return { ...x, cls: n === x.is.length ? "shared" : "only",
               note: n !== x.is.length ? ` <span class="other">(other side: ${n})</span>` : "" };
    });
  };
  const rows = [...byPattern.entries()]
    .map(([p, x]) => [p, x, contrib.get(p) ?? 0])
    .sort((x, y) => y[2] - x[2] || (y[1].a.length + y[1].b.length) - (x[1].a.length + x[1].b.length))
    .map(([p, x, c]) => {
      const ea = entries(A, x.a, B, x.b), eb = entries(B, x.b, A, x.a);
      const same = ea.every((m) => m.cls === "shared") && eb.every((m) => m.cls === "shared");
      return `<details data-pattern="${esc(p)}">
        <summary><span><code>${esc(p)}</code>${same ? "" : " <span class='bad' title='instances differ'>≠</span>"}</span>
          <span class="num">${x.a.length}</span><span class="num">${x.b.length}</span>
          <span><span class="bar" style="display:inline-block;width:80px;vertical-align:middle;margin:0">
            <div style="width:${sim ? (100 * c) / sim : 0}%"></div></span>
            <span class="num"> ${fmt(c, 2)}</span></span>
        </summary>
        <div class="instances"><div><span class="tag a">A</span><ul>${instItems(0, A, ea)}</ul></div>
          <div><span class="tag b">B</span><ul>${instItems(1, B, eb)}</ul></div></div></details>`;
    }).join("");
  $("tab-patterns").innerHTML = `
    <p class="hint">Pattern instances derived by <code>relational/patterns.pl</code> from each model's canonical facts.
      Kernel <select id="rel-kernel">${Object.keys(KERNELS).map((k) => `<option${k === kernel ? " selected" : ""}>${k}</option>`).join("")}</select>:
      cosine similarity <b>${fmt(sim, 3)}</b> (distance ${fmt(1 - sim, 3)}), split into the contributions of the
      patterns (<code>-log</code>: counts damped to log(1+n); <code>-block</code>: each pattern weighted by
      <code>relational/pattern_weights.csv</code> rather than by its number of instances).
      Bold entries differ in number between the sides (values rounded to 3 digits); identical instances are collapsed (×n).
      Values are relative to each model's scale L (A: ${fmt(A.canon.meta.scale_L)}, B: ${fmt(B.canon.meta.scale_L)} mm).
      <b>Hover</b> a pattern or an instance to see its faces on the models; <b>click</b> an instance to keep it highlighted.</p>
    <div class="pattern-head"><span>pattern</span><span class="num">A</span><span class="num">B</span><span>contribution</span></div>
    ${rows || "<p class='hint'>no patterns</p>"}`;
}

const instSupport = (side, is) => {
  const m = sideModel(side), s = new Set();
  for (const i of String(is).split(",")) m.support[+i].forEach((n) => s.add(n));
  return s;
};
const patternSupport = (side, name) => {
  const m = sideModel(side), s = new Set();
  m.patterns.forEach((inst, i) => { if (inst[0] === name) m.support[i].forEach((n) => s.add(n)); });
  return s;
};

function hoverInstances(e, root) {
  const el = e.target.closest(".inst");
  if (el) {
    const side = +el.dataset.side, sets = [null, null];
    sets[side] = instSupport(side, el.dataset.is);
    sets[1 - side] = new Set();
    preview(sets);
    return true;
  }
  return false;
}
function pickInstances(e) {
  const el = e.target.closest(".inst");
  if (!el) return;
  const side = +el.dataset.side, sets = [null, null];
  const same = el.classList.contains("picked");
  document.querySelectorAll(".inst.picked").forEach((x) => x.classList.remove("picked"));
  if (!same) {
    el.classList.add("picked");
    sets[side] = instSupport(side, el.dataset.is);
  }
  stick(sets);
}

$("tab-patterns").addEventListener("mouseover", (e) => {
  if (hoverInstances(e)) return;
  const sum = e.target.closest("details[data-pattern] > summary");
  if (sum) {
    const name = sum.parentElement.dataset.pattern;
    preview([patternSupport(0, name), patternSupport(1, name)]);
  }
});
$("tab-patterns").addEventListener("mouseleave", unpreview);
$("tab-patterns").addEventListener("mouseout", (e) => {
  if (!e.relatedTarget?.closest?.(".inst, details[data-pattern] > summary")) unpreview();
});
$("tab-patterns").addEventListener("click", pickInstances);
$("tab-patterns").addEventListener("change", (e) => { if (e.target.id === "rel-kernel") renderPatterns(); });

// ---------------------------------------------------------------- DeepLog match
// The match rule (relational/deeplog_sim.py): per pattern type, every instance
// of A is matched to a distinct instance of B or left unmatched, and so is every
// instance of B. The similarity splits exactly over the types; per type the
// export has the best matching and each instance's probability of being matched.

const PALETTE = ["#e6194b", "#3cb44b", "#4363d8", "#f58231", "#911eb4", "#42d4f4", "#f032e6",
                 "#9a6324", "#469990", "#808000", "#000075", "#bfef45"].map((c) => new THREE.Color(c));
const UNMATCHED = new THREE.Color(0x2b2b2b);

function matchPair() {
  // the explanation of (A, B), oriented so that "a" is A
  const { group: g, a, b } = state;
  if (!g.match || a === b) return null;
  const flip = a > b, rec = g.match.pairs[flip ? `${b},${a}` : `${a},${b}`];
  if (!rec) return null;
  const types = rec.map((t) => flip ? { ...t, a: t.b, b: t.a, pa: t.pb, pb: t.pa,
    orbits: t.orbits && [t.orbits[1], t.orbits[0]], matches: t.matches.map(([i, j, p, u, o]) => [j, i, p, u, o]) } : t);
  return { sim: g.match.sim ? g.match.sim[a][b] : -g.dist[state.data.match_method][a][b], types };
}

function typeLabel(t) {
  // pattern(symbolic args, …): "…" where the pattern also has numeric arguments
  const [i] = t.pa[0] ?? [], [j] = t.pb[0] ?? [];
  const inst = i != null ? sideModel(0).patterns[i] : sideModel(1).patterns[j];
  const args = [...t.sym, ...(inst && inst.length - 1 > t.sym.length ? ["…"] : [])];
  return `${t.pattern}${args.length ? `(${args.join(", ")})` : ""}`;
}
const pct = (p) => `${Math.round(100 * p)}%`;
// colour number of the k-th matched pair: every pair its own, also the copies of
// a matched orbit pair (t.matches[k][4]), which the explanation pairs one to one by position
const pairNo = (t, k) => k;

// colours for one type: the k-th matched pair in palette colour k on both sides,
// unmatched instances dark. A node shared by instances of different colours
// (e.g. the top face of every hole adjacency) stays uncoloured.
function colourMaps(items) {
  // items: [side, model, instance index, colour]
  const seen = [new Map(), new Map()];
  for (const [side, m, i, c] of items)
    for (const n of m.support[i]) (seen[side].get(n) ?? seen[side].set(n, new Set()).get(n)).add(c);
  return seen.map((s) => new Map([...s].filter(([, cs]) => cs.size === 1).map(([n, cs]) => [n, [...cs][0]])));
}

function typeColours(t) {
  const A = sideModel(0), B = sideModel(1), items = [];
  const matchedA = new Set(t.matches.map((x) => x[0])), matchedB = new Set(t.matches.map((x) => x[1]));
  t.pa.forEach(([i]) => { if (!matchedA.has(i)) items.push([0, A, i, UNMATCHED]); });
  t.pb.forEach(([j]) => { if (!matchedB.has(j)) items.push([1, B, j, UNMATCHED]); });
  t.matches.forEach(([i, j], k) => { const c = PALETTE[pairNo(t, k) % PALETTE.length]; items.push([0, A, i, c], [1, B, j, c]); });
  return colourMaps(items);
}

// one side's instances of a type, identical ones collapsed, with matched probability
function sideEntries(m, probs) {
  const map = new Map();
  for (const [i, p] of probs) {
    const text = fmtInst(m.patterns[i]);
    const e = map.get(text) ?? map.set(text, { text, is: [], p: 0 }).get(text);
    e.is.push(i);
    e.p += p;
  }
  return [...map.values()];
}

function matchItems(side, m, entries) {
  return entries.map((e) => {
    const n = e.is.length, frac = e.p / n;
    const cls = frac > 0.9 ? "shared" : frac < 0.1 ? "only" : "partial";
    const how = n === 1 ? `matched ${pct(e.p)}` : `≈${fmt(e.p, 2)} of ${n} matched`;
    return `<li class="inst ${cls}" data-side="${side}" data-is="${e.is.join(",")}">${esc(e.text)}${
      n > 1 ? ` <span class="count">×${n}</span>` : ""} <span class="other">${how}</span></li>`;
  }).join("") || "<li class='shared'>none</li>";
}

function pairItems(t, A, B) {
  // best matching; pairs of identical-looking instances are collapsed
  const map = new Map();
  t.matches.forEach(([i, j, p, u], k) => {
    const ta = fmtInst(A.patterns[i]), tb = fmtInst(B.patterns[j]);
    const key = `${ta} ↔ ${tb}`;
    const e = map.get(key) ?? map.set(key, { ta, tb, ks: [], is: [], js: [], p: 0, u: 0 }).get(key);
    e.ks.push(k); e.is.push(i); e.js.push(j); e.p += p; e.u += u;
  });
  return [...map.values()].map((e) => {
    const same = e.ta === e.tb, n = e.ks.length;
    const sw = `<span class="swatch" style="background:#${PALETTE[pairNo(t, e.ks[0]) % PALETTE.length].getHexString()}"></span>`;
    return `<li class="pair" data-k="${e.ks.join(",")}" title="marginal probability of exactly this pairing: ${
      n > 1 ? "mean " : ""}${pct(e.p / n)}">${sw}${same ? `${esc(e.ta)} <span class="other">identical in A and B</span>`
      : `<span class="a-text">${esc(e.ta)}</span> ↔ <span class="b-text">${esc(e.tb)}</span>`}${
      n > 1 ? ` <span class="count">×${n}</span>` : ""}${
      same ? "" : ` <span class="other" title="unify probability of the pair: how well their numeric arguments agree under the learned tolerances">unify ${pct(e.u / n)}</span>`}</li>`;
  }).join("") || "<li class='only'>no pairs: nothing of this type is matched</li>";
}

// ---------------------------------------------------------------- natural-language summary
// Template sentences over the match explanation: every statement is a reading of
// the exported numbers (counts, matched probabilities, unify, contributions).

const kindName = (k) => {
  const [a, b] = String(k).split("-");
  return b && b !== "none" ? `${b} ${a}` : a;
};
const plural = (n, one, many) => `${n === 1 ? (/^[aeiou]/.test(one) ? "an" : "a") : n} ${n === 1 ? one : many}`;
const NOUN = {
  hole: () => ["hole", "holes"],
  boss: () => ["boss", "bosses"],
  hole_end: ([end]) => [`${end} hole end`, `${end} hole ends`],
  fillet: ([side]) => side ? [`${side} fillet`, `${side} fillets`] : ["fillet", "fillets"],
  bevel: () => ["bevel", "bevels"],
  coaxial: ([kinds]) => [`coaxial stack (${kinds.split("+").map(kindName).join(" + ")})`, `coaxial stacks (${kinds.split("+").map(kindName).join(" + ")})`],
  family: ([k]) => [`group of identical ${k}s`, `groups of identical ${k}s`],
  circular_pattern: ([k]) => [`circular pattern of ${kindName(k)}s`, `circular patterns of ${kindName(k)}s`],
  linear_pattern: ([k]) => [`row of ${kindName(k)}s`, `rows of ${kindName(k)}s`],
  plane_gap: () => ["pair of parallel faces", "pairs of parallel faces"],
  shells: () => ["internal void", "internal voids"],
  body: ([k]) => [`${k} body`, `${k} bodies`],
  surface: ([t, sd]) => [`${sd && sd !== "none" ? sd + " " : ""}${t} face`, `${sd && sd !== "none" ? sd + " " : ""}${t} faces`],
  adjacency: ([k1, k2, c]) => [`${c ? c + " " : ""}edge between ${kindName(k1)} and ${kindName(k2)}`, `${c ? c + " " : ""}edges between ${kindName(k1)} and ${kindName(k2)}`],
};
// numeric arguments, in order: [name, unit]
const ARGS = {
  hole: [["radius", "len"]], boss: [["radius", "len"]], hole_end: [["radius", "len"]],
  fillet: [["radius", "len"]], bevel: [["angle", "angle"]],
  family: [["count", "int"], ["radius", "len"]],
  circular_pattern: [["count", "int"], ["ring radius", "len"]],
  linear_pattern: [["count", "int"], ["spacing", "len"]],
  plane_gap: [["gap", "len"]],
  surface: [["area share", "frac"], ["convex edges", "int"], ["concave edges", "int"], ["smooth edges", "int"],
            ["edges to curved faces", "int"]],
};
const FEATURE_LEVEL = ["body", "shells", "hole", "hole_end", "boss", "family", "circular_pattern",
                       "linear_pattern", "coaxial", "fillet", "bevel", "plane_gap"];

const numArgs = (inst) => inst.slice(1).filter((x) => x !== "" && !Number.isNaN(Number(x))).map(Number);
function fmtVal(unit, v, L) {
  if (unit === "len") return `${fmt(v * L, 3)} mm`;
  if (unit === "angle") return `${fmt((v * 180) / Math.PI, 3)}°`;
  if (unit === "frac") return `${fmt(100 * v, 2)}%`;
  return String(Math.round(v));
}
const noun = (t, n) => { const [one, many] = (NOUN[t.pattern] ?? (() => [t.pattern, t.pattern]))(t.sym); return n === 1 ? one : many; };
const counted = (t, n) => plural(n, ...(NOUN[t.pattern] ?? (() => [t.pattern, t.pattern]))(t.sym));

// "radius 2 mm" for a set of instances that all agree, else ""
function valuesText(t, m, idxs) {
  const args = ARGS[t.pattern];
  if (!args || !idxs.length) return "";
  const texts = new Set(idxs.map((i) => fmtInst(m.patterns[i])));
  if (texts.size !== 1) return "";
  const vals = numArgs(m.patterns[idxs[0]]), L = m.canon.meta.scale_L;
  return args.map(([nm, u], k) => vals[k] != null && !(t.pattern === "family" && k === 0) ? `${nm} ${fmtVal(u, vals[k], L)}` : null)
    .filter(Boolean).join(", ");
}
// " (radius 2 mm)" from one side, or from both: " (radius 2 mm in A, 4 mm in B)"
function valuesNote(t, A, sa, B, sb) {
  const x = valuesText(t, A, sa);
  if (!B) return x ? ` (${x})` : "";
  const y = valuesText(t, B, sb);
  if (!x || !y) return "";
  if (x === y) return ` (${x})`;
  const strip = (v) => v.replace(/^[a-z ]+ /, "");
  return ARGS[t.pattern].length === 1 || (t.pattern === "family" && !x.includes(","))
    ? ` (${x} in A, ${strip(y)} in B)` : ` (A: ${x}; B: ${y})`;
}

// the argument differences of the best matching's most frequent differing pair
function differences(t, A, B) {
  const args = ARGS[t.pattern] ?? [];
  const pairs = new Map();
  for (const [i, j, , u] of t.matches) {
    const ta = fmtInst(A.patterns[i]), tb = fmtInst(B.patterns[j]);
    if (ta === tb) continue;
    const k = `${ta}|${tb}`;
    const e = pairs.get(k) ?? pairs.set(k, { i, j, n: 0, u: 0 }).get(k);
    e.n++; e.u += u;
  }
  if (!pairs.size) return null;
  const top = [...pairs.values()].sort((x, y) => y.n - x.n)[0];
  const va = numArgs(A.patterns[top.i]), vb = numArgs(B.patterns[top.j]);
  const LA = A.canon.meta.scale_L, LB = B.canon.meta.scale_L;
  const unify = top.u / top.n;
  // only differences that survive rounding; equal in mm but not relative to size: say so
  const diffs = args.map(([nm, u], k) => {
    if (va[k] == null || va[k] === vb[k]) return null;
    const x = fmtVal(u, va[k], LA), y = fmtVal(u, vb[k], LB);
    return x !== y ? `${nm} ${x} in A vs ${y} in B` : null;
  }).filter(Boolean);
  // symbols the type does not fix (soft sides: convex in A, concave in B)
  const syms = (inst) => inst.slice(1).filter((x) => x === "" || Number.isNaN(Number(x)));
  const sa = syms(A.patterns[top.i]), sb = syms(B.patterns[top.j]);
  sa.forEach((x, k) => { if (sb[k] != null && x !== sb[k]) diffs.unshift(`${kindName(x)} in A vs ${kindName(sb[k])} in B`); });
  if (unify >= 0.95 || (!diffs.length && unify >= 0.9)) return null;   // costs (almost) nothing
  return { text: diffs.join(", ") || "sizes relative to the part", unify, n: top.n, kinds: pairs.size };
}

function typeSentence(t, A, B) {
  const ea = t.pa.reduce((s, [, p]) => s + p, 0);
  const d = t.a && t.b ? differences(t, A, B) : null;
  const sa = t.pa.map(([i]) => i), sb = t.pb.map(([j]) => j);
  if (!t.b) return `A has ${counted(t, t.a)}${valuesNote(t, A, sa)} that B lacks.`;
  if (!t.a) return `B has ${counted(t, t.b)}${valuesNote(t, B, sb)} that A lacks.`;
  const parts = [];
  if (t.a !== t.b && t.orbits && t.orbits[0] === t.orbits[1] && t.matches.length) {
    // orbit matching: the same kinds of instance, repeated a different number of times
    const k = t.orbits[0];
    parts.push(`both have the same ${k === 1 ? "kind" : `${k} kinds`} of ${noun(t, 2)}, repeated ${t.a > t.b ? "more in A" : "more in B"} (${t.a} vs ${t.b} in all)`);
  } else if (t.a !== t.b) {
    const more = t.a > t.b ? "A" : "B", extra = Math.abs(t.a - t.b);
    parts.push(`A has ${t.a} ${noun(t, t.a)}, B ${t.b}: ${extra} of ${more}'s ${extra === 1 ? "has" : "have"} no counterpart`);
  }
  if (t.matches.length < Math.min(t.a, t.b)) {
    const un = Math.min(t.a, t.b) - t.matches.length;
    if (t.a === t.b) parts.push(`both have ${counted(t, t.a)}${valuesNote(t, A, sa, B, sb)}`);
    parts.push(t.a === 1 && t.b === 1 ? "but they are too different to pair"
      : `${t.matches.length ? `only ${t.matches.length} pair up` : "none pair up"}: ${un} ${un === 1 ? "differs" : "differ"} too much`);
  }
  if (d) parts.push(`${t.a === t.b && !parts.length ? `both have ${counted(t, t.a)}, but ` : "paired ones differ: "}${d.text} (unify ${pct(d.unify)})${d.kinds > 1 ? ", among other differences" : ""}`);
  if (!parts.length) parts.push(`both have ${counted(t, t.a)}; they correspond only loosely (≈${fmt(ea, 2)} of ${t.a} matched)`);
  const txt = parts.join("; ").replace("; but ", ", but ");
  return txt[0].toUpperCase() + txt.slice(1) + ".";
}

function isShared(t) {
  return t.a === t.b && t.a > 0 && t.matches.length === t.a && t.matches.every(([, , , u]) => u >= 0.9);
}

// thresholds for the orbit match model (match_orb_s0) over all 56 models: pairs within a
// group have median -0.53, only 5% of pairs across groups lie above -0.92
function verdict(sim) {
  return sim > -0.02 ? "practically identical" : sim > -0.15 ? "very similar" : sim > -0.7 ? "similar, with some differences"
       : sim > -1.3 ? "clearly different" : "very different";
}

function scaleNote(A, B) {
  const la = A.canon.meta.scale_L, lb = B.canon.meta.scale_L;
  return Math.abs(la - lb) > 0.05 * Math.max(la, lb)
    ? `<span class="other">Sizes are compared relative to each part's scale (A ${fmt(la, 3)} mm, B ${fmt(lb, 3)} mm), so a scaled copy counts as identical. </span>` : "";
}

function renderSummary(mp) {
  const { group: g, a, b } = state;
  const A = sideModel(0), B = sideModel(1);
  const dm = g.dist[state.data.match_method];
  const r = dm ? rankOf(dm[a], a, b) : null;
  const total = mp.types.reduce((s, t) => s + t.contrib, 0);
  const thresh = Math.max(0.005, 0.05 * Math.abs(total));
  const order = (t) => { const k = FEATURE_LEVEL.indexOf(t.pattern); return k < 0 ? 99 : k; };
  const tagged = mp.types.map((t, ti) => ({ t, ti }));
  const diffs = tagged.filter(({ t }) => t.contrib <= -thresh && !isShared(t)).sort((x, y) => x.t.contrib - y.t.contrib);
  const minor = tagged.filter(({ t }) => t.contrib < 0 && t.contrib > -thresh && !isShared(t));
  const shared = tagged.filter(({ t }) => isShared(t)).sort((x, y) => order(x.t) - order(y.t) || y.t.a - x.t.a);
  const sharedFeat = shared.filter(({ t }) => order(t) < 99), sharedLow = shared.filter(({ t }) => order(t) === 99);
  const say = (ti, html) => `<span class="say" data-type="${ti}">${html}</span>`;
  const rankTxt = r && g.name !== "pair" ? (r.rank === 1 ? `B is A's nearest neighbour among the ${r.n} other models of this group`
                      : `B ranks ${fmt(r.rank, 2)} of ${r.n} among A's neighbours in this group`) : "";
  let html = `<p class="summary-head"><b>${esc(A.name)}</b> and <b>${esc(B.name)}</b> are <b>${verdict(mp.sim)}</b>
    (match similarity ${fmt(mp.sim, 3)}${rankTxt ? `; ${rankTxt}` : ""}).</p>`;
  if (sharedFeat.length || sharedLow.length) {
    const items = sharedFeat.slice(0, 6).map(({ t, ti }) => say(ti, `${counted(t, t.a)}${valuesNote(t, A, t.pa.map(([i]) => i), B, t.pb.map(([j]) => j))}`));
    const rest = sharedFeat.length - 6;
    html += `<p><b>Shared:</b> both have ${items.join("; ") || "no shared features"}${rest > 0 ? `; and ${rest} more` : ""}.
      ${scaleNote(A, B)}${sharedLow.length ? `<span class="other">Plus ${sharedLow.length} identical surface/edge type${sharedLow.length === 1 ? "" : "s"}.</span>` : ""}</p>`;
  }
  if (diffs.length) {
    html += `<p><b>Differences</b>, largest first <span class="other">(share of the similarity in brackets)</span>:</p><ol class="says">${
      diffs.slice(0, 7).map(({ t, ti }) => `<li>${say(ti, `${esc(typeSentence(t, A, B))} <span class="other">(${fmt(t.contrib, 2)})</span>`)} <a class="logic-link" href="#" data-logic="${esc(t.pattern)}" title="the rule behind this, with proofs and why not">${!t.a || !t.b ? "why not?" : "rule"}</a></li>`).join("")}</ol>`;
    const more = diffs.slice(7).concat(minor);
    if (more.length) html += `<p class="other">${more.length} smaller difference${more.length === 1 ? "" : "s"} together ${fmt(more.reduce((s, { t }) => s + t.contrib, 0), 2)}.</p>`;
  } else {
    html += `<p>No differences worth mentioning${minor.length ? ` (${minor.length} tiny ones, together ${fmt(minor.reduce((s, { t }) => s + t.contrib, 0), 2)})` : ""}.</p>`;
  }
  return `<div class="summary">${html}</div>`;
}

function renderMatch() {
  const el = $("tab-match");
  const mp = matchPair(), info = state.coll.match_model;
  if (!mp) {
    el.innerHTML = state.group.name === "all" && state.a !== state.b
      ? `<p class="hint">This pair was not explained: in "all" the build explains ${esc(state.coll.all.explained)}; serve the viewer with
          <code>python -m viewer.serve</code> to explain any pair on demand. Its similarity is ${fmt(-state.group.dist[state.data.match_method][state.a][state.b], 3)}.</p>`
      : `<p class="hint">No match explanation for this pair (run <code>python -m viewer.build</code> with <code>--match</code>).</p>`;
    return;
  }
  const A = sideModel(0), B = sideModel(1);
  const worst = Math.max(1e-9, ...mp.types.map((t) => Math.abs(t.contrib)));
  const rows = mp.types.map((t, ti) => {
    const w = (50 * Math.abs(t.contrib)) / worst;
    const bar = `<span class="dbar"><span class="${t.contrib < 0 ? "neg" : "pos"}" style="width:${w}%;${t.contrib < 0 ? `right:50%` : `left:50%`}"></span></span>`;
    return `<details data-type="${ti}">
      <summary><span><code>${esc(typeLabel(t))}</code> <a class="logic-link" href="#" data-logic="${esc(t.pattern)}" title="the rule, proofs and why not">rule ›</a>${t.exact ? "" : ` <span class="other" title="group too large for the exact circuit (> ${info.exact[0]}×${info.exact[1]}): distinct partners not enforced">≈</span>`}</span>
        <span class="num">${t.a}</span><span class="num">${t.b}</span>${bar}<span class="num">${t.contrib >= 0 ? "+" : ""}${fmt(t.contrib, 2)}</span></summary>
      <div class="instances"><div><span class="tag a">A</span><ul>${matchItems(0, A, sideEntries(A, t.pa))}</ul></div>
        <div><span class="tag b">B</span><ul>${matchItems(1, B, sideEntries(B, t.pb))}</ul></div></div>
      <h3>Best matching</h3><ul class="pairs">${pairItems(t, A, B)}</ul></details>`;
  }).join("");
  el.innerHTML = renderSummary(mp) + `
    <p class="hint">DeepLog match rule (<code>relational/deeplog_sim.py</code>, ${info.trained ? "trained" : "untrained"} model
      <code>${esc(String(info.model ?? "default").replace(/^.*?(relational\/)/, "$1"))}</code>): per pattern type, each instance of A is paired with a distinct
      instance of B or left unmatched (cost ε = ${fmt(info.eps, 2)}), ${info.best ? "scored by the best such matching" : "summed over all such matchings"}.
      Similarity <b>${fmt(mp.sim, 3)}</b> (0 = as similar as each model to itself), split exactly over the types below:
      negative = this type makes A and B less alike.
      Per instance: ${info.best ? "whether it has a partner in the best matching" : "probability that it has a partner"}; <b>hover</b> a type to see its best matching
      on the models (same colour = paired, dark = unmatched), or an instance or pair to see just that.</p>
    <div class="pattern-head match-head"><span>pattern type</span><span class="num">A</span><span class="num">B</span><span>contribution</span><span></span></div>
    ${rows}`;
}

function pairColours(t, ks) {
  const A = sideModel(0), B = sideModel(1), items = [];
  for (const k of ks) {
    const [i, j] = t.matches[k], c = PALETTE[pairNo(t, k) % PALETTE.length];
    items.push([0, A, i, c], [1, B, j, c]);
  }
  return colourMaps(items);
}

$("tab-match").addEventListener("mouseover", (e) => {
  if (hoverInstances(e)) return;
  const mp = matchPair();
  if (!mp) return;
  const pair = e.target.closest("li.pair");
  if (pair) {
    const t = mp.types[+pair.closest("details[data-type]").dataset.type];
    preview(pairColours(t, pair.dataset.k.split(",").map(Number)));
    return;
  }
  const sum = e.target.closest("details[data-type] > summary, .say");
  if (sum) preview(typeColours(mp.types[+(sum.dataset.type ?? sum.parentElement.dataset.type)]));
});
$("tab-match").addEventListener("mouseleave", unpreview);
$("tab-match").addEventListener("mouseout", (e) => {
  if (!e.relatedTarget?.closest?.("#tab-match .inst, #tab-match li.pair, #tab-match details[data-type] > summary, #tab-match .say")) unpreview();
});
$("tab-match").addEventListener("click", (e) => {
  const sum = e.target.closest("details[data-type] > summary");
  const mp = matchPair();
  if (sum && mp && !e.target.closest(".inst")) {
    // keep the type's colouring while it is open
    const open = !sum.parentElement.open;
    stick(open ? typeColours(mp.types[+sum.parentElement.dataset.type]) : [null, null]);
    return;
  }
  pickInstances(e);
});

// ---------------------------------------------------------------- logic: rules, proofs, why not
// data/logic/ (relational/explain.py): sources.json has every pattern's clauses as written in
// relational/patterns.pl, per model the proof of every distinct instance and,
// for every feature pattern it lacks, the deepest failure of the rule.

let logic = null, logicPattern = null;      // {sources, models: {key: proofs and why not}}
const modelKey = (m) => m.key;
async function loadLogic(ms) {
  if (!logic) logic = { sources: await (await fetch("data/logic/sources.json")).json(), models: {} };
  await Promise.all(ms.filter((m) => !(m.key in logic.models)).map(async (m) => {
    const r = await fetch(`data/logic/${m.key}.json`);
    logic.models[m.key] = r.ok ? await r.json() : {};
  }));
}
const FEATURE_PATTERNS = ["hole", "boss", "hole_end", "fillet", "bevel", "coaxial", "family",
                          "circular_pattern", "linear_pattern", "plane_gap", "shells"];

// face and edge ids in goal text become hoverable
const linkNodes = (side, text) => esc(text).replace(/\b([fe]\d+)\b/g, `<span class="node" data-side="${side}" data-node="$1">$1</span>`);

function prolog(text) {
  return text.split("\n").map((l) => {
    const k = l.indexOf("%");
    const code = k < 0 ? l : l.slice(0, k), cm = k < 0 ? "" : l.slice(k);
    return esc(code).replace(/^([a-z][A-Za-z0-9_]*)(?=\()/, "<b>$1</b>") + (cm ? `<span class="cm">${esc(cm)}</span>` : "");
  }).join("\n");
}

function proofList(side, steps) {
  return `<ol class="proof">${steps.map(([d, g]) => `<li class="d${d}"><span class="ok">✓</span> ${linkNodes(side, g)}</li>`).join("")}</ol>`;
}

function whyNot(side, m, pat) {
  const w = logic.models[modelKey(m)]?.why_not?.[pat];
  if (!w) return `<p class="other">${FEATURE_PATTERNS.includes(pat) ? "No explanation exported." : "None (not a feature pattern: no explanation)."}</p>`;
  if (!w.chain.length) return `<p class="other">No candidate even starts the rule (its first goal has no solution).</p>`;
  return `<p><b>Why not:</b> the rule gets furthest on this branch:</p>
    <ol class="proof">${w.passed.map((g) => `<li class="d1"><span class="ok">✓</span> ${linkNodes(side, g)}</li>`).join("")}
    ${w.chain.map((g, k) => `<li class="d${Math.min(3, k + 1)} ${k === w.chain.length - 1 ? "fail" : ""}"><span class="${k === w.chain.length - 1 ? "no" : "in"}">${k === w.chain.length - 1 ? "✗" : "▸"}</span> ${linkNodes(side, g)}</li>`).join("")}</ol>
    <p class="other">✓: goals of the rule that succeeded; ▸: entered, failed inside; ✗: the check that failed.</p>`;
}

function sideLogic(side, m, pat) {
  const idxs = m.patterns.map((x, i) => [x, i]).filter(([x]) => x[0] === pat).map(([, i]) => i);
  if (!idxs.length) return whyNot(side, m, pat);
  const proofs = logic.models[modelKey(m)]?.proofs ?? {};
  return groupInstances(m, idxs).map((g) => {
    const key = m.patterns[g.is[0]].join("|"), pr = proofs[key];
    return `<details class="proof-of"><summary class="inst" data-side="${side}" data-is="${g.is.join(",")}">${esc(g.text)}${
      g.is.length > 1 ? ` <span class="count">×${g.is.length}</span>` : ""}</summary>${
      pr ? proofList(side, pr.steps) : "<p class='other'>no proof exported</p>"}</details>`;
  }).join("");
}

async function renderLogic() {
  const el = $("tab-logic");
  const A = sideModel(0), B = sideModel(1);
  if (!logic || !(A.key in logic.models) || !(B.key in logic.models)) {
    el.innerHTML = "<p class='hint'>loading…</p>";
    try { await loadLogic([A, B]); }
    catch (e) { el.innerHTML = `<p class="bad">Could not load data/logic: run <code>python -m viewer.build</code>.</p>`; return; }
    if (sideModel(0) !== A || sideModel(1) !== B) return;     // the selection moved on meanwhile
  }
  const count = (m, p) => m.patterns.filter((x) => x[0] === p).length;
  const names = Object.keys(logic.sources.patterns);
  const order = [...FEATURE_PATTERNS, "body", "surface", "adjacency"].filter((p) => names.includes(p));
  if (!logicPattern || !names.includes(logicPattern))
    logicPattern = order.find((p) => count(A, p) !== count(B, p)) ?? order[0];
  const src = logic.sources.patterns[logicPattern];
  el.innerHTML = `
    <p class="hint">The rules of <code>relational/patterns.pl</code> as written, with the proof of every instance and, where a
      model has none of a pattern, why not: the deepest failure of the rule (<code>relational/explain.pl</code>, a
      meta-interpreter). Numbers in goals are in mm and radians, rounded to 4 digits. <b>Hover</b> a face or edge id
      (<span class="node">f7</span>) or an instance to see it on the model.</p>
    <div class="chips">${order.map((p) => `<button class="chip ${p === logicPattern ? "on" : ""} ${count(A, p) !== count(B, p) ? "differs" : ""}" data-logic="${p}">${p} <span class="other">${count(A, p)}|${count(B, p)}</span></button>`).join("")}</div>
    <h3>Rule</h3>
    ${src.clauses.map((c) => `<pre class="prolog">${prolog(c)}</pre>`).join("")}
    ${src.helpers.length ? `<details class="helpers"><summary>Helper predicates (${src.helpers.length}): ${esc(src.helpers.join(", "))}</summary>
      ${src.helpers.map((h) => logic.sources.defs[h] ? `<pre class="prolog">${prolog(logic.sources.defs[h])}</pre>` : "").join("")}</details>` : ""}
    <div class="instances logic-sides"><div><span class="tag a">A</span> <b>${esc(A.name)}</b>: ${count(A, logicPattern)}
        ${sideLogic(0, A, logicPattern)}</div>
      <div><span class="tag b">B</span> <b>${esc(B.name)}</b>: ${count(B, logicPattern)}
        ${sideLogic(1, B, logicPattern)}</div></div>`;
}

function showLogic(pattern) {
  logicPattern = pattern;
  activateTab("logic");
  renderLogic();
}

$("tab-logic").addEventListener("click", (e) => {
  const chip = e.target.closest("[data-logic]");
  if (chip) { showLogic(chip.dataset.logic); return; }
  pickInstances(e);
});
$("tab-logic").addEventListener("mouseover", (e) => {
  if (hoverInstances(e)) return;
  const n = e.target.closest("span.node[data-side]");
  if (!n) return;
  const sets = [new Set(), new Set()];
  sets[+n.dataset.side] = new Set([n.dataset.node]);
  preview(sets);
});
$("tab-logic").addEventListener("mouseout", (e) => {
  if (!e.relatedTarget?.closest?.("#tab-logic .inst, #tab-logic span.node[data-side]")) unpreview();
});
document.addEventListener("click", (e) => {
  const a = e.target.closest("a.logic-link");
  if (!a) return;
  e.preventDefault();
  e.stopPropagation();
  showLogic(a.dataset.logic);
}, true);

// ---------------------------------------------------------------- pipeline and STEP provenance
// What each stage of canon/extract.py did to A and B (canon.meta.pipeline),
// from the STEP file as declared to the similarity score. Faces, edges and
// STEP ids are links: hover to see them on the model, click to inspect.

const stepCache = new Map();
async function stepFile(m) {
  if (!stepCache.has(m.file)) {
    stepCache.set(m.file, fetch(`data/step/${m.file}`).then((r) => r.text()).then((text) => {
      const data = text.slice(text.indexOf("DATA;")), ents = new Map();
      for (const x of data.matchAll(/#(\d+)\s*=\s*([\s\S]*?);\s*(?=#\d+\s*=|ENDSEC)/g))
        ents.set(+x[1], x[2].replace(/\s+/g, " "));
      const header = text.slice(0, text.indexOf("DATA;")).replace(/^ISO-10303-21;\s*HEADER;\s*/, "").replace(/ENDSEC;\s*$/, "").trim();
      return { ents, header, users: null };
    }));
  }
  return stepCache.get(m.file);
}
const stepRefs = (text) => [...text.replace(/'(?:[^']|'')*'/g, "''").matchAll(/#(\d+)/g)].map((x) => +x[1]);
function stepUsers(f) {
  if (!f.users) {
    f.users = new Map();
    for (const [id, t] of f.ents) for (const r of new Set(stepRefs(t))) {
      if (!f.users.has(r)) f.users.set(r, []);
      f.users.get(r).push(id);
    }
  }
  return f.users;
}
const stepType = (text) => text.startsWith("(") ? "(complex)" : text.split("(")[0].trim();

const sid = (side, id) => `<a class="sid" href="#" data-side="${side}" data-sid="${id}">#${id}</a>`;
const sids = (side, ids, max = 8) => !ids?.length ? "<i>no STEP id</i>" :
  ids.slice(0, max).map((i) => sid(side, i)).join(" + ") + (ids.length > max ? ` + ${ids.length - max} more` : "");
const nodeLink = (side, id) => `<span class="node" data-side="${side}" data-node="${id}">${id}</span>`;
const nodeGroup = (side, ids, text) => ids.length === 1 ? nodeLink(side, ids[0]) :
  `<span class="node" data-side="${side}" data-nodes="${ids.join(" ")}">${text ?? `${ids.length} elements`}</span>`;
const nodesOfStep = (m, id) => Object.entries(m.canon.nodes).filter(([, n]) => n.attrs.prov?.includes(id)).map(([k]) => k);
const plainList = (items, empty = "none") => items.length ? `<ul class="plist">${items.map((x) => `<li>${x}</li>`).join("")}</ul>` : `<p class="hint">${empty}</p>`;
const ndash = "–";

// One record per stage: title, a one-line summary per side (compared to mark
// differing stages) and the details.
const STAGES = [
  { key: "file", title: "STEP file", what: "what the file declares, before any interpretation (canon/stepfile.py)",
    line: (st) => `${st.length_unit ?? "unit?"}, ${st.entities} entities${st.pmi && Object.keys(st.pmi).length ? ", PMI" : ""}${st.styled_items ? ", styled" : ""}`,
    detail: (st, side) => `<table class="kv">
      <tr><td>schema</td><td>${esc(st.schema ?? ndash)}</td></tr>
      <tr><td>originating system</td><td>${esc(st.originating_system ?? ndash)}</td></tr>
      <tr><td>products</td><td>${esc((st.products ?? []).join(", ") || ndash)}</td></tr>
      <tr><td>length unit</td><td>${esc(st.length_unit ?? ndash)}</td></tr>
      <tr><td>uncertainty</td><td>${st.uncertainty != null ? `${fmt(st.uncertainty)} (declared modelling precision)` : "not declared"}</td></tr>
      <tr><td>presentation</td><td>${st.styled_items} styled items, ${st.colours.length} colours, ${st.layers} layers</td></tr>
      <tr><td>PMI</td><td>${Object.entries(st.pmi ?? {}).map(([k, n]) => `${esc(k)} ×${n}`).join(", ") || "none"}</td></tr>
      <tr><td>entities</td><td>${st.entities}: ${Object.entries(st.top_types).map(([k, n]) => `<span class="mono">${esc(k.toLowerCase())}</span> ${n}`).join(", ")}, …</td></tr></table>
      <p><a href="#" class="step-header" data-side="${side}">show the file header ›</a></p>` },
  { key: "read", title: "Reading and checking", what: "OpenCascade's STEP reader; level-0 check (BRepCheck); healing",
    line: (st) => `${st.faces} faces from ${st.step_faces} STEP faces, ${st.valid ? "valid" : `<b class="bad">${st.defects.length} defect${st.defects.length === 1 ? "" : "s"}</b>`}${st.reader_splits?.length ? `, <b>${st.reader_splits.length} split</b>` : ""}`,
    detail: (st, side) => `
      <p>Reader: transferred ${st.reader === "roots" ? "the file's root products" : "its shape representations directly (no product structure)"};
        ${st.faces} faces and ${st.edges} edges.</p>
      <h4>Faces the reader split</h4>${plainList((st.reader_splits ?? []).map((x) =>
        `STEP face ${sids(side, x.prov)} (${esc(x.surface)}) became ${nodeGroup(side, x.nodes, `${x.pieces} faces`)}${x.prov.length ? "" : ` (STEP face not identified, ${x.candidates} candidates)`}`),
        "none: every face read corresponds to one STEP face")}
      <h4>Defects (level-0 check)</h4>${plainList(st.defects.map((d) =>
        `${d.node ? nodeLink(side, d.node) : d.shape} ${sids(side, d.prov)}: <span class="mono">${esc(d.status.join(", "))}</span>`), "none: the shape is valid")}
      <h4>Healing</h4><p class="hint">${esc(st.healing)}</p>` },
  { key: "units", title: "Units", what: "lengths to mm, angles to radians",
    line: (st) => `${st.file_unit ?? "?"} → mm`,
    detail: (st) => `<p>Declared length unit: <b>${esc(st.file_unit ?? "none")}</b>. ${esc(st.note)}.</p>` },
  { key: "recognise", title: "Analytic recognition", what: "B-spline faces and edges that equal a plane, cylinder, … within ε are replaced by it",
    line: (st) => st.faces.length + st.edges.length ? `${st.faces.length} faces, ${st.edges.length} edges recognised` : "nothing to do",
    detail: (st, side) => {
      const grouped = (xs, what) => Object.entries(Object.groupBy(xs, (x) => `${x.from} → ${x.to}`)).map(([k, v]) =>
        `${v.length} ${what}, ${esc(k)}: ${v.slice(0, 40).map((x) => `${nodeLink(side, x.node)} (${sids(side, x.prov, 2)})`).join(", ")}${v.length > 40 ? ", …" : ""}`);
      return `<p class="hint">ε = ${fmt(st.eps_mm)} mm. Recognised elements keep their STEP ids, so the B-spline definition can be inspected.</p>
        ${plainList([...grouped(st.faces, "faces"), ...grouped(st.edges, "edges")], "nothing to do: the file has analytic geometry")}`;
    } },
  { key: "merge", title: "Merging and cleanup", what: "adjacent faces on the same surface, and edges between the same faces on the same curve, become one; seams go",
    line: (st) => `faces ${st.faces_before}→${st.faces_after}, edges ${st.edges_before}→${st.edges_after}`,
    detail: (st, side) => `
      <h4>Merged faces</h4>${plainList(st.faces.map((x) => `${nodeLink(side, x.node)} (${esc(x.surface)}) ← ${x.count} faces ${sids(side, x.from)}`), "none")}
      <h4>Merged edges</h4>${plainList(st.edges.slice(0, 60).map((x) => `${nodeLink(side, x.node)} (${esc(x.curve)}) ← ${x.count} edges ${sids(side, x.from)}`).concat(st.edges.length > 60 ? [`… ${st.edges.length - 60} more`] : []), "none")}
      <h4>Dropped edges and vertices</h4>${plainList(Object.entries(st.dropped_counts).filter(([, n]) => n).map(([k, n]) =>
        `${n} ${k === "seam" ? "seams (where a closed surface's parametrisation meets itself)" : k === "degenerated" ? "degenerated edges (zero length, e.g. at a cone's apex)" : k === "split_vertices" ? "vertices that only marked where a merged edge was split (e.g. by a seam)" : "edges inside merged faces"}${k === "split_vertices" ? "" : `: ${sids(side, st.dropped[k], 12)}`}`), "none")}` },
  { key: "normalise", title: "Pose and scale", what: "positions relative to the centroid, sizes relative to the radius of gyration L",
    line: (st) => `L = ${fmt(st.scale_L_mm, 4)} mm`,
    detail: (st) => `<p>Centroid (${st.centroid_mm.map((x) => fmt(x, 4)).join(", ")}) mm; L = ${fmt(st.scale_L_mm, 5)} mm. ${esc(st.note)}.</p>` },
  { key: "reference", title: "Canonical graph", what: "L1 faces and edges with shared L2 reference nodes",
    line: (st) => `${st.faces} faces, ${st.edges} edges, ${st.axes} axes, ${st.planes} planes`,
    detail: (st) => `<p>${st.bodies} bodies, ${st.faces} faces, ${st.edges} edges, ${st.vertices} vertices; reference nodes:
      ${st.directions} directions, ${st.axes} axes, ${st.planes} planes, ${st.centres} centres. ${esc(st.note)}.</p>
      <p><a href="#" data-goto="labels">node labels ›</a></p>` },
  { key: "patterns", title: "Relational patterns", what: "relational/patterns.pl derives instances from the graph",
    line: (_, m) => `${m.patterns.length} instances, ${new Set(m.patterns.map((p) => p[0])).size} kinds`,
    detail: (_, side, m) => `<p>${Object.entries(Object.groupBy(m.patterns, (p) => p[0])).map(([k, v]) => `${esc(k)} ×${v.length}`).join(", ")}.</p>
      <p><a href="#" data-goto="patterns">instances ›</a> &nbsp; <a href="#" data-goto="logic">rules, proofs, why not ›</a></p>` },
];

function renderPipeline() {
  const A = sideModel(0), B = sideModel(1), mp = matchPair();
  const stage = (m, key) => key === "patterns" ? {} : m.canon.meta.pipeline?.find((s) => s.step === key);
  if (!A.canon.meta.pipeline || !B.canon.meta.pipeline) {
    $("tab-pipeline").innerHTML = `<p class="hint">No pipeline log: re-run <code>canon.extract</code> and <code>viewer.build</code>.</p>`;
    return;
  }
  const rows = STAGES.map((S, k) => {
    const sa = stage(A, S.key), sb = stage(B, S.key);
    const la = S.line(sa, A), lb = S.line(sb, B);
    return `<details class="stage${la !== lb ? " differs" : ""}" data-stage="${S.key}">
      <summary><span class="num">${k + 1}</span><span class="title">${S.title}</span>
        <span class="a">${la}</span><span class="b">${lb}</span></summary>
      <p class="hint what">${esc(S.what)}</p>
      <div class="cols"><div>${S.detail(sa, 0, A)}</div><div>${S.detail(sb, 1, B)}</div></div></details>`;
  }).join("");
  $("tab-pipeline").innerHTML = `
    <p class="hint">From the STEP file to the similarity score: what each stage of <code>canon/extract.py</code>
      did to A and B. Stages whose outcome differs are marked. Expand a stage for the elements it changed;
      <b>hover</b> a face, edge or STEP id (<span class="mono">#17</span>) to see it on the model, <b>click</b>
      to inspect it, with its history and its lines in the file.</p>
    <div class="stage-head"><span></span><span>stage</span><span><span class="tag a">A</span> ${esc(A.name)}</span><span><span class="tag b">B</span> ${esc(B.name)}</span></div>
    ${rows}
    <details class="stage" data-stage="similarity"><summary><span class="num">${STAGES.length + 1}</span><span class="title">Similarity</span>
      <span class="ab">${mp ? `match ${fmt(mp.sim, 3)}: ${esc(verdict(mp.sim))}` : "–"}</span></summary>
      <p class="hint what">the DeepLog match rule over the pattern instances, and every other method</p>
      <p><a href="#" data-goto="match">correspondence and summary ›</a> &nbsp; <a href="#" data-goto="matrix">distance matrix ›</a></p></details>`;
}

// the STEP entity tree: each entity a <details>, its references expanded on demand
function entityHtml(side, f, id, open = false) {
  const t = f.ents.get(id);
  if (t == null) return `<div class="ent missing">#${id} (not in the file)</div>`;
  const shown = t.length > 260 ? t.slice(0, 260) + " …" : t;
  const body = esc(shown).replace(/#(\d+)/g, (_, r) => `<a class="sref" href="#" data-side="${side}" data-sid="${r}">#${r}</a>`)
    .replace(/^([A-Z_0-9]+)/, "<b>$1</b>");
  const leaf = stepRefs(t).length === 0;
  return `<details class="ent${leaf ? " leaf" : ""}" data-side="${side}" data-id="${id}"${open ? " open" : ""}>
    <summary><span class="eid">#${id}</span> = ${body}</summary></details>`;
}
function fillEntity(d) {
  if (d.dataset.filled || !d.open) return;
  d.dataset.filled = 1;
  const f = stepCache.get(sideModel(+d.dataset.side).file);
  f.then((f) => {
    const kids = [...new Set(stepRefs(f.ents.get(+d.dataset.id) ?? ""))];
    d.insertAdjacentHTML("beforeend", `<div class="kids">${kids.map((k) => entityHtml(d.dataset.side, f, k)).join("")}</div>`);
  });
}
document.addEventListener("toggle", (e) => { if (e.target.matches?.("details.ent")) fillEntity(e.target); }, true);

async function stepSection(side, m, ids) {
  if (!ids?.length) return `<p class="hint">No STEP id recorded for this element.</p>`;
  const f = await stepFile(m);
  const users = stepUsers(f);
  return ids.map((id) => {
    const by = (users.get(id) ?? []).map((u) => `${sid(side, u)} <span class="mono">${esc(stepType(f.ents.get(u)).toLowerCase())}</span>`);
    return `<div class="step-ent">${entityHtml(side, f, id, true)}
      <p class="hint">referenced by ${by.join(", ") || "nothing"}</p></div>`;
  }).join("");
}

// the stages that touched a canonical element
function history(m, node) {
  const P = Object.fromEntries((m.canon.meta.pipeline ?? []).map((s) => [s.step, s])), out = [];
  for (const x of P.read?.reader_splits ?? []) if (x.nodes.includes(node))
    out.push(`Reading: the reader split STEP face #${x.prov.join(", #")} (${x.surface}) into ${x.pieces} faces; this is one of them`);
  for (const d of P.read?.defects ?? []) if (d.node === node) out.push(`Check: defect ${d.status.join(", ")}`);
  for (const x of [...(P.recognise?.faces ?? []), ...(P.recognise?.edges ?? [])]) if (x.node === node)
    out.push(`Recognition: ${x.from} in the file, recognised as ${x.to}`);
  for (const x of [...(P.merge?.faces ?? []), ...(P.merge?.edges ?? [])]) if (x.node === node)
    out.push(`Merging: ${x.count} ${node[0] === "f" ? "faces" : "edges"} (STEP #${x.from.join(", #")}) merged into this one`);
  return out.length ? out : ["taken over unchanged: one STEP element, analytic, no repairs"];
}

async function inspectStep(side, id) {
  const m = sideModel(side), nodes = nodesOfStep(m, id);
  const sets = [null, null];
  sets[side] = new Set(nodes);
  stick(sets);
  $("tab-inspect").innerHTML = `<p><span class="tag ${side ? "b" : "a"}">${side ? "B" : "A"}</span> <b>${esc(m.name)}</b>,
      STEP entity <code>#${id}</code> in <span class="mono">${esc(m.file)}</span></p>
    <p>Canonical elements built from it: ${nodes.map((n) => nodeLink(side, n)).join(", ") || "none (not a face or an edge, or dropped)"}</p>
    <div id="step-here">loading…</div>`;
  activateTab("inspect");
  $("step-here").innerHTML = await stepSection(side, m, [id]);
}

async function showHeader(side) {
  const m = sideModel(side), f = await stepFile(m);
  $("tab-inspect").innerHTML = `<p><span class="tag ${side ? "b" : "a"}">${side ? "B" : "A"}</span> <b>${esc(m.name)}</b>,
    header of <span class="mono">${esc(m.file)}</span></p><pre class="step-header">${esc(f.header)}</pre>`;
  activateTab("inspect");
}

function previewLink(el) {
  const side = +el.dataset.side, sets = [new Set(), new Set()];
  if (el.dataset.sid) sets[side] = new Set(nodesOfStep(sideModel(side), +el.dataset.sid));
  else sets[side] = new Set(el.dataset.nodes ? el.dataset.nodes.split(" ") : [el.dataset.node]);
  preview(sets);
}
const LINKS = "span.node[data-side], a.sid, a.sref";
for (const id of ["tab-pipeline", "tab-inspect"]) {
  $(id).addEventListener("mouseover", (e) => { const el = e.target.closest(LINKS); if (el) previewLink(el); });
  $(id).addEventListener("mouseout", (e) => { if (e.target.closest(LINKS) && !e.relatedTarget?.closest?.(LINKS)) unpreview(); });
  $(id).addEventListener("click", (e) => {
    const el = e.target.closest(`${LINKS}, a[data-goto], a.step-header`);
    if (!el) return;
    e.preventDefault();
    if (el.dataset.goto) { activateTab(el.dataset.goto); if (el.dataset.goto === "logic") renderLogic(); return; }
    if (el.classList.contains("step-header")) { showHeader(+el.dataset.side); return; }
    if (el.dataset.sid) { inspectStep(+el.dataset.side, +el.dataset.sid); return; }
    if (el.dataset.node) inspect(+el.dataset.side, el.dataset.node);
  }, true);
}

// ---------------------------------------------------------------- inspect a face

function inspect(side, node) {
  document.querySelectorAll(".inst.picked").forEach((x) => x.classList.remove("picked"));
  if (!node) { stick([null, null]); $("tab-inspect").innerHTML = inspectHint; return; }
  const m = sideModel(side), info = m.canon.nodes[node];
  const sets = [null, null];
  sets[side] = new Set([node]);
  stick(sets);
  const v = (x) => Array.isArray(x) ? `(${x.map((y) => fmt(y, 4)).join(", ")})` : typeof x === "number" ? fmt(x, 5) : String(x);
  const idxs = m.patterns.map((_, i) => i).filter((i) => m.support[i].includes(node));
  // edges bounding this face, with their attributes
  const edges = Object.entries(m.canon.nodes).filter(([id]) => id[0] === "e" &&
    m.support.some((s, i) => m.patterns[i][0] === "adjacency" && s.includes(id) && s.includes(node)));
  $("tab-inspect").innerHTML = `
    <p><span class="tag ${side ? "b" : "a"}">${side ? "B" : "A"}</span> <b>${esc(m.name)}</b>,
      ${node[0] === "e" ? "edge" : "face"} <code>${esc(node)}</code> <span class="mono">${esc(info?.label ?? "")}</span></p>
    <table>${Object.entries(info?.attrs ?? {}).filter(([k]) => k !== "prov").map(([k, x]) =>
      `<tr><td class="mono">${esc(k)}</td><td class="mono">${esc(v(x))}</td></tr>`).join("")}</table>
    <h3>Pipeline history</h3><ul>${history(m, node).map((x) => `<li>${esc(x)}</li>`).join("")}</ul>
    <h3>In the STEP file (${(info?.attrs?.prov ?? []).map((i) => sid(side, i)).join(", ") || "no id"})</h3>
    <div id="step-here" class="hint">loading…</div>
    <h3>Pattern instances using this face (${idxs.length})</h3>
    <ul class="mono">${instItems(side, m, groupInstances(m, idxs), node)}</ul>
    <h3>Bounding edges (${edges.length})</h3>
    <ul class="mono">${edges.map(([id, n]) =>
      `<li class="node" data-side="${side}" data-node="${id}">${esc(id)} ${esc(n.label)}${n.attrs.dihedral != null ? `, dihedral ${fmt(n.attrs.dihedral, 3)}` : ""}${n.attrs.length != null ? `, length ${fmt(n.attrs.length, 3)} mm` : ""}</li>`).join("") || "<li>none</li>"}</ul>
    <p class="hint">Identical instances are collapsed (×n); expand one to see each instance's support
      (its other faces and edges). Hover an entry to see it on the model. Click empty space in a view to clear.</p>`;
  activateTab("inspect");
  stepSection(side, m, info?.attrs?.prov).then((h) => { const el = $("step-here"); if (el) { el.className = ""; el.innerHTML = h; } });
}
const inspectHint = `<p class="hint">Click a face in either view (or a face, edge or STEP id elsewhere) to see
  its canonical attributes, the pipeline stages that touched it, its lines in the STEP file, its bounding
  edges and every pattern instance derived from it.</p>`;

$("tab-inspect").addEventListener("mouseover", (e) => {
  if (hoverInstances(e)) return;
  const li = e.target.closest("li.node");
  if (!li) return;
  const side = +li.dataset.side, sets = [null, null];
  sets[side] = new Set([li.dataset.node]);
  preview(sets);
});
$("tab-inspect").addEventListener("mouseout", (e) => {
  if (!e.relatedTarget?.closest?.("#tab-inspect .inst, #tab-inspect li.node")) unpreview();
});
$("tab-inspect").addEventListener("click", (e) => {
  const li = e.target.closest("li.node[data-node]");
  if (li && !e.target.closest(".inst")) { inspect(+li.dataset.side, li.dataset.node); return; }
  pickInstances(e);
});

// ---------------------------------------------------------------- canonical graph drawing
// Faces as nodes (size ~ sqrt(area), colour = surface type), edges as links
// (colour = convexity), optional reference nodes (axes, planes, centres).
// "correspondence" colours faces and edges by the match explanation: the
// surface pattern pairs faces, the adjacency pattern pairs edges; B is laid out
// from its partners' positions in A.

const SURF_COLOUR = { plane: "#8da0b6", cylinder: "#e39b4a", cone: "#6bb36b", sphere: "#9b6bc4",
                      torus: "#d677a8", bspline: "#d0453c", other: "#555" };
const CONV_COLOUR = { convex: "#2b3a55", concave: "#d0453c", smooth: "#7cbf7c" };
const REF_SHAPE = { axis: "diamond", plane: "round-rectangle", centre: "triangle" };
const graphs = [null, null];
let graphDirty = true;

const pairColour = (k) => k < PALETTE.length ? `#${PALETTE[k].getHexString()}` : `hsl(${Math.round((k * 137.5) % 360)}, 65%, 50%)`;

// k-th matched pair of each type -> {colour, p}, per side, for faces (surface) and edges
// (adjacency); p is the pair's marginal probability under the match distribution, so a
// best-assignment pair the model is unsure of can be drawn faded.
function correspondence() {
  const mp = matchPair(), out = [new Map(), new Map()];
  if (!mp) return null;
  const A = sideModel(0), B = sideModel(1);
  let k = 0;
  for (const pat of ["surface", "adjacency"]) for (const t of mp.types.filter((t) => t.pattern === pat)) {
    const byPair = new Map();                     // one colour per (orbit) pair
    t.matches.forEach(([i, j, p], n) => {
      const o = pairNo(t, n);
      const c = byPair.get(o) ?? byPair.set(o, { colour: pairColour(k++), p: p ?? 1 }).get(o);
      out[0].set(A.support[i][0], c);
      out[1].set(B.support[j][0], c);
    });
  }
  return out;
}

function graphElements(side, m, opts, corr) {
  const n = m.canon.nodes, els = [];
  const faces = Object.keys(n).filter((id) => id[0] === "f");
  const areas = faces.map((f) => n[f].attrs.area ?? 0), amax = Math.max(...areas, 1e-9);
  const alpha = (p) => 0.15 + 0.85 * p;                // marginal -> fill opacity
  faces.forEach((f, k) => {
    const c = corr?.[side].get(f);
    els.push({ group: "nodes", data: { id: f, kind: "face",
      colour: corr ? c?.colour ?? "#2b2b2b" : SURF_COLOUR[n[f].attrs.surface] ?? SURF_COLOUR.other,
      alpha: c ? alpha(c.p) : 1, label: c ? `${f} ${c.p.toFixed(2)}` : f,
      size: 12 + 28 * Math.sqrt(areas[k] / amax) } });
  });
  for (const [e, ...fs] of m.canon.graph.bounds) {
    const a = fs[0], b = fs[1] ?? fs[0];
    els.push({ group: "edges", data: { id: e, source: a, target: b, kind: "edge",
      colour: corr ? (corr[side].has(e) ? "#9aa3ae" : "#d0453c") : CONV_COLOUR[n[e]?.attrs.convexity] ?? "#999",
      style: n[e]?.attrs.convexity === "smooth" ? "dashed" : "solid", width: corr && !corr[side].has(e) ? 3 : 2,
      alpha: corr?.[side].has(e) ? alpha(corr[side].get(e).p) : 1 } });
  }
  if (opts.refs) for (const [r, type, members] of m.canon.graph.refs) {
    if (members.length < 2) continue;                 // shared references only
    els.push({ group: "nodes", data: { id: r, kind: "ref", shape: REF_SHAPE[type], label: r, colour: "#fff", size: 10 } });
    for (const x of members) if (x[0] === "f") els.push({ group: "edges", data: { id: `${r}-${x}`, source: r, target: x, kind: "ref" } });
      else {                                          // an edge member: link to its faces
        const b = m.canon.graph.bounds.find(([e]) => e === x);
        if (b) els.push({ group: "edges", data: { id: `${r}-${x}`, source: r, target: b[1], kind: "ref" } });
      }
  }
  return els;
}

const GRAPH_STYLE = [
  { selector: "node[kind = 'face']", style: { "background-color": "data(colour)", "background-opacity": "data(alpha)", width: "data(size)", height: "data(size)",
      label: "data(label)", "font-size": 8, color: "#333", "text-valign": "center", "text-halign": "center",
      "text-outline-color": "#fff", "text-outline-width": 1.5, "border-width": 1, "border-color": "#fff" } },
  { selector: "node[kind = 'ref']", style: { shape: "data(shape)", width: 10, height: 10, "background-color": "#fff",
      "border-width": 1.5, "border-color": "#777", label: "data(label)", "font-size": 7, color: "#777", "text-valign": "top" } },
  { selector: "edge[kind = 'edge']", style: { "line-color": "data(colour)", "line-opacity": "data(alpha)", width: "data(width)", "line-style": "data(style)",
      "curve-style": "bezier", "control-point-step-size": 8, "loop-direction": "0deg", "loop-sweep": "40deg" } },
  { selector: "edge[kind = 'ref']", style: { "line-color": "#c9c9c9", width: 0.8, "line-style": "dotted", "curve-style": "straight" } },
  { selector: "node.hi", style: { "border-color": "#ffc21a", "border-width": 4, "z-index": 9 } },
  { selector: "edge.hi", style: { "line-color": "#ffc21a", width: 5, "z-index": 9 } },
  { selector: ".dim", style: { opacity: 0.25 } },
  { selector: "edge.hub", style: { opacity: 0.12 } },
  { selector: "node.small", style: { "font-size": 6 } },
];

let cytoscape = null;
async function renderGraphs() {
  if ($("tab-labels").classList.contains("hidden")) { graphDirty = true; return; }
  graphDirty = false;
  cytoscape ??= (await import("https://cdn.jsdelivr.net/npm/cytoscape@3.30.2/dist/cytoscape.esm.min.mjs")).default;
  const opts = { refs: $("graph-refs").checked }, mode = $("graph-mode").value;
  const corr = mode === "match" ? correspondence() : null;
  $("graph-legend").innerHTML = corr ? `faces in the same colour are paired, one to one and jointly with the edges between them: the
      pairing maximises what the face pairs and the preserved edge pairs contribute to the match, so neighbours pair
      with neighbours (identical copies, like a gear's teeth, pair as whole blocks). The number and the fill strength
      give the pair's probability under the per-type match distribution (faded = another pairing is nearly as
      likely). Dark faces are unmatched; grey edges are paired along with their faces (<code>adjacency</code>),
      red ones unpaired. B is laid out with each matched face at its partner's place in A. Hover to see an element's partner.`
    : !matchPair() && mode === "match" ? "no match explanation for this pair"
    : Object.entries(SURF_COLOUR).map(([k, c]) => `<span class="swatch" style="background:${c}"></span>${k}`).join(" ") +
      " &nbsp; edges: " + Object.entries(CONV_COLOUR).map(([k, c]) => `<span class="eswatch" style="border-color:${c}${k === "smooth" ? ";border-top-style:dashed" : ""}"></span>${k}`).join(" ");
  const posA = new Map();
  for (const side of [0, 1]) {
    const m = sideModel(side);
    graphs[side]?.destroy();
    const nf = Object.keys(m.canon.nodes).filter((id) => id[0] === "f").length;
    $(`graph-${side}-title`).innerHTML = `<span class="tag ${side ? "b" : "a"}">${side ? "B" : "A"}</span> ${esc(m.name)}: ${nf} faces, ${m.canon.graph.bounds.length} edges`;
    const cy = graphs[side] = cytoscape({ container: $(`graph-${side}`), elements: graphElements(side, m, opts, corr || null),
      style: GRAPH_STYLE, minZoom: 0.1, maxZoom: 6 });
    // B starts from its partners' positions in A (correspondence mode), so matched parts line up
    let layout = { name: "cose", animate: false, randomize: true, nodeRepulsion: () => 6000, idealEdgeLength: () => 30, numIter: 1500, padding: 12 };
    if (side === 1 && corr) {
      const byColour = new Map([...corr[0]].map(([id, c]) => [c, id]));
      const pinned = cy.collection();
      cy.nodes().forEach((v) => { const p = posA.get(byColour.get(corr[1].get(v.id()))); if (p) { v.position({ ...p }); pinned.merge(v); } });
      if (pinned.length) {
        // the unmatched faces start near the centre of their pinned neighbours; only they move
        cy.nodes().difference(pinned).forEach((v) => {
          const nb = v.neighborhood("node").intersection(pinned);
          if (nb.length) v.position({ x: nb.reduce((s, x) => s + x.position().x, 0) / nb.length + 20 * Math.random(),
                                      y: nb.reduce((s, x) => s + x.position().y, 0) / nb.length + 20 * Math.random() });
        });
        pinned.lock();
        const ringA = graphs[0]?.scratch("ring"), startColour = ringA && corr[0].get(ringA[0]);
        const start = startColour && [...corr[1]].find(([, c]) => c === startColour)?.[0];
        layout = { ...layout, randomize: false, numIter: 600, initialTemp: 40, start };
      }
      runLayout(cy, layout);
      pinned.unlock();
      cy.fit(undefined, 12);
    } else runLayout(cy, layout);
    if (side === 0) cy.nodes().forEach((v) => posA.set(v.id(), { ...v.position() }));
    cy.on("mouseover", "node[kind = 'face'], edge[kind = 'edge']", (e) => {
      const sets = [new Set(), new Set()];
      sets[side] = new Set([e.target.id()]);
      if (corr) {                                     // also the partner on the other side
        const c = corr[side].get(e.target.id());
        if (c) sets[1 - side] = new Set([...corr[1 - side]].filter(([, x]) => x === c).map(([id]) => id));
        graphHighlight(sets);
      }
      preview(sets);
    });
    cy.on("mouseout", "node, edge", () => { unpreview(); if (corr) graphHighlight(sticky.map((s) => s instanceof Set ? s : new Set())); });
    cy.on("tap", "node[kind = 'face'], edge[kind = 'edge']", (e) => inspect(side, e.target.id()));
  }
  graphHighlight(sticky.map((s) => s instanceof Set ? s : new Set()));
}

// Faces adjacent to a large share of all faces (a gear's top and bottom) pull
// everything into a disc: the layout ignores their edges, which are drawn
// faintly, and puts them in the middle; the rest (e.g. the ring of teeth) shows.
function runLayout(cy, layout) {
  const faces = cy.nodes("[kind = 'face']"), nf = faces.length;
  if (nf > 60) faces.addClass("small");
  const hubs = nf < 24 ? cy.collection() : faces.filter((v) => v.connectedEdges("[kind = 'edge']").connectedNodes().length > Math.max(12, 0.25 * nf));
  if (!hubs.length) { cy.layout(layout).run(); return; }
  const hubEdges = hubs.connectedEdges().addClass("hub");
  const rest = cy.elements().difference(hubs).difference(hubEdges);
  const comps = rest.components().sort((a, b) => b.nodes().length - a.nodes().length), big = comps[0];
  const deg = big ? 2 * big.edges().length / big.nodes().length : 99;
  if (big && big.nodes().length > 20 && deg <= 2.5) {
    // a ring (the teeth): place it on a circle in traversal order, from `start` if given
    const order = [], seen = new Set();
    let v = (layout.start && big.getElementById(layout.start).nonempty() ? big.getElementById(layout.start) : big.nodes()[0]);
    const stack = [v];
    while (stack.length) {
      v = stack.pop();
      if (seen.has(v.id())) continue;
      seen.add(v.id()); order.push(v);
      v.neighborhood("node").intersection(big.nodes()).filter((u) => !seen.has(u.id())).sort((a, b) => b.degree() - a.degree()).forEach((u) => stack.push(u));
    }
    const n = order.length, r = Math.max(80, n * 14 / (2 * Math.PI));
    cy.nodes().unlock();
    order.forEach((u, k) => u.position({ x: r * Math.cos(2 * Math.PI * k / n - Math.PI / 2), y: r * Math.sin(2 * Math.PI * k / n - Math.PI / 2) }));
    cy.scratch("ring", order.map((u) => u.id()));
    comps.slice(1).forEach((c, k) => c.nodes().forEach((u, j) => u.position({
      x: 0.45 * r * Math.cos(2 * Math.PI * (k + 0.5) / Math.max(comps.length - 1, 1)) + 12 * j,
      y: 0.45 * r * Math.sin(2 * Math.PI * (k + 0.5) / Math.max(comps.length - 1, 1)) })));
    hubs.forEach((u, k) => u.position({ x: 30 * (k - (hubs.length - 1) / 2), y: 0 }));
  } else {
    rest.layout({ ...layout, fit: false }).run();
    const bb = rest.boundingBox(), cx = (bb.x1 + bb.x2) / 2, cy0 = (bb.y1 + bb.y2) / 2;
    hubs.forEach((u, k) => { if (!u.locked()) u.position({ x: cx + 30 * (k - (hubs.length - 1) / 2), y: cy0 }); });
  }
  cy.fit(undefined, 12);
}

function graphHighlight(sets) {
  graphs.forEach((cy, side) => {
    if (!cy) return;
    cy.elements().removeClass("hi");
    for (const id of sets[side] ?? []) cy.getElementById(id).addClass("hi");
  });
}

$("graph-mode").onchange = renderGraphs;
$("graph-refs").onchange = renderGraphs;
$("graph-fit").onclick = () => graphs.forEach((cy) => cy?.fit(undefined, 12));

// ---------------------------------------------------------------- canonical graph labels

function renderLabels() {
  const { group: g, a, b } = state;
  const A = g.models[a].canon, B = g.models[b].canon;
  const keys = [...new Set([...Object.keys(A.labels), ...Object.keys(B.labels)])].sort();
  const metaKeys = [...new Set([...Object.keys(A.meta), ...Object.keys(B.meta)])].filter((k) => k !== "source");
  const v = (x) => (typeof x === "number" ? fmt(x, 4) : x === undefined ? "–" : String(x));
  const tr = (k, x, y, label) => `<tr class="${v(x) !== v(y) ? "diff" : ""}"${label ? ` data-label="${esc(k)}"` : ""}><td class="mono">${esc(k)}</td>
      <td class="num ${k === "valid" && x === false ? "bad" : ""}">${esc(v(x))}</td>
      <td class="num ${k === "valid" && y === false ? "bad" : ""}">${esc(v(y))}</td></tr>`;
  $("labels-table").innerHTML = `
    <p class="hint">Node labels of the canonical graph (<code>canon/extract.py</code>), the vocabulary of
      <code>types-canon</code> and the first round of <code>wl3-canon</code>. Differing rows are highlighted.
      Hover a face or edge label to see those nodes on the models.</p>
    <table><tr><th>node label</th><th class="num">A</th><th class="num">B</th></tr>
      ${keys.map((k) => tr(k, A.labels[k] ?? 0, B.labels[k] ?? 0, true)).join("")}
      <tr class="section"><td colspan="3">extraction metadata</td></tr>
      ${metaKeys.map((k) => tr(k, A.meta[k], B.meta[k])).join("")}</table>`;
}

const labelNodes = (side, label) =>
  new Set(Object.entries(sideModel(side).canon.nodes).filter(([, n]) => n.label === label).map(([id]) => id));
$("labels-table").addEventListener("mouseover", (e) => {
  const tr = e.target.closest("tr[data-label]");
  if (tr) preview([labelNodes(0, tr.dataset.label), labelNodes(1, tr.dataset.label)]);
});
$("labels-table").addEventListener("mouseout", (e) => {
  if (!e.relatedTarget?.closest?.("tr[data-label]")) unpreview();
});

// ---------------------------------------------------------------- design and export

function renderDesign() {
  const { group: g, a, b } = state;
  const A = g.models[a], B = g.models[b];
  const v = (x) => (x === undefined ? "–" : typeof x === "object" ? JSON.stringify(x) : typeof x === "number" ? fmt(x, 4) : String(x));
  const block = (title, x, y) => {
    const keys = [...new Set([...Object.keys(x), ...Object.keys(y)])];
    if (!keys.length) return `<tr class="section"><td colspan="3">${title}: none</td></tr>`;
    return `<tr class="section"><td colspan="3">${title}</td></tr>` + keys.map((k) =>
      `<tr class="${v(x[k]) !== v(y[k]) ? "diff" : ""}"><td class="mono">${esc(k)}</td>
        <td class="num">${esc(v(x[k]))}</td><td class="num">${esc(v(y[k]))}</td></tr>`).join("");
  };
  const { surface_types: sa, ...sigA } = A.signature;
  const { surface_types: sb, ...sigB } = B.signature;
  $("tab-design").innerHTML = `
    <p class="hint">${state.coll.design_note} Differing rows are highlighted.</p>
    <table><tr><th></th><th class="num">A: ${esc(A.name)}</th><th class="num">B: ${esc(B.name)}</th></tr>
      ${block("design parameters", A.design, B.design)}
      ${block("export variant", A.export, B.export)}
      ${block("B-rep signature", sigA, sigB)}
      ${block("faces per surface type", sa, sb)}
      ${block("other", { volume: A.volume, file: A.file, triangles: A.triangles },
                       { volume: B.volume, file: B.file, triangles: B.triangles })}</table>`;
}

// ---------------------------------------------------------------- distance matrix

function cellColor(x, mx) {
  const t = x == null ? 0 : x / mx;
  return [x == null ? "#eee" : `rgb(${Math.round(255 - 190 * t)},${Math.round(255 - 140 * t)},${Math.round(255 - 40 * t)})`, t];
}

function renderMatrix() {
  const { group: g, a, b } = state;
  const src = $("matrix-source").value;
  const m = src.startsWith("truth:") ? g.truth[src.slice(6)] : g.dist[src];
  const el = $("matrix");
  if (!m) { el.innerHTML = `<p class="hint">${esc(src)} is not available here.</p>`; return; }
  const n = g.models.length, mx = groupMax(m);
  if (n > 60) return renderMatrixCanvas(el, g, m, mx, a, b);
  const big = n > 16;
  el.classList.toggle("big", big);
  el.classList.remove("canvas");
  el.style.gridTemplateColumns = `minmax(60px,${big ? 190 : 140}px) repeat(${n}, minmax(${big ? 12 : 34}px,1fr))`;
  let html = "<div></div>" + g.models.map((x, j) => `<div class="collab ${j === b ? "b" : ""}" title="${esc(x.name)}">${esc(x.name)}</div>`).join("");
  m.forEach((row, i) => {
    html += `<div class="rowlab ${i === a ? "a" : ""}" title="${esc(g.models[i].name)}">${esc(g.models[i].name)}</div>`;
    row.forEach((x, j) => {
      const [bg, t] = cellColor(x, mx);
      html += `<div class="cell ${i === a && j === b ? "sel" : ""}" data-i="${i}" data-j="${j}"
        style="background:${bg};color:${t > 0.6 ? "#fff" : "#1d2330"}" title="${esc(g.models[i].name)} → ${esc(g.models[j].name)}: ${fmt(x, 4)}">${x == null || big ? "" : fmt(x, 2)}</div>`;
    });
  });
  el.innerHTML = html;
}

function renderMatrixCanvas(el, g, m, mx, a, b) {
  // large groups: one pixel block per cell, group boundaries as lines, hover for names
  const n = g.models.length, px = Math.max(2, Math.min(6, Math.floor(900 / n))), size = n * px;
  el.classList.add("canvas");
  el.style.gridTemplateColumns = "";
  el.innerHTML = `<p class="hint">${n} models: hover a cell for the pair, click to select it.
    ${g.models[0].group ? "Lines separate the groups." : ""} <span id="matrix-at"></span></p><canvas width="${size}" height="${size}"></canvas>`;
  const cv = el.querySelector("canvas"), ctx = cv.getContext("2d");
  m.forEach((row, i) => row.forEach((x, j) => { ctx.fillStyle = cellColor(x, mx)[0]; ctx.fillRect(j * px, i * px, px, px); }));
  ctx.strokeStyle = "rgba(29,35,48,0.35)";
  ctx.lineWidth = 1;
  g.models.forEach((x, i) => {
    if (i && x.group !== g.models[i - 1].group) {
      ctx.beginPath(); ctx.moveTo(0, i * px + 0.5); ctx.lineTo(size, i * px + 0.5);
      ctx.moveTo(i * px + 0.5, 0); ctx.lineTo(i * px + 0.5, size); ctx.stroke();
    }
  });
  ctx.strokeStyle = "#1d2330"; ctx.lineWidth = 2;
  ctx.strokeRect(b * px, a * px, px, px);
  const at = (e) => {
    const r = cv.getBoundingClientRect();
    const j = Math.floor((e.clientX - r.left) / (r.width / n)), i = Math.floor((e.clientY - r.top) / (r.height / n));
    return i >= 0 && j >= 0 && i < n && j < n ? [i, j] : null;
  };
  cv.onmousemove = (e) => {
    const p = at(e);
    $("matrix-at").textContent = p ? `${g.models[p[0]].name} → ${g.models[p[1]].name}: ${fmt(m[p[0]][p[1]], 4)}` : "";
  };
  cv.onclick = (e) => { const p = at(e); if (p && p[0] !== p[1]) select(p[0], p[1]); };
}

$("matrix").addEventListener("click", (e) => {
  const c = e.target.closest(".cell");
  if (!c || c.dataset.i === c.dataset.j) return;
  select(+c.dataset.i, +c.dataset.j);
});

// ---------------------------------------------------------------- selection and state

function info(m) {
  const s = m.signature, meta = m.canon.meta;
  return `${s.faces} faces · ${s.edges} edges · ${s.solids} solid${s.solids === 1 ? "" : "s"}` +
    (Object.entries(m.export).some(([, v]) => typeof v !== "object") ? ` · export: ${esc(Object.entries(m.export)
      .filter(([, v]) => typeof v !== "object").map(([k, v]) => `${k}=${v}`).join(", "))}` : "") +
    (meta.valid === false ? ` · <span class="bad" title="OpenCascade's reading of this file is not a valid shape">invalid after reading</span>` : "");
}

function renderAll() {
  const g = state.group;
  $("model-a").value = state.other ? state.ia : state.a;
  $("model-b").value = state.other ? state.ib : state.b;
  $("info-a").innerHTML = info(g.models[state.a]);
  $("info-b").innerHTML = info(g.models[state.b]);
  sticky[0] = sticky[1] = null;
  views.forEach((v) => { v.current = null; });
  $("tab-inspect").innerHTML = inspectHint;
  renderSimilarity();
  renderMatch();
  if (logic) renderLogic();
  renderPatterns();
  renderLabels();
  graphDirty = true;
  renderGraphs();
  renderPipeline();
  renderDesign();
  renderMatrix();
  location.hash = new URLSearchParams({ group: `${state.coll.name}/${state.home.name}`, a: g.models[state.a].name, b: g.models[state.b].name,
    ...(state.other ? { bgroup: $("group-b").value } : {}) });
  updateViews();
}

let selecting = 0;
async function select(a, b) {
  if (state.other) return;                       // a pair from two groups: change it with the selects
  state.a = a;
  state.b = b;
  const ticket = ++selecting;
  await ensureMatch(state.group, a, b);
  if (ticket === selecting) renderAll();
}

// Groups are loaded when shown: data/groups/<collection>/<group>.json.
const groupCache = new Map();
function loadGroup(coll, name) {
  const key = `${coll.name}/${name}`;
  if (!groupCache.has(key)) groupCache.set(key, fetch(`data/groups/${key}.json`).then((r) => {
    if (!r.ok) throw new Error(`data/groups/${key}.json: ${r.status}`);
    return r.json();
  }));
  return groupCache.get(key);
}

// The pseudo group "all" of a collection: every model of its groups, with every
// method's distances over all of them (data/all/<collection>/dist.bin, uint16
// per method scaled by meta.json) and match explanations for the pairs the
// build explained, fetched per model (data/all/<collection>/match/<i>.json).
// Ground truth exists only within a group, so cross-group cells are empty.
const allCache = new Map();
function loadAll(coll) {
  if (!allCache.has(coll.name)) allCache.set(coll.name, (async () => {
    const base = `data/all/${coll.name}`;
    const [meta, buf, groups] = await Promise.all([
      fetch(`${base}/meta.json`).then((r) => r.json()),
      fetch(`${base}/dist.bin`).then((r) => r.arrayBuffer()),
      Promise.all(coll.groups.map((gr) => loadGroup(coll, gr.name)))]);
    const byName = new Map(groups.map((g) => [g.name, g]));
    const pos = [];
    const models = meta.models.map(([gn, mn]) => {
      const g = byName.get(gn), k = g.models.findIndex((x) => x.name === mn);
      pos.push([g, k]);
      return { ...g.models[k], name: `${gn}/${mn}`, group: gn };
    });
    const n = models.length, u16 = new Uint16Array(buf), dist = {};
    meta.methods.forEach((nm, q) => {
      const sc = meta.scale[nm] / 65535, off = q * n * n;
      dist[nm] = Array.from({ length: n }, (_, i) => Array.from({ length: n }, (_, j) => u16[off + i * n + j] * sc));
    });
    const truth = {};
    for (const t of coll.notions)
      truth[t] = pos.map(([gi, ki]) => pos.map(([gj, kj]) => gi === gj ? gi.truth[t][ki][kj] : null));
    const score = Object.fromEntries(meta.methods.map((nm) => [nm, Object.fromEntries(coll.notions.map((t) => [t, [0, 0]]))]));
    return { name: "all", models, truth, dist, noise: meta.noise, score, sweep: null,
             note: `all ${n} models of the ${coll.title}; distances stored at 16 bits; ground truth and agreement only within a group; match explanations for ${coll.all.explained}`,
             match: { sim: null, lazy: `all/${coll.name}/match` } };
  })());
  return allCache.get(coll.name);
}

async function ensureMatch(g, a, b) {
  // fetch the explanations of model min(a, b) of a lazily explained group
  const lo = Math.min(a, b);
  if (!g.match?.lazy) return;
  g.match.pairs ??= {};
  g.match.fetched ??= new Set();
  if (g.match.fetched.has(lo)) return;
  g.match.fetched.add(lo);
  try {
    const r = await fetch(`data/${g.match.lazy}/${lo}.json`);
    if (r.ok) Object.assign(g.match.pairs, await r.json());
  } catch (e) { /* no explanations for this model */ }
  const key = `${lo},${Math.max(a, b)}`;
  if (a === b || g.match.pairs[key] || g.match.asked?.has(key)) return;
  // not explained by the build: ask viewer/serve.py, if it is serving
  (g.match.asked ??= new Set()).add(key);
  $("group-note").textContent = "explaining this pair on demand…";
  try {
    const r = await fetch(`api/pair?${new URLSearchParams({ a: g.models[lo].key, b: g.models[Math.max(a, b)].key })}`);
    if (r.ok) g.match.pairs[key] = (await r.json()).match?.pairs?.["0,1"];
  } catch (e) { /* static server: no on-demand explanations */ }
  $("group-note").textContent = g.note;
}

async function setGroup(value, aName, bName) {
  // value: "<collection>/<group>" or "<collection>/all"; a bare name is a synthetic group
  const [cn, gn] = value.includes("/") ? value.split("/") : ["synthetic", value];
  const coll = state.data.collections.find((c) => c.name === cn) ?? state.data.collections[0];
  const name = gn === "all" && coll.all ? "all" : coll.groups.find((x) => x.name === gn)?.name ?? coll.groups[0].name;
  $("group-note").textContent = "loading…";
  const g = name === "all" ? await loadAll(coll) : await loadGroup(coll, name);
  state.coll = coll;
  state.group = state.home = g;
  state.other = null;
  $("group-b").value = "";
  $("group").value = `${coll.name}/${g.name}`;
  $("group-note").textContent = g.note;
  const options = g.name !== "all" ? g.models.map((m, i) => `<option value="${i}">${esc(m.name)}</option>`).join("")
    : coll.groups.map((gr) => `<optgroup label="${esc(gr.name)}">${g.models.map((m, i) => [m, i])
        .filter(([m]) => m.group === gr.name).map(([m, i]) => `<option value="${i}">${esc(m.name.slice(gr.name.length + 1))}</option>`).join("")}</optgroup>`).join("");
  for (const id of ["model-a", "model-b"]) $(id).innerHTML = options;
  state.options = options;
  const keep = $("matrix-source").value;
  $("matrix-source").innerHTML =
    coll.notions.map((t) => `<option value="truth:${esc(t)}">truth: ${esc(t)}</option>`).join("") +
    Object.keys(g.dist).map((m) => `<option value="${esc(m)}">${esc(m)}</option>`).join("");
  const methods = Object.keys(g.dist);
  $("matrix-source").value = [...$("matrix-source").options].some((o) => o.value === keep) ? keep
    : methods.includes("rel") ? "rel" : methods[0];
  const ia = g.models.findIndex((m) => m.name === aName);
  const ib = g.models.findIndex((m) => m.name === bName);
  const a = ia >= 0 ? ia : 0;
  await select(a, ib >= 0 && ib !== a ? ib : a === 0 ? 1 : 0);
}

// B from another group: the pair alone, computed by viewer/serve.py (/api/pair).
const pairCache = new Map();
function groupOptions(g) {
  return g.name !== "all" ? g.models.map((m, i) => `<option value="${i}">${esc(m.name)}</option>`).join("")
    : [...new Set(g.models.map((m) => m.group))].map((gn) => `<optgroup label="${esc(gn)}">${g.models.map((m, i) => [m, i])
        .filter(([m]) => m.group === gn).map(([m, i]) => `<option value="${i}">${esc(m.name.slice(gn.length + 1))}</option>`).join("")}</optgroup>`).join("");
}

async function setOther(value, bName) {
  if (!value) {                                  // back to A's own group
    state.other = null;
    state.group = state.home;
    $("model-b").innerHTML = state.options;
    const ib = state.home.models.findIndex((m) => m.name === bName);
    return select(state.ia, ib >= 0 ? ib : state.ia === 0 ? 1 : 0);
  }
  const [cn, gn] = value.split("/");
  const coll = state.data.collections.find((c) => c.name === cn);
  $("group-b").value = value;
  state.other = gn === "all" ? await loadAll(coll) : await loadGroup(coll, gn);
  $("model-b").innerHTML = groupOptions(state.other);
  const ib = state.other.models.findIndex((m) => m.name === bName);
  return comparePair(state.group === state.home ? state.a : state.ia, ib >= 0 ? ib : 0);
}

async function comparePair(ia, ib) {
  state.ia = ia;
  state.ib = ib;
  const A = state.home.models[ia], B = state.other.models[ib];
  const key = `${A.key}|${B.key}`, ticket = ++selecting;
  $("group-note").textContent = `computing ${A.name} vs ${B.name}…`;
  if (!pairCache.has(key)) pairCache.set(key, fetch(`api/pair?${new URLSearchParams({ a: A.key, b: B.key })}`)
    .then(async (r) => { const j = await r.json().catch(() => null);
      if (!r.ok || !j) throw new Error(j?.error ?? `${r.status}: on-demand comparison needs the viewer served by python -m viewer.serve`);
      return j; }));
  let res;
  try { res = await pairCache.get(key); }
  catch (e) { pairCache.delete(key); $("group-note").textContent = e.message; return; }
  if (ticket !== selecting) return;
  const blank = [[0, null], [null, 0]];
  state.group = {
    name: "pair", models: [A, B], sweep: null, dist: res.dist, noise: res.noise, match: res.match,
    truth: Object.fromEntries(state.coll.notions.map((t) => [t, blank])),
    score: Object.fromEntries(Object.keys(res.dist).map((nm) => [nm, Object.fromEntries(state.coll.notions.map((t) => [t, [0, 0]]))])),
    note: `${A.key} vs ${B.key}, computed on demand: no ground truth or ranks across groups`,
  };
  $("group-note").textContent = state.group.note;
  state.a = 0;
  state.b = 1;
  renderAll();
}

async function swapGroups() {
  // B's group becomes A's: A's group select follows, B comes from the former home
  const from = `${state.coll.name}/${state.home.name}`, to = $("group-b").value;
  const A = state.home.models[state.ia].name, B = state.other.models[state.ib].name;
  await setGroup(to, B);
  $("group-b").value = from;
  await setOther(from, A);
}

function activateTab(name) {
  document.querySelectorAll(".tabs button").forEach((x) => x.classList.toggle("active", x.dataset.tab === name));
  document.querySelectorAll(".tab").forEach((t) => t.classList.toggle("hidden", t.id !== "tab-" + name));
  if (name === "labels" && graphDirty) renderGraphs();
}

async function main() {
  const data = await (await fetch("data/index.json")).json();
  state.data = data;
  $("group").innerHTML = data.collections.map((c) => `<optgroup label="${esc(c.title)}">${
    c.groups.map((g) => `<option value="${esc(c.name)}/${esc(g.name)}">${esc(g.name)}${c.groups.length > 1 ? "" : ` (${g.n} models)`}</option>`).join("")}${
    c.all ? `<option value="${esc(c.name)}/all">all ${esc(c.name)} (${c.all.n} models)</option>` : ""}</optgroup>`).join("");

  $("group").onchange = (e) => setGroup(e.target.value);
  $("group-b").innerHTML = `<option value="">from A's group</option>` + data.collections.map((c) => `<optgroup label="${esc(c.title)}">${
    c.groups.map((g) => `<option value="${esc(c.name)}/${esc(g.name)}">${esc(g.name)}</option>`).join("")}${
    c.all ? `<option value="${esc(c.name)}/all">all ${esc(c.name)}</option>` : ""}</optgroup>`).join("");
  $("group-b").onchange = (e) => setOther(e.target.value, state.group.models[state.b]?.name);
  $("model-a").onchange = (e) => state.other ? comparePair(+e.target.value, state.ib) : select(+e.target.value, state.b);
  $("model-b").onchange = (e) => state.other ? comparePair(state.ia, +e.target.value) : select(state.a, +e.target.value);
  $("swap").onclick = () => state.other ? swapGroups() : select(state.b, state.a);
  $("matrix-source").onchange = renderMatrix;
  $("common-scale").onchange = updateViews;
  $("sync").onchange = () => { if ($("sync").checked) views[1].copyFrom(views[0]); };
  $("edges").onchange = () => views.forEach((v) => { if (v.lines) v.lines.visible = $("edges").checked; v.render(); });
  document.querySelectorAll(".tabs button").forEach((btn) => btn.onclick = () => activateTab(btn.dataset.tab));

  const h = new URLSearchParams(location.hash.slice(1));
  await setGroup(h.get("group") ?? "synthetic/representation", h.get("a"), h.get("b"));
  if (h.get("bgroup")) await setOther(h.get("bgroup"), h.get("b"));
}

main().catch((e) => {
  document.body.insertAdjacentHTML("afterbegin",
    `<p class="bad" style="padding:8px 16px">Could not load data/index.json (${esc(e.message)}). Run <code>python -m viewer.build</code> first and serve the viewer folder over HTTP.</p>`);
});

// for the browser console and tests
window.viewer = { graphs, renderGraphs, state, kernelBreakdown, inspect, inspectStep, matchPair, renderSummary, showLogic, activateTab };
