// Pipeline and STEP provenance: what each stage of canon/extract.py did, the STEP
// entity tree, and the inspector of a face or edge; for one or two models.

import { $, esc, fmt, ctx, sides, tag, preview, unpreview, stick } from "./core.js";
import { groupInstances, instItems, hoverInstances, pickInstances } from "./patterns.js";
import { renderLogic } from "./logic.js";

// What each stage of canon/extract.py did to A and B (canon.meta.pipeline),
// from the STEP file as declared to the similarity score. Faces, edges and
// STEP ids are links: hover to see them on the model, click to inspect.

export const stepCache = new Map();
export async function stepFile(m) {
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

export const sid = (side, id) => `<a class="sid" href="#" data-side="${side}" data-sid="${id}">#${id}</a>`;
export const sids = (side, ids, max = 8) => !ids?.length ? "<i>no STEP id</i>" :
  ids.slice(0, max).map((i) => sid(side, i)).join(" + ") + (ids.length > max ? ` + ${ids.length - max} more` : "");
export const nodeLink = (side, id) => `<span class="node" data-side="${side}" data-node="${id}">${id}</span>`;
export const nodeGroup = (side, ids, text) => ids.length === 1 ? nodeLink(side, ids[0]) :
  `<span class="node" data-side="${side}" data-nodes="${ids.join(" ")}">${text ?? `${ids.length} elements`}</span>`;
export const nodesOfStep = (m, id) => Object.entries(m.canon.nodes).filter(([, n]) => n.attrs.prov?.includes(id)).map(([k]) => k);
export const plainList = (items, empty = "none") => items.length ? `<ul class="plist">${items.map((x) => `<li>${x}</li>`).join("")}</ul>` : `<p class="hint">${empty}</p>`;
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
  { key: "read", title: "Reading and checking", what: "OpenCascade's STEP reader; level-0 check (BRepCheck); healing (canon/read.py)",
    line: (st) => `${st.faces} faces from ${st.step_faces} STEP faces, ${st.outside_solids ? `<b>${st.outside_solids.faces + st.outside_solids.edges} elements outside the solid left out</b>, ` : ""}${st.valid ? "valid" : `<b class="bad">${st.defects.length} defect${st.defects.length === 1 ? "" : "s"}</b>`}${st.reader_splits?.length ? `, <b>${st.reader_splits.length} split</b>` : ""}`,
    detail: (st, side) => `
      <p>Reader: transferred ${st.reader === "roots" ? "the file's root products" : "its shape representations directly (no product structure)"};
        ${st.faces} faces and ${st.edges} edges.</p>
      <h4>Faces the reader split</h4>${plainList((st.reader_splits ?? []).map((x) =>
        `STEP face ${sids(side, x.prov)} (${esc(x.surface)}) became ${nodeGroup(side, x.nodes, `${x.pieces} faces`)}${x.prov.length ? "" : ` (STEP face not identified, ${x.candidates} candidates)`}`),
        "none: every face read corresponds to one STEP face")}
      <h4>Defects (level-0 check)</h4>${plainList(st.defects.map((d) =>
        `${d.node ? nodeLink(side, d.node) : d.shape} ${sids(side, d.prov)}: <span class="mono">${esc(d.status.join(", "))}</span>`), "none: the shape is valid")}
      ${st.outside_solids ? `<h4>Left out: outside the solids</h4><p>${st.outside_solids.faces} faces ${sids(side, st.outside_solids.face_prov)},
        ${st.outside_solids.edges} edges ${sids(side, st.outside_solids.edge_prov)}. <span class="hint">${esc(st.outside_solids.note)}.</span></p>` : ""}
      <h4>Healing</h4><p class="hint">${esc(st.healing)}</p>` },
  { key: "units", title: "Units", what: "lengths to mm, angles to radians (canon/read.py)",
    line: (st) => `${st.file_unit ?? "?"} → mm`,
    detail: (st) => `<p>Declared length unit: <b>${esc(st.file_unit ?? "none")}</b>. ${esc(st.note)}.</p>` },
  { key: "recognise", title: "Analytic recognition", what: "B-spline faces and edges that equal a plane, cylinder, … within ε are replaced by it (canon/read.py)",
    line: (st) => st.faces.length + st.edges.length ? `${st.faces.length} faces, ${st.edges.length} edges recognised` : "nothing to do",
    detail: (st, side) => {
      const grouped = (xs, what) => Object.entries(Object.groupBy(xs, (x) => `${x.from} → ${x.to}`)).map(([k, v]) =>
        `${v.length} ${what}, ${esc(k)}: ${v.slice(0, 40).map((x) => `${nodeLink(side, x.node)} (${sids(side, x.prov, 2)})`).join(", ")}${v.length > 40 ? ", …" : ""}`);
      return `<p class="hint">ε = ${fmt(st.eps_mm)} mm. Recognised elements keep their STEP ids, so the B-spline definition can be inspected.</p>
        ${plainList([...grouped(st.faces, "faces"), ...grouped(st.edges, "edges")], "nothing to do: the file has analytic geometry")}`;
    } },
  { key: "normalise", title: "Pose and scale", what: "positions relative to the centroid, sizes relative to the radius of gyration L (canon/normalise.py)",
    line: (st) => `L = ${fmt(st.scale_L_mm, 4)} mm`,
    detail: (st) => `<p>Centroid (${st.centroid_mm.map((x) => fmt(x, 4)).join(", ")}) mm; L = ${fmt(st.scale_L_mm, 5)} mm. ${esc(st.note)}.</p>` },
  { key: "merge", title: "Merging and cleanup", what: "adjacent faces on the same surface, and edges between the same faces on the same curve, become one; seams go (canon/merge.py)",
    line: (st) => `faces ${st.faces_before}→${st.faces_after}, edges ${st.edges_before}→${st.edges_after}`,
    detail: (st, side) => `
      <h4>Merged faces</h4>${plainList(st.faces.map((x) => `${nodeLink(side, x.node)} (${esc(x.surface)}) ← ${x.count} faces ${sids(side, x.from)}`), "none")}
      <h4>Merged edges</h4>${plainList(st.edges.slice(0, 60).map((x) => `${nodeLink(side, x.node)} (${esc(x.curve)}) ← ${x.count} edges ${sids(side, x.from)}`).concat(st.edges.length > 60 ? [`… ${st.edges.length - 60} more`] : []), "none")}
      <h4>Dropped edges and vertices</h4>${plainList(Object.entries(st.dropped_counts).filter(([, n]) => n).map(([k, n]) =>
        `${n} ${k === "seam" ? "seams (where a closed surface's parametrisation meets itself)" : k === "degenerated" ? "degenerated edges (zero length, e.g. at a cone's apex)" : k === "split_vertices" ? "vertices that only marked where a merged edge was split (e.g. by a seam)" : "edges inside merged faces"}${k === "split_vertices" ? "" : `: ${sids(side, st.dropped[k], 12)}`}`), "none")}` },
  { key: "reference", title: "Canonical graph", what: "L1 faces and edges with shared L2 reference nodes (canon/reference.py)",
    line: (st) => `${st.faces} faces, ${st.edges} edges, ${st.axes} axes, ${st.planes} planes`,
    detail: (st) => `<p>${st.bodies} bodies, ${st.faces} faces, ${st.edges} edges, ${st.vertices} vertices; reference nodes:
      ${st.directions} directions, ${st.axes} axes, ${st.planes} planes, ${st.centres} centres. ${esc(st.note)}.</p>
      <p><a href="#" data-goto="labels">node labels ›</a></p>` },
  { key: "patterns", title: "Relational patterns", what: "relational/vocabulary.pl (entities.pl + patterns.pl) derives instances from the graph",
    line: (_, m) => `${m.patterns.length} instances, ${new Set(m.patterns.map((p) => p[0])).size} kinds`,
    detail: (_, side, m) => `<p>${Object.entries(Object.groupBy(m.patterns, (p) => p[0])).map(([k, v]) => `${esc(k)} ×${v.length}`).join(", ")}.</p>
      <p><a href="#" data-goto="patterns">instances ›</a> &nbsp; <a href="#" data-goto="logic">rules, proofs, why not ›</a></p>` },
];

