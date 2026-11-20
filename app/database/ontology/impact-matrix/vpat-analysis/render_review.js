/**
 * Render ACR reviews as HTML tables an analyst can read.
 *
 * Reads each <acr>.review.json from apply_rules.js and the <acr>.extraction.json beside it, and
 * writes <acr>.review.html: the status, the expectations, the report checks, the qualifications,
 * the leads, the flags and every extracted row. With --index it also writes one page comparing
 * every review given. The pages open from disk and load nothing from the network.
 *
 *   node render_review.js <acr>.review.json [...] [--index review-index.html]
 *
 * Results are spelled out in words as well as coloured, so the tables read the same without
 * colour. Prose follows ../../writing-style.md.
 */
const fs = require('fs');
const path = require('path');
const M = require('../review-matrix.js');

const esc = (s) => String(s ?? '').replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const RESULT = {
  met: ['Met', 'ok'], unmet: ['Not met', 'bad'], unknown: ['Unknown', 'warn'],
  pass: ['Passes', 'ok'], fail: ['Fails', 'bad'], analyst: ['Analyst decides', 'warn'], closed: ['Does not count', 'muted'],
};
const badge = (r) => { const [word, cls] = RESULT[r] || [r, 'muted']; return `<span class="badge ${cls}">${esc(word)}</span>`; };
const quote = (e) => `<blockquote>${esc(e.quote)}${e.page ? ` <span class="cite">page ${esc(e.page)}${e.criterion ? `, ${esc(e.criterion)}` : ''}</span>` : (e.criterion ? ` <span class="cite">${esc(e.criterion)}</span>` : '')}</blockquote>`;
const quotes = (ev, n = 6) => (ev || []).slice(0, n).map(quote).join('') + ((ev || []).length > n ? `<p class="more">${ev.length - n} more in the review record</p>` : '');
const LEVEL_TEXT = {
  'E1-': 'Report defect not accepted',
  E1: 'Clean, spot check next',
  'E1+': 'Clean, taken at face value',
};

const CSS = `
:root { --bg:#ffffff; --fg:#1b1b1b; --muted:#555; --line:#c9c9c9; --head:#eef1f6; --ok:#1e6b34; --okbg:#e3f3e7;
  --bad:#9b1c1c; --badbg:#fbe4e4; --warn:#7a4b00; --warnbg:#fdf0d5; --link:#1a4f9c; }
@media (prefers-color-scheme: dark) { :root { --bg:#16181c; --fg:#e8e8e8; --muted:#b0b0b0; --line:#3d424a; --head:#232830;
  --ok:#8fd9a2; --okbg:#173322; --bad:#ffaaaa; --badbg:#3d1a1a; --warn:#f5cf85; --warnbg:#3a2c10; --link:#9cc3ff; } }
* { box-sizing: border-box; }
body { margin:0; padding:24px 16px 48px; background:var(--bg); color:var(--fg); font:15px/1.45 system-ui, "Segoe UI", Arial, sans-serif; }
main { max-width: 1280px; margin: 0 auto; }
h1 { font-size: 1.5rem; margin: 0 0 4px; } h2 { font-size: 1.15rem; margin: 32px 0 8px; }
a { color: var(--link); }
p.lede { color: var(--muted); margin: 0 0 16px; }
.status { border:2px solid var(--line); border-radius:6px; padding:12px 16px; margin:16px 0; }
.status.held { border-color: var(--bad); background: var(--badbg); } .status.graded { border-color: var(--ok); background: var(--okbg); }
.status strong { font-size: 1.05rem; }
.scroll { overflow-x: auto; }
table { border-collapse: collapse; width: 100%; margin: 4px 0 8px; }
caption { text-align: left; font-weight: 600; padding: 4px 0; color: var(--muted); }
th, td { border: 1px solid var(--line); padding: 6px 8px; text-align: left; vertical-align: top; }
thead th { background: var(--head); position: sticky; top: 0; }
th[scope=row] { font-weight: 600; background: var(--head); width: 16rem; }
td.num { text-align: right; white-space: nowrap; }
.badge { display:inline-block; padding:1px 8px; border-radius:10px; font-weight:600; font-size:.85rem; white-space:nowrap; }
.badge.ok { color:var(--ok); background:var(--okbg); } .badge.bad { color:var(--bad); background:var(--badbg); }
.badge.warn { color:var(--warn); background:var(--warnbg); } .badge.muted { color:var(--muted); background:var(--head); }
blockquote { margin: 6px 0 0; padding: 4px 10px; border-left: 3px solid var(--line); color: var(--fg); font-size: .92rem; }
.cite, .more { color: var(--muted); font-size: .85rem; } .more { margin: 4px 0 0; }
.filter { display:flex; flex-wrap:wrap; gap:12px; align-items:center; margin: 8px 0; }
.filter label { display:flex; gap:6px; align-items:center; }
input, select { font: inherit; padding: 4px 6px; border:1px solid var(--line); background:var(--bg); color:var(--fg); border-radius:4px; }
tr.admission td { background: var(--warnbg); }
ul, ol { margin: 4px 0; padding-left: 20px; }
.src { margin: 0 0 8px; } h3 { font-size: 1rem; margin: 16px 0 4px; }
.tablist { display:flex; flex-wrap:wrap; gap:4px; border-bottom:2px solid var(--line); margin: 16px 0 0; }
.tablist [role=tab] { font: inherit; font-weight:600; padding:8px 14px; border:1px solid var(--line); border-bottom:none;
  border-radius:6px 6px 0 0; background:var(--head); color:var(--fg); cursor:pointer; margin-bottom:-2px; }
.tablist [role=tab][aria-selected=true] { background:var(--bg); border-color:var(--fg); border-bottom:2px solid var(--bg); box-shadow: inset 0 3px 0 var(--link); }
.tablist [role=tab]:focus-visible, .panel:focus-visible { outline:3px solid var(--link); outline-offset:2px; }
.tablist .count { font-weight:400; color:var(--muted); font-size:.85rem; }
.panel { padding: 8px 0 0; }
.panel > h2 { margin-top: 8px; }
`;

