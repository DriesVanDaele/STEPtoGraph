// Part viewer: one model shown in full, what its STEP file carries and how we
// read it (STEP content, pipeline, patterns with their proofs, canonical graph,
// inspector). The panels are shared with the comparison viewer (index.html).
// Parts: any model of the viewer data, or a STEP file uploaded to
// python -m viewer.serve (POST api/upload; kept in viewer/.cache/uploads).

import { $, esc, ctx, View, clearSticky } from "./core.js";
import { renderPatterns } from "./patterns.js";
import { logic, renderLogic } from "./logic.js";
import { renderPipeline, inspect, inspectHint } from "./provenance.js";
import { renderContent } from "./content.js";
import { renderGraphs, renderLabels, renderDesign, markGraphDirty, graphShown } from "./graph.js";
import { renderGallery } from "./gallery.js";

const state = { data: null, coll: null, group: null, model: null, uploads: [] };
const view = new View($("canvas-a"), 0x6f9be0, 0);
view.onPick = (v, node) => inspect(0, node);
ctx.n = 1;
ctx.model = () => state.model;
ctx.views = [view];

const activeTab = () => document.querySelector(".tabs button.active")?.dataset.tab ?? "content";
function activateTab(name) {
  if (!document.querySelector(`.tabs button[data-tab="${name}"]`)) return;
  document.querySelectorAll(".tabs button").forEach((x) => x.classList.toggle("active", x.dataset.tab === name));
  document.querySelectorAll(".tab").forEach((t) => t.classList.toggle("hidden", t.id !== "tab-" + name));
  if (name === "labels") graphShown();
  if (name === "logic") renderLogic();
  if (name === "gallery") renderGallery();
  writeHash();
}
ctx.activateTab = activateTab;

function info(m) {
  const s = m.signature ?? {}, meta = m.canon.meta;
  return `${s.faces} faces · ${s.edges} edges · ${s.solids} solid${s.solids === 1 ? "" : "s"} · L = ${meta.scale_L?.toFixed(1)} mm` +
    (meta.outside_solids ? ` · <span title="faces and edges outside the solids, left out">${meta.outside_solids.faces + meta.outside_solids.edges} elements outside the solid left out</span>` : "") +
    (meta.valid === false ? ` · <span class="bad" title="OpenCascade's reading of this file is not a valid shape">invalid after reading</span>` : "");
}

function writeHash() {
  if (!state.model) return;
  const h = { part: state.model.key };
  if (activeTab() !== "content") h.tab = activeTab();
  window.history.replaceState(null, "", `#${new URLSearchParams(h)}`);
  $("compare-link").href = state.model.key.startsWith("uploads/") ? "index.html"
    : `index.html#${new URLSearchParams({ group: state.model.key.split("/").slice(0, 2).join("/"), a: state.model.name })}`;
}

async function show(m) {
  state.model = m;
  clearSticky();
  view.overlay("kept", null);
  $("part-name").textContent = m.name;
  $("info-a").innerHTML = info(m);
  $("tab-inspect").innerHTML = inspectHint;
  renderContent();
  renderPipeline();
  renderPatterns();
  if (logic || activeTab() === "logic") renderLogic();
  renderLabels();
  renderDesign();
  markGraphDirty();
  renderGraphs();
  writeHash();
  await view.show(m.mesh);
  view.framed = view.radius;
  view.frame(view.radius);
  if (activeTab() === "gallery") renderGallery();
}

// open another part of the viewer data (the gallery's cards)
ctx.openPart = async (key) => {
  const parts = key.split("/");
  await setGroup(parts.slice(0, 2).join("/"), parts.slice(2).join("/"));
};

// ---------------------------------------------------------------- the viewer data's parts

const groupCache = new Map();
const loadGroup = (key) => groupCache.get(key) ?? groupCache.set(key, fetch(`data/groups/${key}.json`).then((r) => r.json())).get(key);