export function renderPipeline() {
  const ms = sides().map((sd) => ctx.model(sd));
  const stage = (m, key) => key === "patterns" ? {} : m.canon.meta.pipeline?.find((s) => s.step === key);
  if (ms.some((m) => !m.canon.meta.pipeline)) {
    $("tab-pipeline").innerHTML = `<p class="hint">No pipeline log: re-run <code>canon.extract</code> and <code>viewer.build</code>.</p>`;
    return;
  }
  const one = ms.length === 1;
  const rows = STAGES.map((S, k) => {
    const st = ms.map((m) => stage(m, S.key)), lines = ms.map((m, sd) => S.line(st[sd], m));
    return `<details class="stage${!one && lines[0] !== lines[1] ? " differs" : ""}${one ? " one" : ""}" data-stage="${S.key}">
      <summary><span class="num">${k + 1}</span><span class="title">${S.title}</span>
        ${lines.map((l, sd) => `<span class="${sd ? "b" : "a"}">${l}</span>`).join("")}</summary>
      <p class="hint what">${esc(S.what)}</p>
      <div class="cols${one ? " one" : ""}">${ms.map((m, sd) => `<div>${S.detail(st[sd], sd, m)}</div>`).join("")}</div></details>`;
  }).join("");
  $("tab-pipeline").innerHTML = `
    <p class="hint">From the STEP file to ${one ? "the relational patterns" : "the similarity score"}: what each stage of
      <code>canon/extract.py</code> did${one ? "" : " to A and B. Stages whose outcome differs are marked"}. Expand a stage for
      the elements it changed; <b>hover</b> a face, edge or STEP id (<span class="mono">#17</span>) to see it on the model,
      <b>click</b> to inspect it, with its history and its lines in the file.</p>
    <div class="stage-head${one ? " one" : ""}"><span></span><span>stage</span>${ms.map((m, sd) => `<span>${tag(sd)} ${esc(m.name)}</span>`).join("")}</div>
    ${rows}
    ${ctx.pipelineTail ? ctx.pipelineTail(STAGES.length + 1) : ""}`;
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
  const f = stepCache.get(ctx.model(+d.dataset.side).file);
  f.then((f) => {
    const kids = [...new Set(stepRefs(f.ents.get(+d.dataset.id) ?? ""))];
    d.insertAdjacentHTML("beforeend", `<div class="kids">${kids.map((k) => entityHtml(d.dataset.side, f, k)).join("")}</div>`);
  });
}
document.addEventListener("toggle", (e) => { if (e.target.matches?.("details.ent")) fillEntity(e.target); }, true);