// Alpine.js drives the tabs. A pinned copy sits in vendor/, so a page opened from disk loads
// nothing from the network. Without it the page still reads: every panel stays visible.
const ALPINE = path.join(__dirname, 'vendor', 'alpinejs-3.14.9.min.js');

const page = (title, body, script = '', alpineSrc = null) => `<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${esc(title)}</title>
<style>${CSS}</style>
${script ? `<script>${script}</script>` : ''}
${alpineSrc ? `<script defer src="${esc(alpineSrc)}"></script>` : ''}
</head>
<body>
<main>
${body}
</main>
</body>
</html>
`;

/**
 * The review as tabs, by the WAI-ARIA tabs pattern: a tablist of buttons, one panel each, the
 * selected tab alone in the tab order, arrow keys, Home and End to move, activation on move.
 * The open tab is kept in the URL hash, so a link or a reload opens it again.
 */
function tabs(sections) {
  const ids = sections.map((s) => s.id);
  return `<div x-data='tabs(${JSON.stringify(ids)})'>
<div class="tablist" role="tablist" aria-label="Review sections" @keydown.right.prevent="move(1)" @keydown.left.prevent="move(-1)" @keydown.home.prevent="go(0)" @keydown.end.prevent="go(ids.length - 1)">
${sections.map((s, i) => `<button type="button" role="tab" id="tab-${s.id}" aria-controls="panel-${s.id}" :aria-selected="String(active === '${s.id}')" :tabindex="active === '${s.id}' ? 0 : -1" @click="select('${s.id}')"${i ? ' tabindex="-1"' : ''}>${esc(s.label)}${s.count != null ? ` <span class="count">${esc(s.count)}</span>` : ''}</button>`).join('\n')}
</div>
${sections.map((s) => `<section class="panel" role="tabpanel" id="panel-${s.id}" aria-labelledby="tab-${s.id}" tabindex="0" x-show="active === '${s.id}'">
<h2>${esc(s.label)}</h2>
${s.html}
</section>`).join('\n')}
</div>`;
}

const TABS_SCRIPT = `
document.addEventListener('alpine:init', () => {
  Alpine.data('tabs', (ids) => ({
    ids,
    active: ids.includes(location.hash.slice(1)) ? location.hash.slice(1) : ids[0],
    select(id) { this.active = id; history.replaceState(null, '', '#' + id); },
    go(i) { this.select(this.ids[i]); this.$nextTick(() => document.getElementById('tab-' + this.ids[i]).focus()); },
    move(step) { this.go((this.ids.indexOf(this.active) + step + this.ids.length) % this.ids.length); },
  }));
});
`;