async function setGroup(value, modelName) {
  if (value === "uploads") return showUploads(modelName);
  const [cn, gn] = value.split("/");
  state.coll = state.data.collections.find((c) => c.name === cn);
  ctx.designNote = state.coll?.design_note;
  state.group = await loadGroup(value);
  $("group").value = value;
  $("model").innerHTML = state.group.models.map((m, i) => `<option value="${i}">${esc(m.name)}</option>`).join("");
  const i = Math.max(0, state.group.models.findIndex((m) => m.name === modelName));
  $("model").value = i;
  await show(state.group.models[i]);
}

// ---------------------------------------------------------------- uploads (viewer.serve)

let serving = false;
async function refreshUploads() {
  try {
    const r = await fetch("api/uploads");
    if (!r.ok) throw new Error();
    state.uploads = await r.json();
    serving = true;
  } catch { serving = false; }
  $("upload-label").classList.toggle("off", !serving);
  $("upload").disabled = !serving;
  if (!serving) $("upload-label").title = "uploading needs the viewer served by python -m viewer.serve";
  const opt = $("group").querySelector('option[value="uploads"]');
  if (state.uploads.length && !opt) $("group").insertAdjacentHTML("beforeend", `<optgroup label="Your files"><option value="uploads">uploaded</option></optgroup>`);
}

async function loadUpload(key) {
  const r = await fetch(`api/model?${new URLSearchParams({ key })}`);
  if (!r.ok) throw new Error((await r.json().catch(() => ({}))).error ?? r.status);
  return r.json();
}

async function showUploads(key) {
  $("group").value = "uploads";
  ctx.designNote = "Uploaded file: no design parameters.";
  $("model").innerHTML = state.uploads.map((u) => `<option value="${esc(u.key)}">${esc(u.name)}</option>`).join("");
  const k = state.uploads.some((u) => u.key === key) ? key : state.uploads[0]?.key;
  if (!k) return;
  $("model").value = k;
  await show(await loadUpload(k));
}

$("upload").onchange = async (e) => {
  const f = e.target.files[0];
  if (!f) return;
  $("part-status").textContent = `reading ${f.name} (canonical extraction, STEP content, patterns; may take a minute)…`;
  try {
    const r = await fetch(`api/upload?${new URLSearchParams({ name: f.name })}`, { method: "POST", body: f });
    const j = await r.json().catch(() => ({ error: `${r.status}` }));
    if (!r.ok) throw new Error(j.error ?? r.status);
    await refreshUploads();
    await showUploads(j.key);
    $("part-status").textContent = j.cached ? "read before: shown from the cache" : "";
  } catch (err) {
    $("part-status").innerHTML = `<span class="bad">${esc(err.message)}</span>`;
  }
  e.target.value = "";
};

// ---------------------------------------------------------------- start

async function main() {
  state.data = ctx.data = await (await fetch("data/index.json")).json();
  $("group").innerHTML = state.data.collections.map((c) => `<optgroup label="${esc(c.title)}">${
    c.groups.map((g) => `<option value="${esc(c.name)}/${esc(g.name)}">${esc(g.name)}${c.groups.length > 1 ? "" : ` (${g.n})`}</option>`).join("")}</optgroup>`).join("");
  $("group").onchange = (e) => setGroup(e.target.value);
  $("model").onchange = (e) => $("group").value === "uploads" ? showUploads(e.target.value) : show(state.group.models[+e.target.value]);
  $("edges").onchange = () => { if (view.lines) view.lines.visible = $("edges").checked; view.render(); };
  document.querySelectorAll(".tabs button").forEach((btn) => btn.onclick = () => activateTab(btn.dataset.tab));
  await refreshUploads();
  const h = new URLSearchParams(location.hash.slice(1));
  const key = h.get("part") ?? "nist/nist/ctc_01_ap242-e1";
  if (key.startsWith("uploads/")) await showUploads(key);
  else {
    const parts = key.split("/");
    await setGroup(parts.slice(0, 2).join("/"), parts.slice(2).join("/"));
  }
  if (h.get("tab")) activateTab(h.get("tab"));
}

main().catch((e) => {
  document.body.insertAdjacentHTML("afterbegin",
    `<p class="bad" style="padding:8px 16px">Could not load the viewer data (${esc(e.message)}). Run <code>python -m viewer.build</code> and serve the viewer folder.</p>`);
});

window.part = { state, ctx, show, activateTab };
