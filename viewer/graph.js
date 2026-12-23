// Canonical graph drawing (cytoscape), node labels and design / export tables,
// for one or two models.

import { $, esc, fmt, ctx, sides, tag, preview, unpreview, sticky, onStick } from "./core.js";
import { inspect } from "./provenance.js";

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
export const graphs = [null, null];
let graphDirty = true;
export const markGraphDirty = () => { graphDirty = true; };
export const graphShown = () => { if (graphDirty) renderGraphs(); };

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
export async function renderGraphs() {
  if ($("tab-labels").classList.contains("hidden")) { graphDirty = true; return; }
  graphDirty = false;
  cytoscape ??= (await import("https://cdn.jsdelivr.net/npm/cytoscape@3.30.2/dist/cytoscape.esm.min.mjs")).default;
  const opts = { refs: $("graph-refs").checked }, mode = $("graph-mode").value;
  const corr = mode === "match" ? ctx.correspondence?.() ?? null : null;
  $("graph-legend").innerHTML = corr ? `faces in the same colour are paired, one to one and jointly with the edges between them: the
      pairing maximises what the face pairs and the preserved edge pairs contribute to the match, so neighbours pair
      with neighbours (identical copies, like a gear's teeth, pair as whole blocks). The number and the fill strength
      give the pair's probability under the per-type match distribution (faded = another pairing is nearly as
      likely). Dark faces are unmatched; grey edges are paired along with their faces (<code>adjacency</code>),
      red ones unpaired. B is laid out with each matched face at its partner's place in A. Hover to see an element's partner.`
    : mode === "match" ? (ctx.n > 1 ? "no match explanation for this pair" : "correspondence needs two models: compare this part in the comparison viewer")
    : Object.entries(SURF_COLOUR).map(([k, c]) => `<span class="swatch" style="background:${c}"></span>${k}`).join(" ") +
      " &nbsp; edges: " + Object.entries(CONV_COLOUR).map(([k, c]) => `<span class="eswatch" style="border-color:${c}${k === "smooth" ? ";border-top-style:dashed" : ""}"></span>${k}`).join(" ");
  const posA = new Map();
  for (const side of sides()) {
    const m = ctx.model(side);
    graphs[side]?.destroy();
    const nf = Object.keys(m.canon.nodes).filter((id) => id[0] === "f").length;
    $(`graph-${side}-title`).innerHTML = `${tag(side)} ${esc(m.name)}: ${nf} faces, ${m.canon.graph.bounds.length} edges`;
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
      const sets = sides().map(() => new Set());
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

export function graphHighlight(sets) {
  graphs.forEach((cy, side) => {
    if (!cy) return;
    cy.elements().removeClass("hi");
    for (const id of sets[side] ?? []) cy.getElementById(id).addClass("hi");
  });
}

onStick(graphHighlight);
$("graph-mode").onchange = renderGraphs;
$("graph-refs").onchange = renderGraphs;
$("graph-fit").onclick = () => graphs.forEach((cy) => cy?.fit(undefined, 12));

// ---------------------------------------------------------------- canonical graph labels

export function renderLabels() {
  const ms = sides().map((sd) => ctx.model(sd).canon);
  const keys = [...new Set(ms.flatMap((c) => Object.keys(c.labels)))].sort();
  const metaKeys = [...new Set(ms.flatMap((c) => Object.keys(c.meta)))].filter((k) => !["source", "pipeline", "occ_faces"].includes(k));
  const v = (x) => (typeof x === "number" ? fmt(x, 4) : x === undefined || x === null ? "–" : typeof x === "object" ? JSON.stringify(x).slice(0, 60) : String(x));
  const tr = (k, xs, label) => `<tr class="${xs.length > 1 && v(xs[0]) !== v(xs[1]) ? "diff" : ""}"${label ? ` data-label="${esc(k)}"` : ""}><td class="mono">${esc(k)}</td>
      ${xs.map((x) => `<td class="num ${k === "valid" && x === false ? "bad" : ""}">${esc(v(x))}</td>`).join("")}</tr>`;
  $("labels-table").innerHTML = `
    <p class="hint">Node labels of the canonical graph (<code>canon/extract.py</code>), the vocabulary of
      <code>types-canon</code> and the first round of <code>wl3-canon</code>.${ms.length > 1 ? " Differing rows are highlighted." : ""}
      Hover a face or edge label to see those nodes on the model${ms.length > 1 ? "s" : ""}.</p>
    <table><tr><th>node label</th>${sides().map((sd) => `<th class="num">${ms.length > 1 ? (sd ? "B" : "A") : "count"}</th>`).join("")}</tr>
      ${keys.map((k) => tr(k, ms.map((c) => c.labels[k] ?? 0), true)).join("")}
      <tr class="section"><td colspan="${ms.length + 1}">extraction metadata</td></tr>
      ${metaKeys.map((k) => tr(k, ms.map((c) => c.meta[k]))).join("")}</table>`;
}

const labelNodes = (side, label) =>
  new Set(Object.entries(ctx.model(side).canon.nodes).filter(([, n]) => n.label === label).map(([id]) => id));
$("labels-table").addEventListener("mouseover", (e) => {
  const tr = e.target.closest("tr[data-label]");
  if (tr) preview(sides().map((sd) => labelNodes(sd, tr.dataset.label)));
});
$("labels-table").addEventListener("mouseout", (e) => {
  if (!e.relatedTarget?.closest?.("tr[data-label]")) unpreview();
});

// ---------------------------------------------------------------- design and export

export function renderDesign() {
  const ms = sides().map((sd) => ctx.model(sd));
  const v = (x) => (x === undefined ? "–" : typeof x === "object" ? JSON.stringify(x) : typeof x === "number" ? fmt(x, 4) : String(x));
  const block = (title, xs) => {
    const keys = [...new Set(xs.flatMap((x) => Object.keys(x ?? {})))];
    if (!keys.length) return `<tr class="section"><td colspan="${xs.length + 1}">${title}: none</td></tr>`;
    return `<tr class="section"><td colspan="${xs.length + 1}">${title}</td></tr>` + keys.map((k) =>
      `<tr class="${xs.length > 1 && v(xs[0]?.[k]) !== v(xs[1]?.[k]) ? "diff" : ""}"><td class="mono">${esc(k)}</td>
        ${xs.map((x) => `<td class="num">${esc(v(x?.[k]))}</td>`).join("")}</tr>`).join("");
  };
  const sig = ms.map((m) => { const { surface_types, ...rest } = m.signature ?? {}; return [rest, surface_types]; });
  $("tab-design").innerHTML = `
    <p class="hint">${ctx.designNote ?? ""}${ms.length > 1 ? " Differing rows are highlighted." : ""}</p>
    <table><tr><th></th>${ms.map((m, sd) => `<th class="num">${ms.length > 1 ? `${sd ? "B" : "A"}: ` : ""}${esc(m.name)}</th>`).join("")}</tr>
      ${block("design parameters", ms.map((m) => m.design))}
      ${block("export variant", ms.map((m) => m.export))}
      ${block("B-rep signature", sig.map((x) => x[0]))}
      ${block("faces per surface type", sig.map((x) => x[1]))}
      ${block("other", ms.map((m) => ({ volume: m.volume, file: m.file, triangles: m.triangles })))}</table>`;
}