function factsTable(a, ex) {
  const r = ex.report;
  const src = a.source || {};
  const facts = [
    ['Product', `${r.product_name || 'not named'}${r.product_version ? ` (${r.product_version})` : ''}`],
    ['Edition and template', `${r.edition} edition, VPAT ${r.template_version || 'version not named'}`],
    ['Standards reported', (r.standards_reported || []).join(', ') || 'none named'],
    ['Report date / evaluation date', `${r.report_date || 'none'} / ${r.evaluation_date || 'none'}`],
    ['Author', `${[r.author_name, r.author_organization].filter(Boolean).join(', ') || 'not named'} (${r.author_relationship})`],
    ['Assistive technology / browsers', `${(r.assistive_technologies || []).join(', ') || 'none named'} / ${(r.browsers || []).join(', ') || 'none named'}`],
    ['Interfaces covered', (r.interfaces_covered || []).join('; ') || 'none named'],
    ['Rows extracted', `${ex.rows.length}${src.dropped ? `; ${src.dropped.pointer.length} pointer rows and ${src.dropped.en_301_549} EN 301 549 rows left out` : ''}`],
    ['Extraction', `${src.mode || 'unknown mode'}, ${(src.calls || []).length} calls, about $${(src.cost_usd ?? 0).toFixed(3)}`],
    ['Rubric run', `Matrix version ${a.matrixVersion}, ${a.today}, kind of technology: ${a.kind || 'not given'}`],
  ];
  return `<table><caption>Report facts</caption><tbody>${facts.map(([k, v]) => `<tr><th scope="row">${esc(k)}</th><td>${esc(v)}</td></tr>`).join('')}</tbody></table>`;
}

function statusBox(a) {
  if (a.status === 'held') {
    const blocking = a.expectations.items.filter((e) => a.expectations.blocking.includes(e.id));
    return `<div class="status held" role="status"><strong>Rating held.</strong> ${blocking.length === 1 ? 'One blocking expectation is' : `${blocking.length} blocking expectations are`} not met. Provisional level ${esc(a.level.level)}.<ul>${blocking.map((e) => `<li><strong>${esc(e.text)}.</strong> ${esc(e.why)}</li>`).join('')}</ul></div>`;
  }
  return `<div class="status graded" role="status"><strong>Evidence ${esc(a.level.level)}.</strong> ${esc(LEVEL_TEXT[a.level.level] || '')}. ${a.record.defects.length} report ${a.record.defects.length === 1 ? 'defect' : 'defects'}. ${a.leads.length} ${a.leads.length === 1 ? 'lead' : 'leads'}.</div>`;
}

function expectationsTable(a) {
  if (!a.expectations) return '<p>No expectations record.</p>';
  return `<div class="scroll"><table><caption>Expectations</caption>
<thead><tr><th scope="col">Expectation</th><th scope="col">Effect</th><th scope="col">Result</th><th scope="col">Basis</th></tr></thead><tbody>
${a.expectations.items.map((e) => `<tr><td>${esc(e.text)}</td><td>${e.effect === 'blocks' ? 'Blocks rating' : 'Flag'}</td><td>${badge(e.result)}</td><td>${esc(e.why)}${quotes(e.evidence, 4)}</td></tr>`).join('\n')}
</tbody></table></div>`;
}

function checksTable(a) {
  const rows = M.ACR_CHECKS.map((c) => {
    const r = a.checks[c.id];
    return `<tr><td>${esc(c.scope === 'document' ? 'Document' : 'Remarks')}</td><td>${esc(c.text)}</td><td>${badge(r.result)}</td><td>${esc(r.why)}${quotes(r.evidence)}</td></tr>`;
  });
  return `<div class="scroll"><table><caption>Report checks</caption>
<thead><tr><th scope="col">Scope</th><th scope="col">Check</th><th scope="col">Result</th><th scope="col">Basis</th></tr></thead><tbody>
${rows.join('\n')}</tbody></table></div>`;
}

function qualificationsTable(a) {
  const q = a.qualifications;
  const rows = [['Age', q.age.value, q.age.why, []], ['Author', q.author.value, q.author.why, q.author.evidence], ['Remarks', q.remarks.value, q.remarks.why, []]];
  return `<table><caption>Qualifications for face value</caption>
<thead><tr><th scope="col">Qualification</th><th scope="col">Value</th><th scope="col">Basis</th></tr></thead><tbody>
${rows.map(([k, v, why, ev]) => `<tr><td>${esc(k)}</td><td>${esc(v)}</td><td>${esc(why)}${quotes(ev, 2)}</td></tr>`).join('\n')}</tbody></table>`;
}