export async function stepSection(side, m, ids) {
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
export function history(m, node) {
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

export async function inspectStep(side, id) {
  const m = ctx.model(side), nodes = nodesOfStep(m, id);
  const sets = [null, null];
  sets[side] = new Set(nodes);
  stick(sets);
  $("tab-inspect").innerHTML = `<p>${tag(side)} <b>${esc(m.name)}</b>,
      STEP entity <code>#${id}</code> in <span class="mono">${esc(m.file)}</span></p>
    <p>Canonical elements built from it: ${nodes.map((n) => nodeLink(side, n)).join(", ") || "none (not a face or an edge, or dropped)"}</p>
    <div id="step-here">loading…</div>`;
  ctx.activateTab("inspect");
  $("step-here").innerHTML = await stepSection(side, m, [id]);
}

export async function showHeader(side) {
  const m = ctx.model(side), f = await stepFile(m);
  $("tab-inspect").innerHTML = `<p>${tag(side)} <b>${esc(m.name)}</b>,
    header of <span class="mono">${esc(m.file)}</span></p><pre class="step-header">${esc(f.header)}</pre>`;
  ctx.activateTab("inspect");
}

function previewLink(el) {
  const side = +el.dataset.side, sets = sides().map(() => new Set());
  if (el.dataset.sid) sets[side] = new Set(nodesOfStep(ctx.model(side), +el.dataset.sid));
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
    if (el.dataset.goto) { ctx.activateTab(el.dataset.goto); if (el.dataset.goto === "logic") renderLogic(); return; }
    if (el.classList.contains("step-header")) { showHeader(+el.dataset.side); return; }
    if (el.dataset.sid) { inspectStep(+el.dataset.side, +el.dataset.sid); return; }
    if (el.dataset.node) inspect(+el.dataset.side, el.dataset.node);
  }, true);
}

// ---------------------------------------------------------------- inspect a face

