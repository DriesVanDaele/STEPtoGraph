// Gallery tab of the part viewer: the parts nearest to the shown one under a
// chosen method, and a few further away (at 25%, 50%, 75% of the ranking and
// the farthest), to show at a glance how a similarity measure ranks the
// collection. Distances: data/all/<collection>/dist.bin (every model of a
// collection with several groups; one row decoded per method) or the group's
// own matrix (a collection of one group). Thumbnails come from one offscreen
// renderer, drawn into plain 2D canvases (browsers allow few WebGL contexts).

import * as THREE from "three";
import { $, esc, ctx, loadMesh } from "./core.js";

const W = 200, H = 150;                       // thumbnail size in CSS pixels
const state = { method: null, n: 12, token: 0 };
const allCache = new Map();
const groupCache = new Map();

async function loadAll(cn) {
  if (!allCache.has(cn)) allCache.set(cn, Promise.all([
    fetch(`data/all/${cn}/meta.json`).then((r) => r.json()),
    fetch(`data/all/${cn}/dist.bin`).then((r) => r.arrayBuffer()),
  ]).then(([meta, buf]) => ({ meta, u16: new Uint16Array(buf) })));
  return allCache.get(cn);
}

const loadGroup = (key) => groupCache.get(key)
  ?? groupCache.set(key, fetch(`data/groups/${key}.json`).then((r) => r.json())).get(key);

// The candidates of model key "C/G/M": [{key, name, group, mesh}], its index
// among them, and per method its row of distances.
async function neighbourhood(key) {
  const [cn, gn, ...rest] = key.split("/");
  const mn = rest.join("/");
  const coll = ctx.data.collections.find((c) => c.name === cn);
  if (coll?.all) {
    const { meta, u16 } = await loadAll(cn);
    const groups = new Map(await Promise.all(coll.groups.map(async (g) => [g.name, await loadGroup(`${cn}/${g.name}`)])));
    const models = meta.models.map(([g, m]) => {
      const rec = groups.get(g).models.find((x) => x.name === m);
      return { key: rec.key, name: m, group: g, mesh: rec.mesh, L: rec.canon?.meta?.scale_L };
    });
    const i = meta.models.findIndex(([g, m]) => g === gn && m === mn);
    const n = models.length;
    const row = (nm) => {
      const q = meta.methods.indexOf(nm), sc = meta.scale[nm] / 65535, off = q * n * n + i * n;
      return Array.from({ length: n }, (_, j) => u16[off + j] * sc);
    };
    return { coll, models, i, methods: meta.methods, row, grouped: true };
  }
  const g = await loadGroup(`${cn}/${gn}`);
  const models = g.models.map((m) => ({ key: m.key, name: m.name, group: gn, mesh: m.mesh, L: m.canon?.meta?.scale_L }));
  const i = g.models.findIndex((m) => m.name === mn);
  return { coll, models, i, methods: Object.keys(g.dist), row: (nm) => g.dist[nm][i], grouped: false };
}

// ---------------------------------------------------------------- thumbnails

let thumb = null;
function thumbRenderer() {
  if (thumb) return thumb;
  const renderer = new THREE.WebGLRenderer({ antialias: true });
  const dpr = Math.min(2, window.devicePixelRatio || 1);
  renderer.setPixelRatio(dpr);
  renderer.setSize(W, H, false);
  renderer.setClearColor(0xffffff);
  const scene = new THREE.Scene();
  const camera = new THREE.PerspectiveCamera(35, W / H, 0.01, 1e5);
  camera.up.set(0, 0, 1);
  scene.add(new THREE.HemisphereLight(0xffffff, 0x8890a0, 1.6));
  const sun = new THREE.DirectionalLight(0xffffff, 1.6);
  sun.position.set(2, -3, 4);
  camera.add(sun);
  scene.add(camera);
  const group = new THREE.Group();
  scene.add(group);
  const material = new THREE.MeshStandardMaterial({ color: 0x8fb3ea, roughness: 0.55, metalness: 0.05,
    polygonOffset: true, polygonOffsetFactor: 1, polygonOffsetUnits: 1 });
  const lineMaterial = new THREE.LineBasicMaterial({ color: 0x1d2330 });
  thumb = { renderer, scene, camera, group, material, lineMaterial, dpr };
  return thumb;
}

async function drawThumb(canvas, url, dir) {
  const t = thumbRenderer();
  const m = await loadMesh(url);
  t.group.clear();
  const center = m.box.getCenter(new THREE.Vector3());
  const radius = m.box.getSize(new THREE.Vector3()).length() / 2 || 1;
  const mesh = new THREE.Mesh(m.shaded, t.material);
  const lines = new THREE.LineSegments(m.edges, t.lineMaterial);
  for (const o of [mesh, lines]) { o.position.copy(center).negate(); t.group.add(o); }
  const dist = radius / Math.sin((t.camera.fov * Math.PI) / 360) * 1.05;
  t.camera.position.copy(dir).multiplyScalar(dist);
  t.camera.near = dist / 100;
  t.camera.far = dist * 100;
  t.camera.lookAt(0, 0, 0);
  t.camera.updateProjectionMatrix();
  t.renderer.render(t.scene, t.camera);
  canvas.width = W * t.dpr;
  canvas.height = H * t.dpr;
  canvas.getContext("2d").drawImage(t.renderer.domElement, 0, 0, canvas.width, canvas.height);
  t.group.clear();
}

// ---------------------------------------------------------------- the tab