function leadsTable(a, c) {
  if (!a.leads.length) return '<p>No admitted failures.</p>';
  return `<div class="scroll"><table><caption>Admitted failures</caption>
<thead><tr><th scope="col">Criterion</th><th scope="col">Rating</th><th scope="col">Remark</th><th scope="col">Remark type</th><th scope="col">Features named</th><th scope="col">Groups suggested</th><th scope="col">Placeable</th></tr></thead><tbody>
${a.leads.map((l) => `<tr><td>${esc(l.criterion)} ${esc(l.name)} <span class="cite">${esc(l.level)}, page ${esc(l.page)}</span></td><td>${esc(l.conformance)}</td><td>${esc(l.remarks)}</td><td>${esc(l.remarkType)}</td><td>${esc((l.features || []).join('; '))}</td><td>${esc((l.suggestedGroups || []).map((g) => M.WHO?.[g] || g).join('; '))}</td><td>${l.placeable ? 'Yes' : 'No feature named'}</td></tr>`).join('\n')}
</tbody></table></div>`;
}

// ---- the optional product context from product_context.py
function sourceBadge(src) {
  if (!src.url_returned) return '<span class="badge bad">URL not in search results</span>';
  if (src.quote_found === true) return '<span class="badge ok">Quote checked</span>';
  if (src.quote_found === false) return '<span class="badge bad">Quote not on page</span>';
  return '<span class="badge warn">Quote unchecked</span>';
}
const sourcesCell = (sources) => (sources || []).map((src) => `<div class="src"><a href="${esc(src.url)}">${esc(src.title || src.url)}</a> ${sourceBadge(src)}<blockquote>${esc(src.quote)}</blockquote></div>`).join('') || '<span class="cite">no source</span>';

function contextSection(c) {
  if (!c) return '<p>No product research.</p>';
  const s = c._source;
  const v = s.verification;
  const checked = v.sources - v.quote_unchecked - v.quote_not_found;
  return `<p class="lede">Vendor pages on ${esc(s.domains.join(', '))}, ${esc(s.retrieved)}. ${s.searches} searches, ${s.pages_fetched.length} pages fetched, $${s.cost_usd.toFixed(3)}. Of ${v.sources} quotes, ${checked} checked, ${v.quote_unchecked} unchecked, ${v.quote_not_found} not on the page, ${v.url_not_returned} with a URL outside the search results.</p>
<table><caption>Purpose</caption><tbody>
<tr><th scope="row">Product</th><td>${esc(c.product.name)}, ${esc(c.product.vendor)}</td></tr>
<tr><th scope="row">Purpose</th><td>${esc(c.product.purpose)}${sourcesCell(c.product.sources)}</td></tr>
</tbody></table>
<div class="scroll"><table><caption>Users</caption><thead><tr><th scope="col">Role</th><th scope="col">Who</th><th scope="col">Sources</th></tr></thead><tbody>
${c.users.map((u) => `<tr><td>${esc(u.role)}</td><td>${esc(u.who)}</td><td>${sourcesCell(u.sources)}</td></tr>`).join('\n')}</tbody></table></div>
<div class="scroll"><table><caption>Candidate essential functions</caption><thead><tr><th scope="col">Function</th><th scope="col">Role</th><th scope="col">Workflow</th><th scope="col">Why it is essential</th><th scope="col">Sources</th></tr></thead><tbody>
${c.candidate_essential_functions.map((f) => `<tr><td>${esc(f.function)}</td><td>${esc(f.role)}</td><td>${esc(f.workflow)}</td><td>${esc(f.why_essential)}</td><td>${sourcesCell(f.sources)}</td></tr>`).join('\n')}</tbody></table></div>
<div class="scroll"><table><caption>Workflows</caption><thead><tr><th scope="col">Workflow</th><th scope="col">Roles</th><th scope="col">Purpose and steps</th><th scope="col">Sources</th></tr></thead><tbody>
${c.workflows.map((w) => `<tr><td>${esc(w.name)}</td><td>${esc(w.roles.join(', '))}</td><td>${esc(w.purpose)}<ol>${w.steps.map((x) => `<li>${esc(x)}</li>`).join('')}</ol></td><td>${sourcesCell(w.sources)}</td></tr>`).join('\n')}</tbody></table></div>
<div class="scroll"><table><caption>Features named in admissions</caption><thead><tr><th scope="col">Feature in the ACR</th><th scope="col">Found</th><th scope="col">What it is</th><th scope="col">Workflow</th><th scope="col">Used by</th><th scope="col">Sources</th></tr></thead><tbody>
${c.features.map((f) => `<tr><td>${esc(f.name_in_acr)}</td><td>${f.found ? 'Yes' : '<span class="badge warn">Not found</span>'}</td><td>${esc(f.what_it_is)}</td><td>${esc(f.workflow || 'none')}</td><td>${esc(f.used_by.join(', '))}</td><td>${sourcesCell(f.sources)}</td></tr>`).join('\n')}</tbody></table></div>
${c.scope_notes.length ? `<h3>Scope notes</h3><ul>${c.scope_notes.map((x) => `<li>${esc(x)}</li>`).join('')}</ul>` : ''}`;
}