export function inspect(side, node) {
  document.querySelectorAll(".inst.picked").forEach((x) => x.classList.remove("picked"));
  if (!node) { stick([null, null]); $("tab-inspect").innerHTML = inspectHint; return; }
  const m = ctx.model(side), info = m.canon.nodes[node];
  const sets = [null, null];
  sets[side] = new Set([node]);
  stick(sets);
  const v = (x) => Array.isArray(x) ? `(${x.map((y) => fmt(y, 4)).join(", ")})` : typeof x === "number" ? fmt(x, 5) : String(x);
  const idxs = m.patterns.map((_, i) => i).filter((i) => m.support[i].includes(node));
  // edges bounding this face, with their attributes
  const edges = Object.entries(m.canon.nodes).filter(([id]) => id[0] === "e" &&
    m.support.some((s, i) => m.patterns[i][0] === "adjacency" && s.includes(id) && s.includes(node)));
  $("tab-inspect").innerHTML = `
    <p>${tag(side)} <b>${esc(m.name)}</b>,
      ${node[0] === "e" ? "edge" : "face"} <code>${esc(node)}</code> <span class="mono">${esc(info?.label ?? "")}</span></p>
    <table>${Object.entries(info?.attrs ?? {}).filter(([k]) => k !== "prov").map(([k, x]) =>
      `<tr><td class="mono">${esc(k)}</td><td class="mono">${esc(v(x))}</td></tr>`).join("")}</table>
    ${matcherRow(side, m, node)}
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
  ctx.activateTab("inspect");
  stepSection(side, m, info?.attrs?.prov).then((h) => { const el = $("step-here"); if (el) { el.className = ""; el.innerHTML = h; } });
}
// The matcher's row of a face or edge (its surface or adjacency instance as the DeepLog
// match compares it), from the pair's explanation: per column its value, whether it is
// structure (decides the pairing) or measurement (costs once paired), the model's learned
// floor lambda and tolerance sigma, and, for the entity's counterpart in the other part, the
// counterpart's value and the column's factor lambda + (1 - lambda) exp(-d^2 / (2 sigma^2)).
// A pair's weight is the product of its factors (structure and size separately).
function matcherRow(side, m, node) {
  if (ctx.n !== 2 || !ctx.matchPair) return "";
  const head = "<h3>Matcher row</h3>";
  const mp = ctx.matchPair(), info = ctx.matchModel?.();
  if (!mp) return `${head}<p class="hint">No match explanation for this pair.</p>`;
  const i = m.patterns.findIndex((p, k) => (p[0] === "surface" || p[0] === "adjacency") && m.support[k][0] === node);
  if (i < 0) return `${head}<p class="hint">This entity has no surface or adjacency row.</p>`;
  const t = mp.types.find((x) => x.pattern === m.patterns[i][0] && x.rows?.[side]?.some((r) => r[0].includes(i)));
  if (!t) return `${head}<p class="hint">The explanation has no rows (built before rows were exported:
    rebuild with viewer/build.py --match-only).</p>`;
  const row = t.rows[side].find((r) => r[0].includes(i));
  const mt = t.matches.find((x) => x[side] === i);
  const other = mt && t.rows[1 - side]?.find((r) => r[0].includes(mt[1 - side]));
  const pid = info?.patterns?.indexOf(t.pattern) ?? -1;
  const cols = info?.columns?.[t.pattern] ?? [];
  const readable = (v, k) => {
    const c = cols[k] ?? "", meas = row[2][k] === "M";
    if (c.startsWith("sign")) return fmt(v, 3);
    if (c.endsWith("10 n")) return fmt(v / 10, 4);
    if (meas) return fmt(Math.exp(v), 4);
    return fmt(Math.expm1(v), 4);
  };
  let sProd = 1, mProd = 1;
  const lines = row[1].map((v, k) => {
    const lam = pid >= 0 ? info.lambda[pid][k] : null, sig = pid >= 0 ? info.sigma[pid][k] : null;
    let w = "", f = null;
    if (other && lam != null) {
      const y = other[1][k];
      f = lam + (1 - lam) * Math.exp(-((v - y) ** 2) / (2 * sig ** 2));
      if (row[2][k] === "M") mProd *= f; else sProd *= f;
      w = `<td class="mono">${esc(readable(y, k))}</td><td class="mono"${f < 0.5 ? ' style="color:#d62728;font-weight:bold"' : ""}>${fmt(f, 3)}</td>`;
    }
    return `<tr><td>${esc(cols[k] ?? `column ${k + 1}`)}</td><td>${row[2][k] === "M" ? "measurement" : "structure"}</td>
      <td class="mono">${esc(readable(v, k))}</td><td class="mono">${fmt(v, 4)}</td>
      <td class="mono">${lam != null ? fmt(lam, 3) : ""}</td><td class="mono">${sig != null ? fmt(sig, 3) : ""}</td>${w}</tr>`;
  }).join("");
  const who = side === 0 ? "B" : "A";
  const pnode = mt ? ctx.model(1 - side).support[mt[1 - side]]?.[0] : null;
  const pairNote = !mt ? `No counterpart in ${who}: unmatched (costs log eps).`
    : `Counterpart in ${who}, ${mt[2] > 0 ? "matched" : "proposed but too different to match"} (unify ${fmt(mt[3], 3)});
       product of the factors: structure ${fmt(sProd, 4)}, size ${fmt(mProd, 4)}:</p>
       <ul class="mono"><li class="node" data-side="${1 - side}" data-node="${esc(pnode)}">${esc(pnode)} (hover to see it, click to inspect it)</li></ul><p>`;
  return `${head}<p>${esc(t.pattern)}(${esc(t.sym.join(", "))}), ${row[0].length > 1 ? `one of ${row[0].length} identical copies (an orbit)` : "its own row"}.
      ${pairNote}</p>
    <table><tr><th>column</th><th>kind</th><th>value</th><th>as compared</th><th>λ</th><th>σ</th>${other ? `<th>${who}</th><th>factor</th>` : ""}</tr>${lines}</table>
    <p class="hint">Values are compared on a log scale (counts as log(1 + n), reals as log x). A factor is
      λ + (1 − λ)·exp(−d²/2σ²), d the difference of the compared values: 1 when they agree, down to λ.
      Structure factors decide the pairing; measurement factors cost once paired (red: below 0.5).</p>`;
}

export const inspectHint = `<p class="hint">Click a face on the model (or a face, edge or STEP id elsewhere) to see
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