function card(nb, j, d, rank, total, same, label) {
  const m = nb.models[j], self = nb.models[nb.i];
  const [cn] = self.key.split("/");
  const cmp = nb.grouped
    ? { group: `${cn}/all`, a: `${self.group}/${self.name}`, b: `${m.group}/${m.name}` }
    : { group: `${cn}/${self.group}`, a: self.name, b: m.name };
  return `<div class="gcard${same ? " same" : ""}" data-key="${esc(m.key)}" title="open ${esc(m.name)} in the part viewer">
    <canvas data-mesh="${esc(m.mesh)}"></canvas>
    <div class="gname">${esc(m.name)}${m.L != null ? ` <span class="gsize" title="the part's size L; the canonical representation is size invariant, so L plays no role in the distance">L = ${m.L.toFixed(1)} mm</span>` : ""}</div>
    <div class="gmeta">${label ? `<b>${esc(label)}</b> · ` : ""}rank ${rank} of ${total} · d = ${d.toFixed(3)}</div>
    <div class="gmeta">${nb.grouped ? `<span class="gfam">${esc(m.group)}</span> · ` : ""}<a href="index.html#${new URLSearchParams(cmp)}" title="compare the two side by side">compare ›</a></div>
  </div>`;
}

export async function renderGallery() {
  const root = $("tab-gallery");
  const model = ctx.model();
  const token = ++state.token;
  if (!model || model.key.startsWith("uploads/")) {
    root.innerHTML = `<p class="hint">The gallery needs a part of the viewer data: uploaded files have no distances to the collection yet.</p>`;
    return;
  }
  root.innerHTML = `<p class="hint">loading distances…</p>`;
  const nb = await neighbourhood(model.key);
  if (token !== state.token) return;
  if (nb.i < 0) { root.innerHTML = `<p class="hint">This part is not in its collection's distance matrix.</p>`; return; }
  const notes = Object.fromEntries((ctx.data.methods ?? []).map((m) => [m.name, m.description ?? ""]));
  if (!nb.methods.includes(state.method))
    state.method = nb.methods.includes(ctx.data.match_method) ? ctx.data.match_method : nb.methods[0];
  const d = nb.row(state.method);
  const order = nb.models.map((_, j) => j).filter((j) => j !== nb.i).sort((x, y) => d[x] - d[y] || x - y);
  const total = order.length;
  const n = Math.min(state.n, total);
  const self = nb.models[nb.i];
  const near = order.slice(0, n);
  const far = [[0.25, "25%"], [0.5, "median"], [0.75, "75%"], [1, "farthest"]]
    .map(([q, label]) => [Math.min(total - 1, Math.max(n, Math.round(q * (total - 1)))), label])
    .filter(([r], k, a) => r >= n && a.findIndex(([r2]) => r2 === r) === k);
  let summary = "";
  if (nb.grouped) {
    const same = near.filter((j) => nb.models[j].group === self.group).length;
    const members = order.filter((j) => nb.models[j].group === self.group).length;
    const first = order.findIndex((j) => nb.models[j].group !== self.group);
    summary = `<p class="gsummary">Of the ${n} nearest, <b>${same}</b> are from ${esc(self.group)} ` +
      `(${members} other part${members === 1 ? "" : "s"} in the group). ` +
      (first >= 0 ? `The first part from another group is at rank ${first + 1}: ${esc(nb.models[order[first]].group)}/${esc(nb.models[order[first]].name)}.` : "") + `</p>`;
  }
  root.innerHTML = `
    <div class="graph-bar">
      <label>method <select id="gallery-method">${nb.methods.map((m) =>
        `<option value="${esc(m)}"${m === state.method ? " selected" : ""}>${esc(m)}${m === ctx.data.match_method ? " (match)" : ""}</option>`).join("")}</select></label>
      <label>nearest <select id="gallery-n">${[6, 12, 24, 48].map((k) =>
        `<option${k === state.n ? " selected" : ""}>${k}</option>`).join("")}</select></label>
    </div>
    <p class="hint">${esc(notes[state.method] ?? "")}</p>
    ${summary}
    <h4 class="gsec">Nearest to ${esc(self.name)}</h4>
    <div class="ggrid">${near.map((j, k) => card(nb, j, d[j], k + 1, total, nb.grouped && nb.models[j].group === self.group)).join("")}</div>
    <h4 class="gsec">Further away</h4>
    <div class="ggrid">${far.map(([r, label]) => card(nb, order[r], d[order[r]], r + 1, total,
      nb.grouped && nb.models[order[r]].group === self.group, label)).join("")}</div>
    <p class="hint">${nb.grouped ? "Green: same group as the shown part. " : ""}Thumbnails are each fitted to their frame and L is the part's size: the canonical representation is size invariant, so size plays no role in the ranking. Click a part to open it here; distances are this method's, over the ${total + 1} parts of the ${esc(nb.coll?.title ?? "collection")}.</p>`;
  $("gallery-method").onchange = (e) => { state.method = e.target.value; renderGallery(); };
  $("gallery-n").onchange = (e) => { state.n = +e.target.value; renderGallery(); };
  root.querySelectorAll(".gcard").forEach((el) => el.onclick = (e) => {
    if (e.target.closest("a")) return;
    ctx.openPart?.(el.dataset.key);
  });
  // thumbnails one after the other, from the main view's direction
  const v = ctx.views[0];
  const dir = v ? v.camera.position.clone().sub(v.controls.target).normalize() : new THREE.Vector3(1, -1.4, 1).normalize();
  for (const c of root.querySelectorAll("canvas[data-mesh]")) {
    if (token !== state.token) return;
    try { await drawThumb(c, c.dataset.mesh, dir); } catch (err) { /* missing mesh: leave blank */ }
  }
}
