// STEP content: what the file says besides the B-rep.

import { $, esc, fmt, ctx, tag, THREE, HI, HI_EDGE, preview, unpreview, stick } from "./core.js";

// What the STEP file says besides the B-rep (canon/content.py, data/content/):
// header, product, units, validation properties, colours, layers, PMI (semantic
// dimensions, tolerances and datums with the faces they apply to and their
// graphics), saved views and a census of the file's entities by class. Hover an
// item to see its faces (and its graphics) on the model; click to keep it.

const contentCache = new Map();
export function loadContent(m) {
  if (!contentCache.has(m.key)) contentCache.set(m.key, fetch(`data/content/${m.key}.json`)
    .then((r) => r.ok ? r.json() : null).catch(() => null));
  return contentCache.get(m.key);
}
let overviewData = null;
const loadOverview = () => overviewData ??= fetch("data/content/overview.json").then((r) => r.ok ? r.json() : null).catch(() => null);

const CLASS_NOTE = {
  topology: "B-rep topology: solids, shells, faces, loops, edges, vertices",
  surface_geometry: "the surfaces faces lie on", curve_geometry: "the curves edges lie on",
  positioning: "points, directions, placements", product: "product, its versions and definitions",
  representation: "shape representations and their contexts", units: "units and modelling uncertainty",
  presentation: "styles, colours, layers, presentation of annotations",
  pmi: "dimensions, tolerances, datums and their annotations (product manufacturing information)",
  views: "saved views (camera models)", properties: "property definitions, e.g. validation properties",
  tessellation: "tessellated geometry (often the graphics of PMI)", admin: "people, organisations, dates, approvals",
  assembly: "assembly structure", unclassified: "types not (yet) in entity_classes.csv",
};
const ITEM_NOTE = {
  "named product": "a product name other than the exporter's default",
  "assembly": "XDE sees a product structure (assembly with components)",
  "colours": "faces or bodies carry a colour", "layers": "presentation layers",
  "validation properties": "the file states volume, area or centroid, to check its own reading",
  "semantic PMI": "dimensions, tolerances or datums as data, tied to faces",
  "PMI graphics": "dimension and tolerance annotations as drawn (polylines)",
  "saved views": "named camera views",
};
const PMI_COLOUR = 0x0b6e4f, PMI_HOVER = 0xd0201b, TO = new THREE.Color(0x3c7dd9);
let contentSide = 0, contentItems = [];
const tidy = (s) => String(s ?? "").replace(/^(DimensionType|GeomToleranceType|DimensionQualifier|GeomToleranceMatReqModif|GeomToleranceZoneModif|GeomToleranceModif|DimensionModif|ProjectionType)_/, "")
  .replace(/_/g, " ").replace(/([a-z])([A-Z])/g, "$1 $2").toLowerCase();
const num = (x) => x == null ? "–" : fmt(x, 6);

function contentItem(side, item) {
  // an entry that highlights faces (A: yellow, the dimension's other side: blue) and draws its graphics
  contentItems.push(item);
  return `data-side="${side}" data-ci="${contentItems.length - 1}"`;
}
function itemSets(side, it) {
  const sets = [null, null], m = new Map();
  for (const n of [...(it.faces ?? []), ...(it.edges ?? [])]) m.set(n, n[0] === "f" ? HI : HI_EDGE);
  for (const n of [...(it.to?.faces ?? []), ...(it.to?.edges ?? [])]) m.set(n, TO);
  if (it.colour) for (const n of it.faces ?? []) m.set(n, it.colour);
  sets[side] = m.size ? m : null;
  return sets;
}
const facesNote = (side, it) => {
  const n = (it.faces?.length ?? 0) + (it.edges?.length ?? 0) + (it.to?.faces?.length ?? 0) + (it.to?.edges?.length ?? 0);
  return n ? `<span class="hint">${[...(it.faces ?? []), ...(it.edges ?? [])].slice(0, 6).join(" ")}${
    it.to ? ` → ${[...(it.to.faces ?? []), ...(it.to.edges ?? [])].slice(0, 4).join(" ")}` : ""}${n > 8 ? " …" : ""}</span>`
    : `<span class="hint">no face</span>`;
};