function listSection(title, items) {
  return items.length ? `<h3>${esc(title)}</h3><ul>${items.map((x) => `<li>${esc(x)}</li>`).join('')}</ul>` : '';
}

function rowsTable(ex) {
  const tables = [...new Set(ex.rows.map((r) => r.table))];
  const ratings = [...new Set(ex.rows.map((r) => r.conformance))];
  const types = [...new Set(ex.rows.map((r) => r.remark_type))];
  const opt = (xs) => xs.map((x) => `<option>${esc(x)}</option>`).join('');
  const flags = (r) => [r.hedged ? 'hedged' : null, r.contradicts_rating ? 'contradicts rating' : null].filter(Boolean).join(', ');
  return `<div class="filter" role="group" aria-label="Filter the rows">
<label>Table <select id="f-table"><option value="">All</option>${opt(tables)}</select></label>
<label>Rating <select id="f-rating"><option value="">All</option>${opt(ratings)}</select></label>
<label>Remark type <select id="f-type"><option value="">All</option>${opt(types)}</select></label>
<label><input type="checkbox" id="f-flagged"> Flagged only</label>
<label>Search <input type="search" id="f-text" placeholder="criterion or remark"></label>
<span id="f-count" class="cite" aria-live="polite"></span>
</div>
<div class="scroll"><table id="rows"><caption>Extracted rows</caption>
<thead><tr><th scope="col">Page</th><th scope="col">Table</th><th scope="col">Criterion</th><th scope="col">Level</th><th scope="col">Rating</th><th scope="col">Remark</th><th scope="col">Remark type</th><th scope="col">Flags</th></tr></thead><tbody>
${ex.rows.map((r) => `<tr class="${['Partially Supports', 'Does Not Support'].includes(r.conformance) ? 'admission' : ''}" data-table="${esc(r.table)}" data-rating="${esc(r.conformance)}" data-type="${esc(r.remark_type)}" data-flagged="${r.hedged || r.contradicts_rating ? 1 : 0}">
<td class="num">${esc(r.page)}</td><td>${esc(r.table)}</td><td>${esc(r.criterion)} ${esc(r.name)}</td><td>${esc(r.level)}</td>
<td>${esc(r.conformance)}${r.conformance_raw && r.conformance_raw.trim() !== r.conformance ? `<br><span class="cite">printed: ${esc(r.conformance_raw)}</span>` : ''}</td>
<td>${esc(r.remarks)}</td><td>${esc(r.remark_type)}</td><td>${esc(flags(r))}</td></tr>`).join('\n')}
</tbody></table></div>`;
}

const ROW_FILTER = `
const $ = (id) => document.getElementById(id);
function apply() {
  const t = $('f-table').value, r = $('f-rating').value, ty = $('f-type').value, fl = $('f-flagged').checked, q = $('f-text').value.toLowerCase();
  let shown = 0;
  for (const tr of document.querySelectorAll('#rows tbody tr')) {
    const ok = (!t || tr.dataset.table === t) && (!r || tr.dataset.rating === r) && (!ty || tr.dataset.type === ty)
      && (!fl || tr.dataset.flagged === '1') && (!q || tr.textContent.toLowerCase().includes(q));
    tr.hidden = !ok; if (ok) shown++;
  }
  $('f-count').textContent = shown + ' rows shown';
}
for (const id of ['f-table', 'f-rating', 'f-type', 'f-flagged', 'f-text']) $(id).addEventListener('input', apply);
apply();
`;

