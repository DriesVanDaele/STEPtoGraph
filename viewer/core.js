// Shared by the viewer pages (index.html: two models compared; part.html: one
// model shown in full): 3D views, highlighting and the context the panels read.
// Panels (patterns.js, logic.js, provenance.js, content.js, graph.js) render for
// ctx.n models (1 or 2) through ctx.model(side) and highlight through preview /
// stick, so the same code serves both pages.

import * as THREE from "three";
import { OrbitControls } from "three/addons/controls/OrbitControls.js";
import { toCreasedNormals } from "three/addons/utils/BufferGeometryUtils.js";

export { THREE };
export const $ = (id) => document.getElementById(id);
export const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]));
export const fmt = (x, d = 3) => (x == null ? "–" : Math.abs(x) >= 1000 ? x.toFixed(0) : Number(x.toPrecision(d)).toString());

// The page sets these: n models shown, the model on each side, the 3D views,
// the index data, and how to switch tabs.
export const ctx = {
  n: 2,
  model: (side) => null,
  views: [],
  data: null,
  activateTab: (name) => {},
  pipelineTail: null,              // compare page: the similarity stage of the pipeline
  correspondence: null,            // compare page: match correspondence for the graph
};
export const sides = () => [...Array(ctx.n).keys()];
// the A / B tag of a side; nothing when one model is shown
export const tag = (side) => ctx.n === 1 ? "" : `<span class="tag ${side ? "b" : "a"}">${side ? "B" : "A"}</span>`;

// ---------------------------------------------------------------- 3D views

const CREASE = (30 * Math.PI) / 180;
const NONE = 0xffffffff;
const meshCache = new Map();

export async function loadMesh(url) {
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

export const BASE_EDGE = new THREE.Color(0x1d2330), HI = new THREE.Color(0xffc21a), HI_EDGE = new THREE.Color(0xd0201b);

export class View {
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
    this.lines.visible = $("edges")?.checked ?? true;
    for (const o of [this.mesh, this.lines]) { o.position.copy(center).negate(); this.group.add(o); }
    this.center = center;
    this.overlays = {};
    for (const [k, spec] of Object.entries(this.overlaySpecs ?? {})) this.overlay(k, spec);
    this.highlight(this.current ?? null);
  }
  // Line drawings in model coordinates (PMI graphics), by slot: overlay(slot, null)
  // clears it; spec = {lines: [[[x, y, z], ...], ...], color, front}. Kept across
  // reloads of the mesh (the content tab sets them before the mesh is in).
  overlay(slot, spec) {
    (this.overlaySpecs ??= {})[slot] = spec;
    if (!this.mesh) return;
    const old = this.overlays[slot];
    if (old) { this.group.remove(old); old.geometry.dispose(); old.material.dispose(); delete this.overlays[slot]; }
    if (spec?.lines?.length) {
      const pos = [];
      for (const ln of spec.lines) for (let i = 1; i < ln.length; i++) pos.push(...ln[i - 1], ...ln[i]);
      const geo = new THREE.BufferGeometry();
      geo.setAttribute("position", new THREE.Float32BufferAttribute(pos, 3));
      const o = new THREE.LineSegments(geo, new THREE.LineBasicMaterial({ color: spec.color ?? 0x0b6e4f,
        depthTest: !spec.front, transparent: !!spec.front }));
      o.renderOrder = spec.front ? 10 : 1;
      o.position.copy(this.center).negate();
      this.group.add(o);
      this.overlays[slot] = o;
    }
    this.render();
  }
  lookAlong(dir) {
    // keep the distance and target, look along dir (the saved view's direction)
    const d = new THREE.Vector3(...dir).normalize();
    if (Math.abs(d.z) > 0.999) d.x += 1e-3;           // the views keep z up
    const dist = this.camera.position.distanceTo(this.controls.target);
    this.camera.position.copy(this.controls.target).addScaledVector(d.normalize(), -dist);
    this.controls.update();
    this.render();
    this.onChange?.(this);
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

// ---------------------------------------------------------------- highlighting
// A sticky selection (click) per side; hovering previews and restores it.
// Listeners (the graph drawing) follow the sticky selection.

export const sticky = [null, null];
const stickListeners = [];
export const onStick = (f) => stickListeners.push(f);
export const preview = (sets) => ctx.views.forEach((v, i) => v.highlight(sets[i] ?? sticky[i]));
export const unpreview = () => ctx.views.forEach((v, i) => v.highlight(sticky[i]));
export function stick(sets) {
  for (const i of [0, 1]) sticky[i] = sets[i] ?? null;
  unpreview();
  for (const f of stickListeners) f(sticky.map((s) => s instanceof Set ? s : new Set()));
}
export function clearSticky() {
  sticky[0] = sticky[1] = null;
  ctx.views.forEach((v) => { v.current = null; });
}
