// Similarity viewer: two models side by side, every method's verdict, and why.
// Data: viewer/data/index.json and meshes, written by `python -m viewer.build`.

import * as THREE from "three";
import { OrbitControls } from "three/addons/controls/OrbitControls.js";
import { toCreasedNormals } from "three/addons/utils/BufferGeometryUtils.js";

const $ = (id) => document.getElementById(id);
const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]));
const fmt = (x, d = 3) => (x == null ? "–" : Math.abs(x) >= 1000 ? x.toFixed(0) : Number(x.toPrecision(d)).toString());

const state = { data: null, group: null, a: 0, b: 1 };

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

function groupMax(m) {
  let mx = 0;
  m.forEach((row, i) => row.forEach((x, j) => { if (i !== j && x != null) mx = Math.max(mx, x); }));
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
  const { data, group: g, a, b } = state;
  const notions = data.notions;
  const meta = methodNotes();
  const head = `<tr><th>method</th><th class="num">distance</th><th></th><th class="num">rank</th>
    <th>group agreement (${notions.map((t) => t[0]).join(" / ")})</th></tr>`;
  const row = (label, title, m, extra, scale = 1, suffix = "") => {
    const r = rankOf(m[a], a, b);
    const mx = groupMax(m);
    const d = m[a][b];
    return `<tr><td class="method"><span title="${esc(title)}">${esc(label)}</span></td>
      <td class="num">${d == null ? "–" : fmt(d / scale) + suffix}</td>
      <td><div class="bar"><div style="width:${d == null ? 0 : (100 * d) / mx}%"></div></div></td>
      <td class="num">${r ? `${fmt(r.rank, 2)}/${r.n}` : "–"}</td><td>${extra}</td></tr>`;
  };
  let html = head + `<tr class="section"><td colspan="5">Ground truth</td></tr>`;
  for (const t of notions) html += row(t, data.notion_notes[t], g.truth[t], "");
  html += `<tr class="section"><td colspan="5">Methods</td></tr>`;
  for (const name of Object.keys(g.dist)) {
    const sc = g.score[name];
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
    matches: t.matches.map(([i, j, p, u]) => [j, i, p, u]) } : t);
  return { sim: g.match.sim[a][b], types };
}

function typeLabel(t) {
  // pattern(symbolic args, …): "…" where the pattern also has numeric arguments
  const [i] = t.pa[0] ?? [], [j] = t.pb[0] ?? [];
  const inst = i != null ? sideModel(0).patterns[i] : sideModel(1).patterns[j];
  const args = [...t.sym, ...(inst && inst.length - 1 > t.sym.length ? ["…"] : [])];
  return `${t.pattern}${args.length ? `(${args.join(", ")})` : ""}`;
}
const pct = (p) => `${Math.round(100 * p)}%`;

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
  t.matches.forEach(([i, j], k) => { const c = PALETTE[k % PALETTE.length]; items.push([0, A, i, c], [1, B, j, c]); });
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
    const sw = `<span class="swatch" style="background:#${PALETTE[e.ks[0] % PALETTE.length].getHexString()}"></span>`;
    return `<li class="pair" data-k="${e.ks.join(",")}" title="marginal probability of exactly this pairing: ${
      n > 1 ? "mean " : ""}${pct(e.p / n)}">${sw}${same ? `${esc(e.ta)} <span class="other">identical in A and B</span>`
      : `<span class="a-text">${esc(e.ta)}</span> ↔ <span class="b-text">${esc(e.tb)}</span>`}${
      n > 1 ? ` <span class="count">×${n}</span>` : ""}${
      same ? "" : ` <span class="other" title="unify probability of the pair: how well their numeric arguments agree under the learned tolerances">unify ${pct(e.u / n)}</span>`}</li>`;
  }).join("") || "<li class='only'>no pairs: nothing of this type is matched</li>";
}