// ---- the drafted severity from draft_severity.py, laid out as the review form's WCAG failures rows
const ROLE_NAME = { public: 'members of the public' };
const groupName = (g) => g.replace(/_/g, ' ');
const SEV_TEXT = { S3: 'S3 critical', S2: 'S2 major', 'S?': 'S? unknown', S0: 'S0 none found' };
const sevBadge = (v) => `<span class="badge ${v === 'S3' ? 'bad' : v === 'S2' ? 'warn' : v === 'S0' ? 'ok' : 'muted'}">${SEV_TEXT[v] || esc(v)}</span>`;
const PLACEMENT = { not_essential: 'Not essential', unplaceable: 'Unplaceable', restates: 'Restates another', missing: 'Missing from draft' };

function findingsTable(rows, caption, why) {
  return `<div class="scroll"><table><caption>${caption}</caption><thead><tr><th scope="col">#</th><th scope="col">Role</th><th scope="col">Disability group</th><th scope="col">Essential function</th><th scope="col">Severity</th><th scope="col">Criterion</th><th scope="col">Barrier in the ACR</th><th scope="col">${why}</th></tr></thead><tbody>
${rows.map((r, i) => `<tr><td class="num">${i + 1}</td><td>${esc(ROLE_NAME[r.role] ?? r.role)}</td><td>${esc(groupName(r.group))}</td><td>${esc(r.essentialFunction)}</td><td>${sevBadge(r.severity)}</td><td>${esc(r.criterion)} ${esc(r.criterionName)} <span class="cite">${esc(r.barrierId)}${r.admittedIn === 'supports_row' ? ', Supports row' : ''}</span></td><td>${esc(r.barrier)}</td><td>${esc(r.reason)}</td></tr>`).join('\n')}</tbody></table></div>`;
}

// The matrix's own functions: stacked S2 accumulation holds at any exposure, spread only at high.
function severityStats(sv) {
  const review = { findings: sv.findings };
  const acc = M.accumulation(review, 'high');
  const accLow = M.accumulation(review, 'medium');
  const br = M.breadth(review, accLow.stacked);
  const worst = M.worstSeverity({ findings: sv.findings, evidence: 'E1' });
  // As the matrix reads it: S? rows wait for the analyst and do not set the severity.
  const draftSev = accLow.escalated ? 'S3' : worst;
  return { acc, accLow, br, worst, draftSev };
}