function valueText(d) {
  if (d.range) return `${num(d.range[0])} – ${num(d.range[1])}`;
  const v = d.value || d.stated?.["nominal value"];
  if (!v && !d.stated) return `<span class="hint">no value stated</span>`;
  const tol = d.tolerance ? (d.tolerance[0] === d.tolerance[1] ? ` ± ${num(d.tolerance[1])}`
    : ` <sup>+${num(d.tolerance[1])}</sup><sub>−${num(Math.abs(d.tolerance[0]))}</sub>`) : "";
  return `${num(v)}${tol}`;
}

function pmiTables(side, c) {
  const p = c.pmi, rows = [];
  const pres = (x) => x.presentation?.polylines?.length ? "✎" : "";
  const dims = p.dimensions.filter((d) => !d.type.endsWith("DimensionPresentation"));
  const drawn = p.dimensions.filter((d) => d.type.endsWith("DimensionPresentation"));
  if (dims.length) rows.push(`<h4>Dimensions (${dims.length})</h4><table class="ctable"><tr><th>name</th><th>kind</th><th>value</th><th>applies to</th><th></th></tr>${
    dims.map((d) => `<tr class="citem" ${contentItem(side, d)}><td>${esc(d.label ?? "")}</td><td>${esc(tidy(d.type))}${
      d.qualifier && !d.qualifier.endsWith("None") ? `, ${esc(tidy(d.qualifier))}` : ""}</td><td>${valueText(d)}</td><td>${facesNote(side, d)}</td><td>${pres(d)}</td></tr>`).join("")}</table>`);
  if (p.tolerances.length) rows.push(`<h4>Geometric tolerances (${p.tolerances.length})</h4><table class="ctable"><tr><th>name</th><th>kind</th><th>zone</th><th>datums</th><th>applies to</th><th></th></tr>${
    p.tolerances.map((g) => `<tr class="citem" ${contentItem(side, g)}><td>${esc(g.label ?? "")}</td><td>${esc(tidy(g.type))}</td><td>${num(g.value)}${
      g.material && !g.material.endsWith("None") ? ` <span title="${g.material.endsWith("_M") ? "maximum" : "least"} material condition">${g.material.endsWith("_M") ? "Ⓜ" : g.material.endsWith("_L") ? "Ⓛ" : esc(tidy(g.material))}</span>` : ""}${
      g.zone && !g.zone.endsWith("None") ? ` <span class="hint">${esc(tidy(g.zone))} zone</span>` : ""}${g.modifiers?.length ? ` <span class="hint">${esc(g.modifiers.map(tidy).join(", "))}</span>` : ""}</td><td class="nowrap">${
      esc((g.datums ?? []).filter(Boolean).join(" | ") || "–")}</td><td>${facesNote(side, g)}</td><td>${pres(g)}</td></tr>`).join("")}</table>`);
  if (p.datums.length) {
    const byName = new Map();
    for (const d of p.datums) {
      const k = d.name ?? "?", e = byName.get(k) ?? { name: k, faces: [], edges: [], presentation: { polylines: [] }, n: 0 };
      e.faces.push(...(d.faces ?? []).filter((f) => !e.faces.includes(f)));
      e.edges.push(...(d.edges ?? []).filter((f) => !e.edges.includes(f)));
      e.presentation.polylines.push(...(d.presentation?.polylines ?? []));
      e.n++; byName.set(k, e);
    }
    rows.push(`<h4>Datums (${byName.size} names, ${p.datums.length} entries)</h4><table class="ctable"><tr><th>datum</th><th>entries</th><th>feature</th><th></th></tr>${
      [...byName.values()].map((d) => `<tr class="citem" ${contentItem(side, d)}><td>${esc(d.name)}</td><td>${d.n}</td><td>${facesNote(side, d)}</td><td>${pres(d)}</td></tr>`).join("")}</table>`);
  }
  if (drawn.length) rows.push(`<h4>Drawn dimensions without a semantic value (${drawn.length})</h4><p class="hint">Annotations the file draws
    and ties to faces, but whose value is only in the drawing.</p><table class="ctable">${
    drawn.map((d) => `<tr class="citem" ${contentItem(side, d)}><td>${esc(d.presentation?.name ?? d.label ?? "")}</td><td>${facesNote(side, d)}</td><td>${pres(d)}</td></tr>`).join("")}</table>`);
  if (p.graphical.length) rows.push(`<h4>Graphics only (${p.graphical.length})</h4><p class="hint">Annotation drawings with no semantic counterpart the reader could find.</p><table class="ctable">${
    p.graphical.map((g) => `<tr class="citem" ${contentItem(side, { presentation: { polylines: g.polylines } })}><td>${esc(g.name || "(unnamed)")}</td><td>${g.polylines.length} polylines</td></tr>`).join("")}</table>`);
  return rows.join("") || `<p class="hint">No PMI: the file carries no dimensions, tolerances, datums or annotations.</p>`;
}

