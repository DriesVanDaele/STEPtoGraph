// Relational patterns: the instances relational/patterns.pl derives from each
// model's canonical facts; with two models, the pattern kernel's breakdown.

import { $, esc, fmt, ctx, sides, preview, unpreview, stick } from "./core.js";


export function fmtArg(x) {
  const n = Number(x);
  if (x === "" || Number.isNaN(n)) return x;
  return Number.isInteger(n) && !x.includes(".") ? x : Number(n.toPrecision(3)).toString();
}
export const fmtInst = (inst) => `${inst[0]}(${inst.slice(1).map(fmtArg).join(", ")})`;

// Pattern kernel variants, as relational/kernel.py weigh(): the breakdown below
// reproduces the selected variant's cosine similarity exactly.
export const KERNELS = {
  "rel": { log: false, block: false },
  "rel-log": { log: true, block: false },
  "rel-block": { log: false, block: true },
  "rel-log-block": { log: true, block: true },
};

export function kernelBreakdown(A, B, kernel) {
  const { log, block } = KERNELS[kernel];
  const vocab = ctx.data.feature_vocab, w = ctx.data.pattern_weights ?? {};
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
export function groupInstances(m, idxs) {
  const map = new Map();
  for (const i of idxs) {
    const t = fmtInst(m.patterns[i]);
    (map.get(t) ?? map.set(t, []).get(t)).push(i);
  }
  return [...map].map(([text, is]) => ({ text, is }));
}

export function supportText(m, i, omit) {
  const s = m.support[i].filter((n) => n !== omit);
  return s.length > 6 ? `${s.slice(0, 6).join(", ")}, … (${s.length} nodes)` : s.join(", ");
}

export function instItems(side, m, groups, omit) {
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

export function renderPatterns() {
  if (ctx.n === 1) return renderPatternsOne(ctx.model(0));
  const A = ctx.model(0), B = ctx.model(1);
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
    <p class="hint">Pattern instances derived by <code>relational/vocabulary.pl</code> (the faces and edges of <code>entities.pl</code> with the hand-written <code>patterns.pl</code>) from each model's canonical facts.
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

export const instSupport = (side, is) => {
  const m = ctx.model(side), s = new Set();
  for (const i of String(is).split(",")) m.support[+i].forEach((n) => s.add(n));
  return s;
};
export const patternSupport = (side, name) => {
  const m = ctx.model(side), s = new Set();
  m.patterns.forEach((inst, i) => { if (inst[0] === name) m.support[i].forEach((n) => s.add(n)); });
  return s;
};

export function hoverInstances(e, root) {
  const el = e.target.closest(".inst");
  if (el) {
    const side = +el.dataset.side, sets = [null, null];
    sets[side] = instSupport(side, el.dataset.is);
    if (ctx.n > 1) sets[1 - side] = new Set();
    preview(sets);
    return true;
  }
  return false;
}
export function pickInstances(e) {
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
    preview(sides().map((sd) => patternSupport(sd, name)));
  }
});
$("tab-patterns").addEventListener("mouseleave", unpreview);
$("tab-patterns").addEventListener("mouseout", (e) => {
  if (!e.relatedTarget?.closest?.(".inst, details[data-pattern] > summary")) unpreview();
});
$("tab-patterns").addEventListener("click", pickInstances);
$("tab-patterns").addEventListener("change", (e) => { if (e.target.id === "rel-kernel") renderPatterns(); });

// one model: per pattern its instances, identical ones collapsed
function renderPatternsOne(m) {
  const byPattern = new Map();
  m.patterns.forEach((inst, i) => (byPattern.get(inst[0]) ?? byPattern.set(inst[0], []).get(inst[0])).push(i));
  const rows = [...byPattern.entries()].sort((x, y) => y[1].length - x[1].length).map(([p, is]) => `
    <details data-pattern="${esc(p)}"><summary><span><code>${esc(p)}</code></span><span class="num">${is.length}</span>
      <span><a class="logic-link" href="#" data-logic="${esc(p)}">rule, proofs ›</a></span></summary>
      <div class="instances one"><div><ul>${instItems(0, m, groupInstances(m, is))}</ul></div></div></details>`).join("");
  $("tab-patterns").innerHTML = `
    <p class="hint">Pattern instances derived by <code>relational/vocabulary.pl</code> (<code>entities.pl</code> + <code>patterns.pl</code>) from the canonical facts: what the
      similarity measures compare. Values are relative to the scale L = ${fmt(m.canon.meta.scale_L)} mm (values rounded
      to 3 digits); identical instances are collapsed (×n). <b>Hover</b> a pattern or an instance to see its faces on the
      model; <b>click</b> an instance to keep it highlighted.</p>
    <div class="pattern-head one"><span>pattern</span><span class="num">instances</span><span></span></div>
    ${rows || "<p class='hint'>no patterns</p>"}`;
}