function severitySection(sv, a) {
  if (!sv) return '<p>No severity draft.</p>';
  const { acc, accLow, br, worst, draftSev } = severityStats(sv);
  const order = { S3: 0, S2: 1 };
  const rows = [...sv.findings].sort((x, y) => order[x.severity] - order[y.severity] || x.essentialFunction.localeCompare(y.essentialFunction));
  const count = (v) => sv.findings.filter((r) => r.severity === v).length;
  const off = sv.barriers.filter((b) => b.placement !== 'essential');
  const offCount = (k) => off.filter((b) => b.placement === k).length;
  // S0 is the matrix's reading when no row is rated S2 or S3; it says whether the vendor admitted anything.
  const headline = draftSev === 'S3' ? `S3 critical${accLow.escalated && worst !== 'S3' ? ', by S2 accumulation' : ''}`
    : draftSev === 'S2' ? 'S2 major'
    : sv.barriers.some((b) => b.admittedIn !== 'supports_row') ? 'S0, no admitted failure rated S2 or S3 yet' : 'S0 as reported';
  const pairs = (n) => `${n} function and group ${n === 1 ? 'pair' : 'pairs'}`;
  const stacked = accLow.stacked.length
    ? `<p>S2 barriers stack to S3 on ${pairs(accLow.stacked.length)}.</p><ul>${accLow.stacked.map((x) => `<li>${esc(x.essentialFunction)}, ${esc(groupName(x.group))}, ${x.count} S2</li>`).join('')}</ul>`
    : '<p>No S2 stack reaches S3.</p>';
  const spread = `<p>S2 barriers cover ${pairs(acc.spreadPairs)}. At high exposure, ${M.CALIBRATION.accumulation.spreadPairs} or more make the product S3.</p>`;
  return `<div class="status ${draftSev === 'S3' ? 'held' : 'graded'}"><p><strong>Draft severity ${headline}.</strong> Evidence ${esc(a.level.level)}.</p>
<p>${count('S3')} S3, ${count('S2')} S2, ${sv.unrated.length} unrated. Breadth ${br.level}.</p>
${stacked}${spread}</div>
${sv.problems.length ? `<h3>Problems the code found in the draft</h3><ul>${sv.problems.map((x) => `<li>${esc(x)}</li>`).join('')}</ul>` : ''}
${rows.length ? findingsTable(rows, 'WCAG failures (draft)', 'Reason') : '<p>No S2 or S3 rows.</p>'}
${sv.unrated.length ? `<h3>Unrated (S?)</h3>${findingsTable(sv.unrated, 'Unrated barriers', 'To confirm')}` : ''}
<h3>Essential functions</h3>
<div class="scroll"><table><caption>Essential functions</caption><thead><tr><th scope="col">Id</th><th scope="col">Function</th><th scope="col">Role</th><th scope="col">Basis</th><th scope="col">Reason</th></tr></thead><tbody>
${sv.essential_functions.map((f) => `<tr><td>${esc(f.id)}</td><td>${esc(f.function)}</td><td>${esc(ROLE_NAME[f.role] ?? f.role)}</td><td>${f.basis === 'research' ? 'Research' : 'ACR'}</td><td>${esc(f.why_essential)}</td></tr>`).join('\n')}</tbody></table></div>
<h3>Off the essential functions</h3>
<p>${off.length} of ${sv.barriers.length} barriers. ${offCount('not_essential')} not essential, ${offCount('unplaceable')} unplaceable, ${offCount('restates')} restated${offCount('missing') ? `, ${offCount('missing')} missing from the draft` : ''}.</p>
${off.length ? `<div class="scroll"><table><caption>Barriers off the essential functions</caption><thead><tr><th scope="col">Barrier</th><th scope="col">Placement</th><th scope="col">Criterion</th><th scope="col">Barrier in the ACR</th><th scope="col">Reason</th></tr></thead><tbody>
${off.map((b) => `<tr><td>${esc(b.id)}</td><td>${esc(PLACEMENT[b.placement] || b.placement)}</td><td>${esc(b.criterion)} ${esc(b.criterionName)}</td><td>${esc(b.text)}</td><td>${esc(b.placement_reason || '')}</td></tr>`).join('\n')}</tbody></table></div>` : ''}
${sv.notes.length ? `<h3>Drafting notes</h3><ul>${sv.notes.map((x) => `<li>${esc(x)}</li>`).join('')}</ul>` : ''}
<p class="cite">Drafted ${esc(sv._source.drafted)}, ${esc(sv._source.model)}, ${sv._source.calls.length} ${sv._source.calls.length === 1 ? 'call' : 'calls'}, $${sv._source.cost_usd.toFixed(3)}, ${sv._source.context ? 'with research' : 'ACR only'}.</p>`;
}

function render(reviewPath) {
  const a = JSON.parse(fs.readFileSync(reviewPath, 'utf8'));
  const exPath = reviewPath.replace(/\.review\.json$/, '.extraction.json');
  const ex = JSON.parse(fs.readFileSync(exPath, 'utf8'));
  const name = a.product.name || path.basename(reviewPath);
  const ctxPath = reviewPath.replace(/\.review\.json$/, '.context.json');
  const ctx = fs.existsSync(ctxPath) ? JSON.parse(fs.readFileSync(ctxPath, 'utf8')) : null;
  const svPath = reviewPath.replace(/\.review\.json$/, '.severity.json');
  const sv = fs.existsSync(svPath) ? JSON.parse(fs.readFileSync(svPath, 'utf8')) : null;
  const unmet = (a.expectations?.items || []).filter((e) => e.result === 'unmet').length;
  const failed = Object.values(a.checks).filter((c) => c.result === 'fail').length;
  const notes = (a.flags || []).length + (a.readingNotes || []).length;
  const sections = [
    { id: 'severity', label: 'Severity', count: sv ? `${severityStats(sv).draftSev} draft` : 'none', html: severitySection(sv, a) },
    { id: 'overview', label: 'Overview', html: `${statusBox(a)}\n${factsTable(a, ex)}` },
    { id: 'expectations', label: 'Expectations', count: unmet ? `${unmet} not met` : 'all met', html: expectationsTable(a) },
    { id: 'checks', label: 'Report checks', count: `${failed} failed`, html: `${checksTable(a)}\n<h3>Qualifications</h3>${qualificationsTable(a)}` },
    { id: 'context', label: 'Product context', count: ctx ? null : 'none', html: contextSection(ctx) },
    { id: 'leads', label: 'Leads', count: a.leads.length, html: leadsTable(a, ctx) },
    { id: 'notes', label: 'Flags and notes', count: notes, html: `${listSection('Process flags', a.flags || [])}${listSection('Reading notes', a.readingNotes || [])}` || '<p>No flags or notes.</p>' },
    { id: 'rows', label: 'Extracted rows', count: ex.rows.length, html: rowsTable(ex) },
  ];
  const body = `
<h1>ACR review: ${esc(name)}</h1>
<p class="lede">${esc(a.source?.file || path.basename(exPath))}</p>
${tabs(sections)}`;
  const out = reviewPath.replace(/\.review\.json$/, '.review.html');
  const alpineSrc = path.relative(path.dirname(out), ALPINE).split(path.sep).join('/');
  // The row filter runs once the page has loaded, so it finds the rows inside their panel.
  fs.writeFileSync(out, page(`ACR review: ${name}`, body,
    `${TABS_SCRIPT}\ndocument.addEventListener('DOMContentLoaded', () => {${ROW_FILTER}});`, alpineSrc));
  return { a, ex, out, ctx, sv };
}