function censusTable(c) {
  return `<table class="ctable"><tr><th>class</th><th>entities</th><th>what it is</th></tr>${
    Object.entries(c.census).sort((a, b) => b[1].entities - a[1].entities).map(([k, v]) => `<tr><td>
      <details><summary>${esc(k.replace(/_/g, " "))}</summary><div class="mono small">${
      Object.entries(v.types).map(([t, n]) => `${esc(t)} ${n}`).join("<br>")}</div></details></td>
      <td>${v.entities}</td><td class="hint">${esc(CLASS_NOTE[k] ?? "")}</td></tr>`).join("")}</table>`;
}

function treeHtml(side, nodes) {
  return `<ul class="plist">${nodes.map((n) => `<li${n.faces?.length ? ` class="citem" ${contentItem(side, n)}` : ""}>${esc(n.name ?? "(unnamed)")}
    <span class="hint">${esc(n.kind)}</span>${n.children?.length ? treeHtml(side, n.children) : ""}</li>`).join("")}</ul>`;
}

async function overviewHtml() {
  const ov = await loadOverview();
  if (!ov) return "";
  const cs = Object.entries(ov);
  return `<details class="overview"><summary>What the files of each collection carry</summary>
    <table class="ctable"><tr><th></th>${cs.map(([, v]) => `<th>${esc(v.title)}<br><span class="hint">${v.read} files</span></th>`).join("")}</tr>
    ${Object.keys(ITEM_NOTE).map((k) => `<tr><td title="${esc(ITEM_NOTE[k])}">${esc(k)}</td>${cs.map(([, v]) =>
      `<td>${v.items[k] ? `${v.items[k]}` : `<span class="hint">0</span>`}</td>`).join("")}</tr>`).join("")}
    <tr><td>PMI items</td>${cs.map(([, v]) => `<td>${Object.values(v.pmi_totals).reduce((a, b) => a + b, 0) || `<span class="hint">0</span>`}</td>`).join("")}</tr>
    <tr><td>schemas</td>${cs.map(([, v]) => `<td class="small">${Object.entries(v.schemas).map(([s, n]) => `${esc(s.split("_").slice(0, 3).join(" ").toLowerCase())} ${n}`).join("<br>")}</td>`).join("")}</tr>
    <tr><td>originating system</td>${cs.map(([, v]) => `<td class="small">${Object.entries(v.systems).map(([s, n]) => `${esc(s)} ${n}`).join("<br>")}</td>`).join("")}</tr>
    ${[...new Set(cs.flatMap(([, v]) => Object.keys(v.classes)))].sort().map((k) => `<tr><td title="${esc(CLASS_NOTE[k] ?? "")}">${esc(k.replace(/_/g, " "))} entities</td>${
      cs.map(([, v]) => `<td>${v.classes[k] ? `${v.classes[k].files} <span class="hint">× ~${v.classes[k].mean_entities}</span>` : `<span class="hint">–</span>`}</td>`).join("")}</tr>`).join("")}
    </table><p class="hint">Files having each item; entity classes as files × mean entities per file. Hover a row name for what it means.</p></details>`;
}