function renderMatch() {
  const el = $("tab-match");
  const mp = matchPair(), info = state.data.match_model;
  if (!mp) { el.innerHTML = `<p class="hint">No match explanation for this pair (run <code>python -m viewer.build</code> with <code>--match</code>).</p>`; return; }
  const A = sideModel(0), B = sideModel(1);
  const worst = Math.max(1e-9, ...mp.types.map((t) => Math.abs(t.contrib)));
  const rows = mp.types.map((t, ti) => {
    const w = (50 * Math.abs(t.contrib)) / worst;
    const bar = `<span class="dbar"><span class="${t.contrib < 0 ? "neg" : "pos"}" style="width:${w}%;${t.contrib < 0 ? `right:50%` : `left:50%`}"></span></span>`;
    return `<details data-type="${ti}">
      <summary><span><code>${esc(typeLabel(t))}</code>${t.exact ? "" : ` <span class="other" title="group too large for the exact circuit (> ${info.exact[0]}×${info.exact[1]}): distinct partners not enforced">≈</span>`}</span>
        <span class="num">${t.a}</span><span class="num">${t.b}</span>${bar}<span class="num">${t.contrib >= 0 ? "+" : ""}${fmt(t.contrib, 2)}</span></summary>
      <div class="instances"><div><span class="tag a">A</span><ul>${matchItems(0, A, sideEntries(A, t.pa))}</ul></div>
        <div><span class="tag b">B</span><ul>${matchItems(1, B, sideEntries(B, t.pb))}</ul></div></div>
      <h3>Best matching</h3><ul class="pairs">${pairItems(t, A, B)}</ul></details>`;
  }).join("");
  el.innerHTML = `
    <p class="hint">DeepLog match rule (<code>relational/deeplog_sim.py</code>, ${info.trained ? "trained" : "untrained"} model
      <code>${esc(String(info.model ?? "default").replace(/^.*?(relational\/)/, "$1"))}</code>): per pattern type, each instance of A is paired with a distinct
      instance of B or left unmatched (cost ε = ${fmt(info.eps, 2)}), summed over all such matchings.
      Similarity <b>${fmt(mp.sim, 3)}</b> (0 = as similar as each model to itself), split exactly over the types below:
      negative = this type makes A and B less alike.
      Per instance: probability that it has a partner; <b>hover</b> a type to see its best matching
      on the models (same colour = paired, dark = unmatched), or an instance or pair to see just that.</p>
    <div class="pattern-head match-head"><span>pattern type</span><span class="num">A</span><span class="num">B</span><span>contribution</span><span></span></div>
    ${rows}`;
}

function pairColours(t, ks) {
  const A = sideModel(0), B = sideModel(1), items = [];
  for (const k of ks) {
    const [i, j] = t.matches[k], c = PALETTE[k % PALETTE.length];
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
  const sum = e.target.closest("details[data-type] > summary");
  if (sum) preview(typeColours(mp.types[+sum.parentElement.dataset.type]));
});
$("tab-match").addEventListener("mouseleave", unpreview);
$("tab-match").addEventListener("mouseout", (e) => {
  if (!e.relatedTarget?.closest?.("#tab-match .inst, #tab-match li.pair, #tab-match details[data-type] > summary")) unpreview();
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
      face <code>${esc(node)}</code> <span class="mono">${esc(info?.label ?? "")}</span></p>
    <table>${Object.entries(info?.attrs ?? {}).map(([k, x]) =>
      `<tr><td class="mono">${esc(k)}</td><td class="mono">${esc(v(x))}</td></tr>`).join("")}</table>
    <h3>Pattern instances using this face (${idxs.length})</h3>
    <ul class="mono">${instItems(side, m, groupInstances(m, idxs), node)}</ul>
    <h3>Bounding edges (${edges.length})</h3>
    <ul class="mono">${edges.map(([id, n]) =>
      `<li class="node" data-side="${side}" data-node="${id}">${esc(id)} ${esc(n.label)}${n.attrs.dihedral != null ? `, dihedral ${fmt(n.attrs.dihedral, 3)}` : ""}${n.attrs.length != null ? `, length ${fmt(n.attrs.length, 3)} mm` : ""}</li>`).join("") || "<li>none</li>"}</ul>
    <p class="hint">Identical instances are collapsed (×n); expand one to see each instance's support
      (its other faces and edges). Hover an entry to see it on the model. Click empty space in a view to clear.</p>`;
  activateTab("inspect");
}
const inspectHint = `<p class="hint">Click a face in either view to see its canonical attributes, its
  bounding edges and every pattern instance derived from it.</p>`;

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
$("tab-inspect").addEventListener("click", pickInstances);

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
  $("tab-labels").innerHTML = `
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
$("tab-labels").addEventListener("mouseover", (e) => {
  const tr = e.target.closest("tr[data-label]");
  if (tr) preview([labelNodes(0, tr.dataset.label), labelNodes(1, tr.dataset.label)]);
});
$("tab-labels").addEventListener("mouseout", (e) => {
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
    <p class="hint">Generator parameters (<code>simbench/synthetic/generate.py</code>): the ground truth.
      Differing rows are highlighted.</p>
    <table><tr><th></th><th class="num">A: ${esc(A.name)}</th><th class="num">B: ${esc(B.name)}</th></tr>
      ${block("design parameters", A.design, B.design)}
      ${block("export variant", A.export, B.export)}
      ${block("B-rep signature", sigA, sigB)}
      ${block("faces per surface type", sa, sb)}
      ${block("other", { volume: A.volume, file: A.file, triangles: A.triangles },
                       { volume: B.volume, file: B.file, triangles: B.triangles })}</table>`;
}

// ---------------------------------------------------------------- distance matrix

function renderMatrix() {
  const { data, group: g, a, b } = state;
  const src = $("matrix-source").value;
  const m = src.startsWith("truth:") ? g.truth[src.slice(6)] : g.dist[src];
  const n = g.models.length, mx = groupMax(m);
  const el = $("matrix");
  el.style.gridTemplateColumns = `minmax(60px,140px) repeat(${n}, minmax(34px,1fr))`;
  let html = "<div></div>" + g.models.map((x, j) => `<div class="collab ${j === b ? "b" : ""}" title="${esc(x.name)}">${esc(x.name)}</div>`).join("");
  m.forEach((row, i) => {
    html += `<div class="rowlab ${i === a ? "a" : ""}" title="${esc(g.models[i].name)}">${esc(g.models[i].name)}</div>`;
    row.forEach((x, j) => {
      const t = x == null ? 0 : x / mx;
      const bg = x == null ? "#eee" : `rgb(${Math.round(255 - 190 * t)},${Math.round(255 - 140 * t)},${Math.round(255 - 40 * t)})`;
      html += `<div class="cell ${i === a && j === b ? "sel" : ""}" data-i="${i}" data-j="${j}"
        style="background:${bg};color:${t > 0.6 ? "#fff" : "#1d2330"}" title="${esc(g.models[i].name)} → ${esc(g.models[j].name)}: ${fmt(x, 4)}">${x == null ? "" : fmt(x, 2)}</div>`;
    });
  });
  el.innerHTML = html;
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
    (Object.keys(m.export).length ? ` · export: ${esc(Object.entries(m.export).map(([k, v]) => `${k}=${v}`).join(", "))}` : "") +
    (meta.valid === false ? ` · <span class="bad" title="OpenCascade's reading of this file is not a valid shape">invalid after reading</span>` : "");
}

