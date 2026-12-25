// data/logic/ (relational/explain.py), for one or two models.

import { $, esc, ctx, sides, tag, preview, unpreview } from "./core.js";
import { groupInstances, hoverInstances, pickInstances } from "./patterns.js";

// Logic: rules, proofs, why not.
// data/logic/ (relational/explain.py): sources.json has every pattern's clauses as written in
// relational/patterns.pl, per model the proof of every distinct instance and,
// for every feature pattern it lacks, the deepest failure of the rule.

export let logic = null;
let logicPattern = null;      // {sources, models: {key: proofs and why not}}
const modelKey = (m) => m.key;
async function loadLogic(ms) {
  if (!logic) logic = { sources: await (await fetch("data/logic/sources.json")).json(), models: {} };
  await Promise.all(ms.filter((m) => !(m.key in logic.models)).map(async (m) => {
    const r = await fetch(`data/logic/${m.key}.json`);
    logic.models[m.key] = r.ok ? await r.json() : {};
  }));
}
export const FEATURE_PATTERNS = ["hole", "boss", "hole_end", "fillet", "bevel", "coaxial", "family",
                          "circular_pattern", "linear_pattern", "plane_gap", "shells"];

// face and edge ids in goal text become hoverable
export const linkNodes = (side, text) => esc(text).replace(/\b([fe]\d+)\b/g, `<span class="node" data-side="${side}" data-node="$1">$1</span>`);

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

export async function renderLogic() {
  const el = $("tab-logic");
  const ms = sides().map((sd) => ctx.model(sd));
  if (!logic || ms.some((m) => !(m.key in logic.models))) {
    el.innerHTML = "<p class='hint'>loading…</p>";
    try { await loadLogic(ms); }
    catch (e) { el.innerHTML = `<p class="bad">Could not load data/logic: run <code>python -m viewer.build</code>.</p>`; return; }
    if (sides().some((sd) => ctx.model(sd) !== ms[sd])) return;     // the selection moved on meanwhile
  }
  const count = (m, p) => m.patterns.filter((x) => x[0] === p).length;
  const names = Object.keys(logic.sources.patterns);
  const order = [...FEATURE_PATTERNS, "body", "surface", "adjacency"].filter((p) => names.includes(p));
  const differs = (p) => ms.length > 1 ? count(ms[0], p) !== count(ms[1], p) : count(ms[0], p) > 0;
  if (!logicPattern || !names.includes(logicPattern))
    logicPattern = order.find(differs) ?? order[0];
  const src = logic.sources.patterns[logicPattern];
  el.innerHTML = `
    <p class="hint">The rules of <code>relational/entities.pl</code> and <code>relational/patterns.pl</code> as written (a surface instance: its entities rule and its face_context rule), over the background knowledge of
      <code>relational/primitives.pl</code>, with the proof of every instance and, where a
      model has none of a pattern, why not: the deepest failure of the rule (<code>relational/explain.pl</code>, a
      meta-interpreter). Numbers in goals are in mm and radians, rounded to 4 digits. <b>Hover</b> a face or edge id
      (<span class="node">f7</span>) or an instance to see it on the model.</p>
    <div class="chips">${order.map((p) => `<button class="chip ${p === logicPattern ? "on" : ""} ${differs(p) ? "differs" : ""}" data-logic="${p}">${p} <span class="other">${ms.map((m) => count(m, p)).join("|")}</span></button>`).join("")}</div>
    <h3>Rule</h3>
    ${src.clauses.map((c) => `<pre class="prolog">${prolog(c)}</pre>`).join("")}
    ${defsBlock("Helper predicates", "relational/entities.pl, patterns.pl", src.helpers)}
    ${defsBlock("Background knowledge", "relational/primitives.pl", src.background ?? [])}
    <div class="instances logic-sides${ms.length === 1 ? " one" : ""}">${ms.map((m, sd) => `<div>${tag(sd)} <b>${esc(m.name)}</b>: ${count(m, logicPattern)}
        ${sideLogic(sd, m, logicPattern)}</div>`).join("")}</div>`;
}

function defsBlock(title, file, names) {
  if (!names.length) return "";
  return `<details class="helpers"><summary>${title} (${names.length}, <code>${file}</code>): ${esc(names.join(", "))}</summary>
      ${names.map((h) => logic.sources.defs[h] ? `<pre class="prolog">${prolog(logic.sources.defs[h])}</pre>` : "").join("")}</details>`;
}

export function showLogic(pattern) {
  logicPattern = pattern;
  ctx.activateTab("logic");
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
  const sets = sides().map(() => new Set());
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
