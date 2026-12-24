// Pattern pool page: the patterns the rule miners found (data/pool.json, made by
// python -m viewer.build_pool), filterable by source, family, kind and text.
// Per pattern a strip of the families: for a Warmr query the share of the
// family's parts in which it holds, for a Claudien clause its status there.

const $ = (id) => document.getElementById(id);
const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]));
const PAGE = 200;
const state = { data: null, shown: PAGE, open: new Set() };

const KIND = { query: "query", atom: "rule", or: "disjunction", eq: "equality", constraint: "constraint" };

function strip(p, fams, size) {
  return `<span class="fstrip">${p.fam.map((v, i) => {
    let cls, tip;
    if (p.source === "warmr") {
      const a = v / size;
      cls = v === 0 ? "w0" : "";
      tip = `${fams[i]}: holds in ${v} of ${size} parts`;
      return `<i class="${cls}" style="${v ? `background:rgba(63,123,214,${0.15 + 0.85 * a})` : ""}" title="${esc(tip)}"></i>`;
    }
    cls = { 2: "c2", 1: "c1", "-1": "cv", 0: "c0" }[v];
    tip = `${fams[i]}: ${{ 2: "holds in every part", 1: "holds where the body occurs", "-1": "violated", 0: "body never occurs" }[v]}`;
    return `<i class="${cls}" title="${esc(tip)}"></i>`;
  }).join("")}</span>`;
}

function score(p) {
  if (p.source === "warmr")
    return `${p.mdl.toFixed(0)} bits · IG ${p.ig.toFixed(2)} · ${p.frequency} parts · ${p.queries} quer${p.queries === 1 ? "y" : "ies"}`;
  return p.general ? `general · body in ${p.occurs_in} families`
    : `violated in ${p.violated_in} of the ${p.occurs_in} families with the body`;
}

function score_value(p) {
  return p.source === "warmr" ? p.mdl : (p.general ? 0 : p.violated_in / Math.max(1, p.occurs_in));
}

function details(p) {
  if (p.source === "warmr") {
    const g = p.generators.map((t) => `<li><code>${esc(t)}</code></li>`).join("");
    const c = p.closed.map((t) => `<li><code>${esc(t)}</code></li>`).join("");
    return `<div class="pdetail">
      <p>${p.queries} reduced queries hold in exactly these ${p.frequency} parts; shown: the one with the shortest code
        (${p.bits.toFixed(1)} bits).${p.mdl_set ? ` Pattern ${p.mdl_set} of the greedy MDL set.` : ""}
        ${p.best_for ? ` Best one-vs-rest rule for ${p.best_for.map(esc).join(", ")}.` : ""}</p>
      <p><b>Generators</b> (most general queries of the class)</p><ul>${g}</ul>
      <p><b>Closed queries</b> (most specific; first ${p.closed.length})</p><ul>${c}</ul></div>`;
  }
  return `<div class="pdetail"><p>Found in: ${p.found_in.map(esc).join(", ")}.
    ${p.distinctive_for.length ? `Distinctive for: ${p.distinctive_for.map(esc).join(", ")}.` : ""}
    Body of ${p.body_literals} literals.</p></div>`;
}

function filtered() {
  const d = state.data, src = $("source").value, preset = $("preset").value, fam = $("family").value;
  const kind = $("kind").value, q = $("search").value.trim().toLowerCase();
  const fi = d.families.indexOf(fam);
  let ps = d.patterns.filter((p) => {
    if (src !== "all" && p.source !== src) return false;
    if (preset === "mdlset" && !p.mdl_set) return false;
    if (preset === "best" && !p.best_for) return false;
    if (preset === "general" && !(p.source === "claudien" && p.general)) return false;
    if (preset === "distinctive" && !(p.source === "claudien" && !p.general)) return false;
    if (kind && p.kind !== kind) return false;
    if (q && !p.text.toLowerCase().includes(q)) return false;
    if (fi >= 0) {
      if (p.source === "warmr") {
        if (p.best_for) return p.best_for.some((b) => b === fam || b === `not ${fam}`) || p.fam[fi] === d.family_size;
        return p.fam[fi] === d.family_size;
      }
      return p.general || p.distinctive_for.includes(fam);
    }
    return true;
  });
  const sort = $("sort").value;
  const key = {
    score: (p) => p.mdl_set ? -1e9 + p.mdl_set : -score_value(p),
    short: (p) => p.text.length,
    freq: (p) => -(p.source === "warmr" ? p.frequency : p.fam.filter((v) => v > 0).length * d.family_size),
  }[sort];
  return ps.map((p) => [key(p), p]).sort((a, b) => a[0] - b[0]).map((x) => x[1]);
}