function renderAll() {
  const g = state.group;
  $("model-a").value = state.a;
  $("model-b").value = state.b;
  $("info-a").innerHTML = info(g.models[state.a]);
  $("info-b").innerHTML = info(g.models[state.b]);
  sticky[0] = sticky[1] = null;
  views.forEach((v) => { v.current = null; });
  $("tab-inspect").innerHTML = inspectHint;
  renderSimilarity();
  renderMatch();
  renderPatterns();
  renderLabels();
  renderDesign();
  renderMatrix();
  location.hash = new URLSearchParams({ group: g.name, a: g.models[state.a].name, b: g.models[state.b].name });
  updateViews();
}

function select(a, b) {
  state.a = a;
  state.b = b;
  renderAll();
}

function setGroup(name, aName, bName) {
  const g = state.data.groups.find((x) => x.name === name) ?? state.data.groups[0];
  state.group = g;
  $("group").value = g.name;
  $("group-note").textContent = g.note;
  for (const id of ["model-a", "model-b"])
    $(id).innerHTML = g.models.map((m, i) => `<option value="${i}">${esc(m.name)}</option>`).join("");
  const ia = g.models.findIndex((m) => m.name === aName);
  const ib = g.models.findIndex((m) => m.name === bName);
  const a = ia >= 0 ? ia : 0;
  select(a, ib >= 0 && ib !== a ? ib : a === 0 ? 1 : 0);
}

function activateTab(name) {
  document.querySelectorAll(".tabs button").forEach((x) => x.classList.toggle("active", x.dataset.tab === name));
  document.querySelectorAll(".tab").forEach((t) => t.classList.toggle("hidden", t.id !== "tab-" + name));
}

async function main() {
  const data = await (await fetch("data/index.json")).json();
  state.data = data;
  $("group").innerHTML = data.groups.map((g) => `<option>${esc(g.name)}</option>`).join("");
  $("matrix-source").innerHTML =
    data.notions.map((t) => `<option value="truth:${t}">truth: ${t}</option>`).join("") +
    data.methods.map((m) => `<option value="${esc(m.name)}">${esc(m.name)}</option>`).join("");
  $("matrix-source").value = data.methods.find((m) => m.name === "rel")?.name ?? data.methods[0].name;

  $("group").onchange = (e) => setGroup(e.target.value);
  $("model-a").onchange = (e) => select(+e.target.value, state.b);
  $("model-b").onchange = (e) => select(state.a, +e.target.value);
  $("swap").onclick = () => select(state.b, state.a);
  $("matrix-source").onchange = renderMatrix;
  $("common-scale").onchange = updateViews;
  $("sync").onchange = () => { if ($("sync").checked) views[1].copyFrom(views[0]); };
  $("edges").onchange = () => views.forEach((v) => { if (v.lines) v.lines.visible = $("edges").checked; v.render(); });
  document.querySelectorAll(".tabs button").forEach((btn) => btn.onclick = () => activateTab(btn.dataset.tab));

  const h = new URLSearchParams(location.hash.slice(1));
  setGroup(h.get("group") ?? "representation", h.get("a"), h.get("b"));
}

main().catch((e) => {
  document.body.insertAdjacentHTML("afterbegin",
    `<p class="bad" style="padding:8px 16px">Could not load data/index.json (${esc(e.message)}). Run <code>python -m viewer.build</code> first and serve the viewer folder over HTTP.</p>`);
});

// for the browser console and tests
window.viewer = { state, kernelBreakdown, inspect, matchPair };
