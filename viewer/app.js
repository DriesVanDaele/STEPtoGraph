// Similarity viewer: two models side by side, every method's verdict, and why.
// Data: viewer/data/ (index.json, per-group files, loaded when shown), written by `python -m viewer.build`.
// The panels shared with the single-model page (part.html) are in core.js,
// patterns.js, logic.js, provenance.js, content.js and graph.js.

import { THREE, $, esc, fmt, ctx, View, preview, unpreview, stick, sticky, clearSticky } from "./core.js";
import { fmtInst, groupInstances, instItems, hoverInstances, pickInstances, renderPatterns, kernelBreakdown } from "./patterns.js";
import { logic, renderLogic, showLogic } from "./logic.js";
import { renderPipeline, inspect, inspectStep, inspectHint } from "./provenance.js";
import { renderContent } from "./content.js";
import { graphs, renderGraphs, renderLabels, renderDesign, markGraphDirty, graphShown } from "./graph.js";

// group: what A and B are compared in, a and b index it. With B from another group
// (state.other), group is a pair computed on demand and ia, ib index home and other.
const state = { data: null, coll: null, group: null, a: 0, b: 1, home: null, other: null, ia: 0, ib: 1 };
const sideModel = (side) => state.group.models[side === 0 ? state.a : state.b];
ctx.n = 2;
ctx.model = sideModel;

// ---------------------------------------------------------------- 3D views