let contentTicket = 0;
export async function renderContent() {
  const ticket = ++contentTicket, side = contentSide, m = ctx.model(side);
  const c = await loadContent(m), ov = await overviewHtml();
  if (ticket !== contentTicket) return;
  contentItems = [];
  ctx.views.forEach((v) => { v.overlay("pmi", null); v.overlay("hover", null); });
  const head = `<div class="graph-bar">${ctx.n > 1 ? `${tag(side)} <b>${esc(m.name)}</b>
    <button data-cside="${1 - side}">show ${side ? "A" : "B"}</button>` : ""}
    <label><input type="checkbox" id="c-pmi"> all PMI graphics</label>
    <label><input type="checkbox" id="c-colours"> file colours</label></div>`;
  if (!c || !c.census) {
    $("tab-content").innerHTML = head + `<p class="hint">${c ? `The file could not be read: ${esc((c.errors ?? []).join("; "))}`
      : "No extracted content for this model (python -m canon.content, then python -m viewer.build --content-only)."}</p>` + ov;
    return;
  }
  const h = c.header, fn = h.file_name ?? {}, u = c.units;
  const cv = c.computed?.volume;
  const val = c.validation.map((v) => {
    const rel = v.kind === "volume" && v.value && cv ? (cv - v.value) / v.value : null;
    return `<tr><td>${esc(v.kind)}</td><td>${num(v.value)} mm${v.kind === "volume" ? "³" : "²"}${v.unit !== "millimetre" ?
      ` <span class="hint">(written: ${num(v.as_written)} ${esc(v.unit)}${v.kind === "volume" ? "³" : "²"})</span>` : ""}</td><td>${rel == null ? "" :
      `<span class="${Math.abs(rel) > 1e-3 ? "bad" : "hint"}">canonical: ${num(cv)} mm³ (${rel >= 0 ? "+" : ""}${(100 * rel).toPrecision(3)}%)</span>`}</td></tr>`;
  }).join("") + (c.validation_centroids ?? []).slice(0, 1).map((v) => `<tr><td>centroid</td><td colspan="2">(${v.centroid.map((x) => fmt(x, 5)).join(", ")})
    <span class="hint">as the reader gives it</span></td></tr>`).join("");
  const colours = c.colours.map((x) => `<tr class="citem" ${contentItem(side, { faces: x.faces, colour: new THREE.Color(x.rgb) })}>
    <td><span class="swatch" style="background:${x.rgb}"></span> ${esc(x.rgb)}</td><td>${x.count ?? x.faces.length} faces${x.bodies ? `, ${x.bodies} bodies` : ""}${
      (x.count ?? 0) > x.faces.length ? ` <span class="hint">(${x.faces.length} tied to canonical faces)</span>` : ""}</td></tr>`).join("");
  const layers = c.layers.map((x) => `<tr class="citem" ${contentItem(side, x)}><td>${esc(x.name)}</td><td>${x.members} members, ${facesNote(side, x)}</td></tr>`).join("");
  const viewsHtml = c.views.map((v, i) => `<tr><td>${esc(v.name ?? `view ${i + 1}`)}</td><td>${esc(tidy(v.projection))}</td><td>${(v.pmi ?? []).length} PMI items</td>
    <td><button data-look="${i}">look along</button></td></tr>`).join("");
  const nPmi = c.pmi.dimensions.length + c.pmi.tolerances.length + c.pmi.datums.length + c.pmi.graphical.length;
  $("tab-content").innerHTML = head + `
    <p class="hint">What the STEP file says besides the shape, as written. Hover a row to see the faces it refers to
      (yellow; the other end of a dimension blue) and its annotation graphics (red); click to keep it.
      ✎: the file draws it.</p>
    <h3>File</h3><table class="ctable">
      <tr><td>schema</td><td class="small">${esc((h.schema ?? []).join(", "))}</td></tr>
      <tr><td>description</td><td>${esc((h.description ?? []).join(" · ") || "–")}</td></tr>
      <tr><td>name, time</td><td>${esc(fn.name ?? "–")}, ${esc(fn.time_stamp ?? "–")}</td></tr>
      <tr><td>system</td><td>${esc([fn.originating_system, fn.preprocessor_version].filter(Boolean).join(" / ") || "not stated")}</td></tr>
      <tr><td>products</td><td>${c.products.entities.map((p) => esc(p.name || p.id || "(unnamed)")).join(", ") || "–"}</td></tr>
      <tr><td>units</td><td>${esc(u.length ?? "–")}, uncertainty ${u.uncertainty ?? "–"}</td></tr></table>
    ${c.products.tree.length ? `<details><summary>Product structure as OpenCascade's XDE reader sees it</summary>${treeHtml(side, c.products.tree)}</details>` : ""}
    <h3>Validation properties</h3>${val ? `<p class="hint">What the sending system measured, so the receiver can check its reading;
      compared with the volume of our canonical representation.</p><table class="ctable">${val}</table>` : `<p class="hint">none stated</p>`}
    <h3>Colours</h3>${colours ? `<table class="ctable">${colours}</table>` : `<p class="hint">none</p>`}
    <h3>Layers</h3>${layers ? `<table class="ctable">${layers}</table>` : `<p class="hint">none</p>`}
    <h3>PMI (${nPmi})</h3>${pmiTables(side, c)}
    <h3>Saved views</h3>${viewsHtml ? `<table class="ctable">${viewsHtml}</table>` : `<p class="hint">none</p>`}
    <h3>Entities by class (${Object.values(c.census).reduce((a, b) => a + b.entities, 0)})</h3>${censusTable(c)}
    ${c.faces_mapped === false ? `<p class="hint">This model's canonical representation predates provenance tracking: items are not tied to faces (re-extract it to see them on the model).</p>` : ""}
    ${c.errors?.length ? `<p class="bad">Reading problems: ${esc(c.errors.join("; "))}</p>` : ""}
    ${ov}`;
  const all = [...c.pmi.dimensions, ...c.pmi.tolerances, ...c.pmi.datums].flatMap((x) => x.presentation?.polylines ?? [])
    .concat(c.pmi.graphical.flatMap((g) => g.polylines));
  $("c-pmi").disabled = !all.length;
  $("c-pmi").onchange = (e) => ctx.views[side].overlay("pmi", e.target.checked ? { lines: all, color: PMI_COLOUR } : null);
  $("c-colours").disabled = !c.colours.length;
  $("c-colours").onchange = (e) => {
    const sets = [null, null];
    if (e.target.checked) { const mp = new Map(); for (const x of c.colours) for (const f of x.faces) mp.set(f, new THREE.Color(x.rgb)); sets[side] = mp; }
    stick(sets);
  };
}

$("tab-content").addEventListener("mouseover", (e) => {
  const el = e.target.closest(".citem");
  if (!el) return;
  const side = +el.dataset.side, it = contentItems[+el.dataset.ci];
  preview(itemSets(side, it));
  ctx.views[side].overlay("hover", it.presentation?.polylines?.length ? { lines: it.presentation.polylines, color: PMI_HOVER, front: true } : null);
});
$("tab-content").addEventListener("mouseout", (e) => {
  const el = e.target.closest(".citem");
  if (!el || e.relatedTarget?.closest?.(".citem") === el) return;
  unpreview();
  ctx.views.forEach((v) => v.overlay("hover", null));
});
$("tab-content").addEventListener("click", (e) => {
  const sw = e.target.closest("[data-cside]");
  if (sw) { contentSide = +sw.dataset.cside; renderContent(); return; }
  const look = e.target.closest("[data-look]");
  if (look) { loadContent(ctx.model(contentSide)).then((c) => ctx.views[contentSide].lookAlong(c.ctx.views[+look.dataset.look].direction)); return; }
  const el = e.target.closest(".citem");
  if (!el) return;
  const side = +el.dataset.side, it = contentItems[+el.dataset.ci];
  document.querySelectorAll("#tab-content .citem.picked").forEach((x) => x.classList.remove("picked"));
  el.classList.add("picked");
  stick(itemSets(side, it));
  ctx.views[side].overlay("kept", it.presentation?.polylines?.length ? { lines: it.presentation.polylines, color: PMI_HOVER } : null);
});