function index(results, outPath) {
  const rel = (p) => path.relative(path.dirname(outPath), p).split(path.sep).join('/');
  const unmetFlags = (a) => (a.expectations?.items || []).filter((e) => e.result === 'unmet' && e.effect !== 'blocks').map((e) => e.id);
  const fails = (a) => Object.entries(a.checks).filter(([, c]) => c.result === 'fail').map(([id]) => id);
  const body = `
<h1>ACR reviews</h1>
<p class="lede">${results.length} reviews.</p>
<div class="scroll"><table><caption>Reviews</caption>
<thead><tr><th scope="col">Product</th><th scope="col">Status</th><th scope="col">Draft severity</th><th scope="col">Level</th><th scope="col">Edition, template</th><th scope="col">Report date</th><th scope="col">Rows</th><th scope="col">Leads</th><th scope="col">Checks failed</th><th scope="col">Expectations not met</th><th scope="col">Qualifications (age, author, remarks)</th><th scope="col">Product context</th><th scope="col">Cost</th></tr></thead><tbody>
${results.map(({ a, ex, out, ctx, sv }) => `<tr><td><a href="${esc(rel(out))}">${esc(a.product.name || path.basename(out))}</a></td>
<td>${a.status === 'held' ? `<span class="badge bad">Held</span><br><span class="cite">${esc(a.expectations.blocking.join(', '))}</span>` : '<span class="badge ok">Graded</span>'}</td>
<td>${sv ? `${sevBadge(severityStats(sv).draftSev)} <span class="cite">${sv.findings.length} rated, ${sv.unrated.length} S?</span>` : 'none'}</td>
<td>${esc(a.level.level)}</td><td>${esc(ex.report.edition)}, VPAT ${esc(ex.report.template_version || '?')}</td><td>${esc(ex.report.report_date || 'none')}</td>
<td class="num">${ex.rows.length}</td><td class="num">${a.leads.length}</td>
<td>${esc(fails(a).join(', ') || 'none')}</td><td>${esc(unmetFlags(a).join(', ') || 'none')}</td>
<td>${esc([a.qualifications.age.value, a.qualifications.author.value, a.qualifications.remarks.value].join(', '))}</td>
<td>${ctx ? `${ctx.candidate_essential_functions.length} candidate functions, ${ctx.features.filter((f) => f.found).length} of ${ctx.features.length} features found` : 'none'}</td>
<td class="num">$${((a.source?.cost_usd ?? 0) + (ctx?._source?.cost_usd ?? 0) + (sv?._source?.cost_usd ?? 0)).toFixed(3)}</td></tr>`).join('\n')}
</tbody></table></div>`;
  fs.writeFileSync(outPath, page('ACR reviews', body));
}

if (require.main === module) {
  const args = process.argv.slice(2);
  const i = args.indexOf('--index');
  const indexPath = i >= 0 ? args.splice(i, 2)[1] : null;
  if (!args.length) { console.error('usage: node render_review.js <acr>.review.json [...] [--index review-index.html]'); process.exit(2); }
  const results = args.map(render);
  for (const r of results) console.log(`wrote ${path.relative(process.cwd(), r.out)}`);
  if (indexPath) { index(results, path.resolve(indexPath)); console.log(`wrote ${indexPath}`); }
}

module.exports = { render, index };