const views = [new View($("canvas-a"), 0x6f9be0, 0), new View($("canvas-b"), 0xe5a464, 1)];
ctx.views = views;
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
  const types = rec.map((t) => flip ? { ...t, a: t.b, b: t.a, pa: t.pb, pb: t.pa, rows: t.rows && [t.rows[1], t.rows[0]],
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

// The verdict is relative: B's rank among A's neighbours in the group (models practically
// identical to A set aside, sim > -0.02), and, as a second reading, the share of the group's
// pairs that are farther apart. Neither needs thresholds fitted to a model's scale; both
// need a group to compare against, so a pair on its own gets only the similarity value.
const IDENTICAL = -0.02;
function standing(g, a, b, sim) {
  if (sim > IDENTICAL) return { verdict: "practically identical", text: "" };
  const dm = g.dist[state.data.match_method];
  if (!dm || g.name === "pair") return { verdict: null, text: "" };
  const row = dm[a], d = row[b];
  let copies = 0, closer = 0, n = 0;
  row.forEach((x, j) => {
    if (j === a || x == null) return;
    if (-x > IDENTICAL) { copies++; return; }
    n++;
    if (x < d - 1e-9 * Math.max(1, Math.abs(d))) closer++;
  });
  const rank = closer + 1;
  let farther = 0, pairs = 0;
  dm.forEach((r, i) => r.forEach((x, j) => { if (j > i && x != null) { pairs++; if (x > d) farther++; } }));
  const verdict = rank === 1 ? "very similar" : rank <= Math.max(2, Math.ceil(0.1 * n)) ? "similar"
                : rank <= Math.ceil(0.5 * n) ? "somewhat different" : "very different";
  const after = copies ? ` (after ${copies} practically identical model${copies === 1 ? "" : "s"})` : "";
  const text = `${rank === 1 ? "B is A's nearest neighbour" : `B ranks ${rank} among A's neighbours`} in this group of ${n + copies + 1}${after}; `
             + `${pct(farther / Math.max(1, pairs))} of the group's pairs are farther apart`;
  return { verdict, text };
}

// ---------------------------------------------------------------- regions without a counterpart
// Faces and edges the correspondence pairs with an entity of the other side whose
// description agrees poorly (unify < 50%, or the pair not counted as matched: the face an
// engraving is cut into, which gained the letters' outlines as edges) are "changed" and
// listed with what differs. Those with no counterpart at all are joined into connected
// regions (an unmatched edge joins its unmatched faces). Each
// region is described by what it consists of, its share of the side's surface, and
// whether it is cut into or raised from the faces around it: the convexity of its
// boundary edges (one face in the region, one outside), convex where a pocket's walls
// meet the surrounding face, concave where a boss's walls meet its base.
function regions(mp, side) {
  const m = sideModel(side);
  const probs = (t) => side === 0 ? t.pa : t.pb;
  const faces = new Map(), edges = new Map(), allEdges = [], changed = [];
  for (const t of mp.types) {
    if (t.pattern !== "surface" && t.pattern !== "adjacency") continue;
    const partner = new Map(t.matches.map(([i, j, , u]) => side === 0 ? [i, [j, u]] : [j, [i, u]]));
    for (const [i, p] of probs(t)) {
      const sup = m.support[i], inst = m.patterns[i];
      if (t.pattern === "adjacency") allEdges.push({ e: sup[0], f: sup.slice(1), conv: inst[3] });
      const pt = partner.get(i);
      if (pt && (p < 0.5 || pt[1] < 0.5)) changed.push({ pattern: t.pattern, i, j: pt[0], unify: pt[1] });
      if (p >= 0.5 || pt) continue;
      if (t.pattern === "surface") faces.set(sup[0], { kind: inst[1], side: inst[2], frac: Number(inst[3]) || 0 });
      else edges.set(sup[0], { f: sup.slice(1), conv: inst[3] });
    }
  }
  const parent = new Map();
  const find = (x) => { while (parent.get(x) !== x) { parent.set(x, parent.get(parent.get(x))); x = parent.get(x); } return x; };
  const union = (x, y) => { const a = find(x), b = find(y); if (a !== b) parent.set(a, b); };
  for (const k of [...faces.keys(), ...edges.keys()]) parent.set(k, k);
  for (const [e, { f }] of edges) for (const x of f) if (faces.has(x)) union(e, x);
  const groups = new Map();
  for (const k of parent.keys()) (groups.get(find(k)) ?? groups.set(find(k), []).get(find(k))).push(k);
  const out = [];
  for (const nodes of groups.values()) {
    const fs = nodes.filter((k) => faces.has(k)), es = nodes.filter((k) => edges.has(k));
    const inR = new Set(fs);
    const kinds = new Map(), conv = new Map(), bound = new Map();
    for (const f of fs) { const d = faces.get(f), k = d.kind === "plane" ? "plane" : `${d.side} ${d.kind}`; kinds.set(k, (kinds.get(k) ?? 0) + 1); }
    for (const e of es) { const c = edges.get(e).conv; conv.set(c, (conv.get(c) ?? 0) + 1); }
    if (fs.length) for (const { f, conv: c } of allEdges) if (f.filter((x) => inR.has(x)).length === 1) bound.set(c, (bound.get(c) ?? 0) + 1);
    const nb = [...bound.values()].reduce((a, b) => a + b, 0);
    const shape = !nb ? "" : (bound.get("convex") ?? 0) >= 0.8 * nb ? "cut in" : (bound.get("concave") ?? 0) >= 0.8 * nb ? "raised" : "";
    out.push({ nodes, faces: fs.length, edges: es.length, kinds, conv, shape,
               frac: fs.reduce((s, f) => s + faces.get(f).frac, 0),
               maxFrac: Math.max(0, ...fs.map((f) => faces.get(f).frac)) });
  }
  out.sort((x, y) => (y.faces - x.faces) || (y.edges - x.edges));
  out.changed = changed;
  return out;
}

// what differs between two corresponding instances, by argument name
const ARG_NAMES = { surface: ["kind", "side", "area share", "convex edges", "concave edges", "smooth edges", "curved neighbours"],
                    adjacency: ["face kind", "face kind", "convexity"] };
function changeText(c, side) {
  const m = sideModel(side), o = sideModel(1 - side), x = m.patterns[c.i], y = o.patterns[c.j];
  const who = side === 0 ? ["A", "B"] : ["B", "A"], names = ARG_NAMES[c.pattern] ?? [];
  const diffs = [];
  x.slice(1).forEach((v, k) => {
    const w = y[k + 1];
    if (v === w || names[k] == null) return;
    const a = Number(v), b = Number(w);
    if (!Number.isNaN(a) && !Number.isNaN(b) && Math.abs(a - b) <= 0.05 * Math.max(Math.abs(a), Math.abs(b))) return;
    diffs.push(`${names[k]} ${names[k] === "area share" ? `${fmt(100 * a, 2)}% vs ${fmt(100 * b, 2)}%` : `${v} vs ${w}`}`);
  });
  const what = c.pattern === "surface" ? `${x[1] === "plane" ? "plane" : `${x[2]} ${x[1]}`} ${m.support[c.i][0]}` : `edge ${m.support[c.i][0]}`;
  return `${who[0]}'s ${what} corresponds to ${who[1]}'s ${o.support[c.j][0]}, but differs${diffs.length ? `: ${diffs.join(", ")}` : ""} (unify ${pct(c.unify)})`;
}

const countList = (m, name) => [...m].sort((x, y) => y[1] - x[1]).map(([k, n]) => `${n} ${k}`).join(", ") + (name ? ` ${name}` : "");
function regionText(r) {
  const parts = [];
  if (r.faces) parts.push(`${plural(r.faces, "face", "faces")} (${countList(r.kinds)})`);
  if (r.edges) parts.push(`${plural(r.edges, "edge", "edges")} (${countList(r.conv)})`);
  const p100 = (x) => x < 0.001 ? "<0.1" : fmt(100 * x, 2);
  const share = r.faces ? `, ${p100(r.frac)}% of the surface${r.faces > 1 && r.maxFrac >= 0.001 && r.maxFrac > 0.5 * r.frac ? ` (${p100(r.maxFrac)}% in its largest face)` : ""}` : "";
  return `${parts.join(" and ")}${share}${r.shape ? `, ${r.shape}` : ""}`;
}

function regionsHtml(mp) {
  const REGION = new THREE.Color(0xd62728);
  state.regions = [regions(mp, 0), regions(mp, 1)];
  const html = [];
  for (const side of [0, 1]) {
    const rs = state.regions[side];
    if (!rs.length) continue;      // (rs.changed is listed below)
    const who = side === 0 ? "A" : "B", other = side === 0 ? "B" : "A";
    const nf = rs.reduce((s, r) => s + r.faces, 0), ne = rs.reduce((s, r) => s + r.edges, 0);
    const frac = rs.reduce((s, r) => s + r.frac, 0);
    const big = rs.filter((r) => r.faces > 0).slice(0, 4);
    const rest = rs.length - big.length;
    const items = big.map((r) => `<li><span class="say region" data-region="${side}:${rs.indexOf(r)}">${esc(regionText(r))}</span></li>`).join("");
    html.push(`<p><b>Without counterpart in ${other}:</b> <span class="say region" data-region="${side}:all">${who}'s ${
      plural(nf, "face", "faces")} and ${plural(ne, "edge", "edges")} (${frac < 0.001 ? "<0.1" : fmt(100 * frac, 2)}% of ${who}'s surface)</span>,
      in ${plural(rs.length, "connected region", "connected regions")}${big.length ? ", the largest:" : "."}</p>${
      big.length ? `<ol class="says">${items}</ol>` : ""}${rest > 0 ? `<p class="other">and ${rest} smaller region${rest === 1 ? "" : "s"}.</p>` : ""}`);
  }
  // each corresponding pair once: A's side, then B's pairs not already seen from A
  const seen = new Set(state.regions[0].changed.map((c) => `${c.i},${c.j}`));
  const ch = [0, 1].flatMap((side) => state.regions[side].changed
    .filter((c) => c.pattern === "surface" && (side === 0 || !seen.has(`${c.j},${c.i}`))).map((c) => ({ side, c })));
  if (ch.length) {
    const items = ch.slice(0, 6).map(({ side, c }) => `<li><span class="say region" data-change="${side}:${state.regions[side].changed.indexOf(c)}">${esc(changeText(c, side))}</span></li>`).join("");
    html.push(`<p><b>Corresponding but changed</b> <span class="other">(paired by the correspondence, but their descriptions agree poorly)</span>:</p><ol class="says">${items}</ol>${
      ch.length > 6 ? `<p class="other">and ${ch.length - 6} more.</p>` : ""}`);
  }
  state.regionColour = REGION;
  return html.join("");
}

function changeColours(key) {
  const [side, k] = key.split(":").map(Number);
  const c = state.regions[side].changed[k];
  const A = new Map(), B = new Map();
  (side === 0 ? A : B).set(sideModel(side).support[c.i][0], state.regionColour);
  (side === 0 ? B : A).set(sideModel(1 - side).support[c.j][0], state.regionColour);
  return [A, B];
}

function regionColours(key) {
  const [side, k] = key.split(":");
  const rs = state.regions[+side], nodes = k === "all" ? rs.flatMap((r) => r.nodes) : rs[+k].nodes;
  const map = new Map(nodes.map((n) => [n, state.regionColour]));
  return +side === 0 ? [map, new Map()] : [new Map(), map];
}

function scaleNote(A, B) {
  const la = A.canon.meta.scale_L, lb = B.canon.meta.scale_L;
  return Math.abs(la - lb) > 0.05 * Math.max(la, lb)
    ? `<span class="other">Sizes are compared relative to each part's scale (A ${fmt(la, 3)} mm, B ${fmt(lb, 3)} mm), so a scaled copy counts as identical. </span>` : "";
}

function renderSummary(mp) {
  const { group: g, a, b } = state;
  const A = sideModel(0), B = sideModel(1);
  const st = standing(g, a, b, mp.sim);
  const total = mp.types.reduce((s, t) => s + t.contrib, 0);
  const thresh = Math.max(0.005, 0.05 * Math.abs(total));
  const order = (t) => { const k = FEATURE_LEVEL.indexOf(t.pattern); return k < 0 ? 99 : k; };
  const tagged = mp.types.map((t, ti) => ({ t, ti }));
  const diffs = tagged.filter(({ t }) => t.contrib <= -thresh && !isShared(t)).sort((x, y) => x.t.contrib - y.t.contrib);
  const minor = tagged.filter(({ t }) => t.contrib < 0 && t.contrib > -thresh && !isShared(t));
  const shared = tagged.filter(({ t }) => isShared(t)).sort((x, y) => order(x.t) - order(y.t) || y.t.a - x.t.a);
  const sharedFeat = shared.filter(({ t }) => order(t) < 99), sharedLow = shared.filter(({ t }) => order(t) === 99);
  const say = (ti, html) => `<span class="say" data-type="${ti}">${html}</span>`;
  let html = `<p class="summary-head"><b>${esc(A.name)}</b> and <b>${esc(B.name)}</b>${st.verdict ? ` are <b>${st.verdict}</b>` : ""}
    (match similarity ${fmt(mp.sim, 3)}${st.text ? `; ${st.text}` : ""}).${st.verdict && st.verdict !== "practically identical"
      ? ` <span class="other">The verdict is relative to this group: it says how B stands among A's alternatives here, not how similar the two are in general.</span>`
      : !st.verdict ? ` <span class="other">No group to compare against, so no verdict: the similarity value alone (0 = identical) cannot be read as similar or different.</span>` : ""}</p>`;
  html += regionsHtml(mp);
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
  const reg = e.target.closest(".region");
  if (reg) { preview(reg.dataset.change ? changeColours(reg.dataset.change) : regionColours(reg.dataset.region)); return; }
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


// ---------------------------------------------------------------- match correspondence (graph drawing)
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


// ---------------------------------------------------------------- the similarity stage of the pipeline

ctx.pipelineTail = (k) => {
  const mp = matchPair();
  return `<details class="stage" data-stage="similarity"><summary><span class="num">${k}</span><span class="title">Similarity</span>
      <span class="ab">${mp ? `match ${fmt(mp.sim, 3)}${(() => { const v = standing(state.group, state.a, state.b, mp.sim).verdict; return v ? `: ${esc(v)}` : ""; })()}` : "–"}</span></summary>
      <p class="hint what">the DeepLog match rule over the pattern instances, and every other method</p>
      <p><a href="#" data-goto="match">correspondence and summary ›</a> &nbsp; <a href="#" data-goto="matrix">distance matrix ›</a></p></details>`;
};
ctx.correspondence = correspondence;
ctx.matchPair = matchPair;
ctx.matchModel = () => state.coll?.match_model;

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
  return `<a href="part.html#part=${encodeURIComponent(m.key)}" target="_blank" title="this part alone, in full: STEP content, pipeline, patterns, graph">part ›</a> · ${s.faces} faces · ${s.edges} edges · ${s.solids} solid${s.solids === 1 ? "" : "s"}` +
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
  clearSticky();
  $("tab-inspect").innerHTML = inspectHint;
  renderSimilarity();
  renderMatch();
  if (logic || activeTab() === "logic") renderLogic();
  renderPatterns();
  renderLabels();
  markGraphDirty();
  renderGraphs();
  renderPipeline();
  renderDesign();
  renderMatrix();
  views.forEach((v) => v.overlay("kept", null));
  renderContent();
  location.hash = new URLSearchParams({ group: `${state.coll.name}/${state.home.name}`, a: g.models[state.a].name, b: g.models[state.b].name,
    ...(state.other ? { bgroup: $("group-b").value } : {}), ...(activeTab() !== "match" ? { tab: activeTab() } : {}) });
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
  ctx.designNote = coll.design_note;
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

const activeTab = () => document.querySelector(".tabs button.active")?.dataset.tab ?? "match";
function activateTab(name) {
  if (!document.querySelector(`.tabs button[data-tab="${name}"]`)) return;
  const h = new URLSearchParams(location.hash.slice(1));
  if (name === "match") h.delete("tab"); else h.set("tab", name);
  window.history.replaceState(null, "", `#${h}`);
  document.querySelectorAll(".tabs button").forEach((x) => x.classList.toggle("active", x.dataset.tab === name));
  document.querySelectorAll(".tab").forEach((t) => t.classList.toggle("hidden", t.id !== "tab-" + name));
  if (!state.group) return;                      // a tab from the link, before the first group
  if (name === "labels") graphShown();
  if (name === "logic") renderLogic();
}

async function main() {
  const data = await (await fetch("data/index.json")).json();
  state.data = data;
  ctx.data = data;
  ctx.activateTab = activateTab;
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
  if (h.get("tab")) activateTab(h.get("tab"));
  await setGroup(h.get("group") ?? "synthetic/representation", h.get("a"), h.get("b"));
  if (h.get("bgroup")) await setOther(h.get("bgroup"), h.get("b"));
}

main().catch((e) => {
  document.body.insertAdjacentHTML("afterbegin",
    `<p class="bad" style="padding:8px 16px">Could not load data/index.json (${esc(e.message)}). Run <code>python -m viewer.build</code> first and serve the viewer folder over HTTP.</p>`);
});

// for the browser console and tests
window.viewer = { graphs, renderGraphs, renderContent, views, state, ctx, kernelBreakdown, inspect, inspectStep, matchPair, renderSummary, showLogic, activateTab };