function render() {
  const d = state.data, ps = filtered();
  $("pool-count").innerHTML = `<b>${ps.length}</b> of ${d.patterns.length} patterns`;
  const head = `<div class="prow phead"><span class="ptext">pattern</span><span class="fstrip">${d.families.map((f) =>
    `<i title="${esc(f)}"><b>${esc(f)}</b></i>`).join("")}</span><span class="pscore">score</span></div>`;
  $("pool-table").innerHTML = head + ps.slice(0, state.shown).map((p) => `
    <div class="prow${state.open.has(p.id) ? " open" : ""}" data-id="${p.id}">
      <span class="ptext"><span class="ptag ${p.source}">${p.source === "warmr" ? "W" : "C"}</span>
        <span class="pkind">${KIND[p.kind] ?? p.kind}${p.mdl_set ? ` · MDL set #${p.mdl_set}` : ""}${p.best_for ? ` · best for ${esc(p.best_for.join(", "))}` : ""}</span>
        <code>${esc(p.text)}</code></span>
      ${strip(p, d.families, d.family_size)}
      <span class="pscore">${score(p)}</span>
      ${state.open.has(p.id) ? details(p) : ""}
    </div>`).join("");
  $("pool-more").classList.toggle("hidden", ps.length <= state.shown);
  $("pool-more").textContent = `show ${Math.min(PAGE, ps.length - state.shown)} more`;
}

async function main() {
  const d = state.data = await (await fetch("data/pool.json")).json();
  $("family").innerHTML += d.families.map((f) => `<option>${esc(f)}</option>`).join("");
  const kinds = [...new Set(d.patterns.map((p) => p.kind))];
  $("kind").innerHTML += kinds.map((k) => `<option value="${esc(k)}">${esc(KIND[k] ?? k)}</option>`).join("");
  $("pool-note").innerHTML = Object.values(d.sources).map((s) =>
    `<b>${esc(s.title)}</b> (<code>${esc(s.run)}</code>): ${esc(s.note)}.`).join("<br>") +
    `<br>Family strip: Warmr, the share of the family's ${d.family_size} parts where the query holds (darker = more);
     Claudien, <i class="c2 legend"></i> holds in every part, <i class="c1 legend"></i> holds where the body occurs,
     <i class="cv legend"></i> violated, <i class="c0 legend"></i> body never occurs. Click a pattern for details.`;
  for (const id of ["source", "preset", "family", "kind", "sort"]) $(id).onchange = () => { state.shown = PAGE; render(); };
  $("search").oninput = () => { state.shown = PAGE; render(); };
  $("pool-more").onclick = () => { state.shown += PAGE; render(); };
  $("pool-table").onclick = (e) => {
    const row = e.target.closest(".prow[data-id]");
    if (!row) return;
    const id = row.dataset.id;
    state.open.has(id) ? state.open.delete(id) : state.open.add(id);
    render();
  };
  const h = new URLSearchParams(location.hash.slice(1));
  for (const k of ["source", "preset", "family"]) if (h.get(k)) $(k).value = h.get(k);
  render();
}

main().catch((e) => {
  document.body.insertAdjacentHTML("afterbegin",
    `<p class="bad" style="padding:8px 16px">Could not load data/pool.json (${esc(e.message)}). Run <code>python -m viewer.build_pool</code>.</p>`);
});
