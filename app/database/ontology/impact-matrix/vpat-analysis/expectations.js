/**
 * What an ACR extraction is expected to hold, and where this one falls short.
 *
 * The report checks in apply_rules.js grade the report. These expectations come first: they say
 * whether the extraction is complete enough to grade at all. A report on the ITI VPAT template
 * carries a conformance table for each standard it names, one row for every criterion of that
 * standard, rated in the template's five terms. A non-standard report, or a transcription that
 * dropped rows, fails here before it can pass a check it never had the rows to fail.
 *
 * Each expectation is met, unmet or unknown. One that `blocks` holds the rating: the level is
 * still computed, but the analyst resolves the expectation before relying on it. One that
 * `flags` adds a finding for the analyst and leaves the rating standing.
 *
 * The text-layer cross-check reads `_source.text_layer` from extract_acr.py: the criterion
 * numbers that appear anywhere in the document's own text. A criterion the standard requires
 * that the document's text holds and the extraction lacks is a transcription miss. One the
 * text lacks too is a gap in the report.
 */

// WCAG success criteria by level and the version that added them. 4.1.1 Parsing is obsolete in
// WCAG 2.2; VPAT 2.5 still lists it, so a 2.2 report may carry it or leave it out.
const WCAG = {
  A: {
    '2.0': ['1.1.1', '1.2.1', '1.2.2', '1.2.3', '1.3.1', '1.3.2', '1.3.3', '1.4.1', '1.4.2', '2.1.1', '2.1.2',
      '2.2.1', '2.2.2', '2.3.1', '2.4.1', '2.4.2', '2.4.3', '2.4.4', '3.1.1', '3.2.1', '3.2.2', '3.3.1', '3.3.2',
      '4.1.1', '4.1.2'],
    2.1: ['2.1.4', '2.5.1', '2.5.2', '2.5.3', '2.5.4'],
    2.2: ['3.2.6', '3.3.7'],
  },
  AA: {
    '2.0': ['1.2.4', '1.2.5', '1.4.3', '1.4.4', '1.4.5', '2.4.5', '2.4.6', '2.4.7', '3.1.2', '3.2.3', '3.2.4',
      '3.3.3', '3.3.4'],
    2.1: ['1.3.4', '1.3.5', '1.4.10', '1.4.11', '1.4.12', '1.4.13', '4.1.3'],
    2.2: ['2.4.11', '2.5.7', '2.5.8', '3.3.8'],
  },
};
const OBSOLETE = { 2.2: ['4.1.1'] };

// Revised Section 508 provisions a software ACR rates. Chapter 4 (hardware) applies to hardware
// only and is not expected of a software report.
const SECTION_508 = {
  'Chapter 3': ['302.1', '302.2', '302.3', '302.4', '302.5', '302.6', '302.7', '302.8', '302.9'],
  'Chapter 5': ['501.1', '502.2.1', '502.2.2', '502.3.1', '502.3.2', '502.3.3', '502.3.4', '502.3.5', '502.3.6',
    '502.3.7', '502.3.8', '502.3.9', '502.3.10', '502.3.11', '502.3.12', '502.3.13', '502.3.14', '502.4',
    '503.2', '503.3', '503.4.1', '503.4.2', '504.2', '504.2.1', '504.2.2', '504.3', '504.4'],
  'Chapter 6': ['602.2', '602.3', '602.4', '603.2', '603.3'],
};
// Scope provisions a report may rate or leave out; known, never required.
const SECTION_508_OPTIONAL = ['601.1'];
const KNOWN_508 = new Set([...Object.values(SECTION_508).flat(), ...SECTION_508_OPTIONAL]);
const KNOWN_WCAG = new Set(Object.values(WCAG).flatMap((byVersion) => Object.values(byVersion).flat()));
const isWcagNumber = (c) => /^[1-4]\.\d{1,2}\.\d{1,2}$/.test(c);
const is508Number = (c) => /^[3-6]\d\d(\.\d+)*$/.test(c);

/** The A and AA criteria of a WCAG version, and those it lets a report leave out. */
function wcagExpected(version) {
  const versions = ['2.0', '2.1', '2.2'].filter((v) => v <= version);
  const all = ['A', 'AA'].flatMap((lvl) => versions.flatMap((v) => WCAG[lvl][v] || []));
  const optional = OBSOLETE[version] || [];
  return { required: all.filter((c) => !optional.includes(c)), optional };
}

/** The highest WCAG version a report names, or null. */
function claimedWcag(rep) {
  const named = (rep.standards_reported || []).map((s) => (s.match(/WCAG (2\.[0-2])/) || [])[1]).filter(Boolean);
  return named.length ? named.sort().at(-1) : null;
}

const list = (xs) => (xs.length < 2 ? xs.join('') : `${xs.slice(0, -1).join(', ')} and ${xs[xs.length - 1]}`);
const some = (xs, n = 12) => (xs.length > n ? `${xs.slice(0, n).join(', ')} and ${xs.length - n} more` : list(xs));

const EXPECTATIONS = [
  { id: 'tables_found', effect: 'blocks', text: 'The extraction holds a WCAG Level A and AA conformance table' },
  { id: 'transcription_complete', effect: 'blocks', text: 'Every required criterion in the document\'s text is in the extraction' },
  { id: 'calls_completed', effect: 'blocks', text: 'Every extraction call finished and every row was labelled' },
  { id: 'ratings_readable', effect: 'blocks', text: 'Every WCAG Level A and AA row carries a rating the rubric can read' },
  { id: 'standard_named', effect: 'flags', text: 'The report names the WCAG version it was evaluated against' },
  { id: 'edition_known', effect: 'flags', text: 'The report is on a recognised VPAT edition' },
  { id: 'wcag_complete', effect: 'flags', text: 'The report rates every Level A and AA criterion of the WCAG version it names' },
  { id: 'section_508_complete', effect: 'flags', text: 'A report that names Section 508 rates every provision of Chapters 3, 5 and 6' },
  { id: 'criteria_known', effect: 'flags', text: 'Every row is a WCAG criterion or a Section 508 provision' },
  { id: 'rows_unique', effect: 'flags', text: 'No criterion is rated twice with different ratings' },
  { id: 'ratings_standard', effect: 'flags', text: 'Every rating is one of the template\'s five terms' },
  { id: 'remarks_present', effect: 'flags', text: 'The conformance tables carry remarks' },
  { id: 'text_layer', effect: 'flags', text: 'The document has a text layer to check the extraction against' },
];

function checkExpectations(ex) {
  const rep = ex.report;
  const src = ex._source || {};
  const rows = ex.rows || [];
  const pointers = (src.dropped?.pointer || []).map((p) => p.criterion);
  const text = src.text_layer || null;
  const inText = new Set(text?.criteria || []);
  const present = new Set([...rows.map((r) => r.criterion), ...pointers]);
  const out = {};
  const set = (id, result, why, evidence = []) => { out[id] = { result, why, evidence }; };

  const wcagRows = rows.filter((r) => isWcagNumber(r.criterion) && (r.level === 'A' || r.level === 'AA'));
  set('tables_found', wcagRows.length ? 'met' : 'unmet', wcagRows.length
    ? `The extraction holds ${wcagRows.length} WCAG Level A and AA rows.`
    : 'No WCAG Level A or AA row extracted.');

  const version = claimedWcag(rep);
  const assumed = version || '2.1';
  set('standard_named', version ? 'met' : 'unmet', version
    ? `The report names WCAG ${version}.`
    : 'No WCAG version named. Coverage checks assume WCAG 2.1.');

  set('edition_known', ['WCAG', '508', 'EU', 'INT'].includes(rep.edition) ? 'met' : 'unmet',
    ['WCAG', '508', 'EU', 'INT'].includes(rep.edition)
      ? `The report is on the ${rep.edition} edition.`
      : `Edition reads "${rep.edition}". The report checks assume the ITI VPAT template.`);

  // Coverage. A missing criterion the document's text holds is the extraction's miss; one the text
  // lacks too is the report's gap. Without a text layer the two cannot be told apart.
  const { required } = wcagExpected(assumed);
  const missing = required.filter((c) => !present.has(c));
  const dropped = text ? missing.filter((c) => inText.has(c)) : [];
  const omitted = text ? missing.filter((c) => !inText.has(c)) : missing;
  const sec508 = (rep.standards_reported || []).includes('Revised Section 508') || ['508', 'INT'].includes(rep.edition);
  const missing508 = sec508 ? Object.values(SECTION_508).flat().filter((c) => !present.has(c)) : [];
  const dropped508 = text ? missing508.filter((c) => inText.has(c)) : [];
  const omitted508 = text ? missing508.filter((c) => !inText.has(c)) : missing508;

  if (!text) set('transcription_complete', 'unknown', 'No text layer. A missing row cannot be traced to the report or the transcription.');
  else if (dropped.length || dropped508.length) {
    set('transcription_complete', 'unmet', `The document text names ${some([...dropped, ...dropped508])}. The extraction lacks them.`);
  } else set('transcription_complete', 'met', 'The extraction holds every required criterion in the document text.');

  set('wcag_complete', omitted.length ? 'unmet' : (text || !missing.length ? 'met' : 'unknown'), omitted.length
    ? `The report does not rate ${some(omitted)} of WCAG ${assumed}${text ? '' : ', or the extraction missed them'}.`
    : `The report rates all ${required.length} Level A and AA criteria of WCAG ${assumed}.`);

  if (!sec508) set('section_508_complete', 'met', 'The report does not name Section 508.');
  else set('section_508_complete', omitted508.length ? 'unmet' : 'met', omitted508.length
    ? `The report names Section 508 and does not rate ${some(omitted508)}${text ? '' : ', or the extraction missed them'}.`
    : 'The report rates every provision of Section 508 Chapters 3, 5 and 6.');

  // A bare chapter or section number with no point, such as "602", is a heading the transcription
  // kept; it is noted with the unknown rows, not treated as a provision.
  const unknown = rows.filter((r) => !(isWcagNumber(r.criterion) && KNOWN_WCAG.has(r.criterion))
    && !(is508Number(r.criterion) && (KNOWN_508.has(r.criterion) || /^4[01]\d/.test(r.criterion))) && r.level !== 'AAA');
  set('criteria_known', unknown.length ? 'unmet' : 'met', unknown.length
    ? `${unknown.length} ${unknown.length === 1 ? 'row is' : 'rows are'} neither a WCAG criterion nor a Section 508 provision: ${some(unknown.map((r) => `"${r.criterion}"`))}.`
    : 'Every row is a known WCAG criterion or Section 508 provision.',
  unknown.map((r) => ({ criterion: r.criterion, page: r.page, quote: `${r.name} (${r.table})` })));

  const seen = new Map();
  const clashes = [];
  for (const r of rows) {
    const k = `${isWcagNumber(r.criterion) ? 'wcag' : '508'}|${r.criterion}`;
    if (seen.has(k) && seen.get(k).conformance !== r.conformance) clashes.push([seen.get(k), r]);
    else if (!seen.has(k)) seen.set(k, r);
  }
  set('rows_unique', clashes.length ? 'unmet' : 'met', clashes.length
    ? `${clashes.length} ${clashes.length === 1 ? 'criterion is' : 'criteria are'} rated twice with different ratings: ${some(clashes.map(([a, b]) => `${a.criterion} (${a.conformance}, then ${b.conformance})`))}.`
    : 'No criterion carries two different ratings.',
  clashes.map(([a, b]) => ({ criterion: b.criterion, page: b.page, quote: `${a.table}: ${a.conformance_raw}; ${b.table}: ${b.conformance_raw}` })));

  // A rating outside the five terms is neither a support nor an admission to the rubric. On a WCAG
  // A or AA row that silently removes the row from every check, so it holds the rating. A rating
  // split by product part ("Web: Supports, Mobile: Partially Supports") is the template's own form;
  // its worst part stands.
  const other = rows.filter((r) => r.conformance === 'other');
  const unreadable = other.filter((r) => isWcagNumber(r.criterion) && (r.level === 'A' || r.level === 'AA'));
  const split = rows.filter((r) => r.conformance_parts);
  const cite = (r) => ({ criterion: r.criterion, page: r.page, quote: r.conformance_raw });
  set('ratings_readable', unreadable.length ? 'unmet' : 'met', unreadable.length
    ? `${unreadable.length} WCAG Level A and AA ${unreadable.length === 1 ? 'row has' : 'rows have'} an unreadable rating, such as "${unreadable[0].conformance_raw}". No check sees ${unreadable.length === 1 ? 'that row' : 'those rows'}.`
    : `Every WCAG Level A and AA rating is a template term.${split.length ? ` ${split.length} ${split.length === 1 ? 'row rates' : 'rows rate'} several parts. The worst part stands.` : ''}`,
  unreadable.slice(0, 20).map(cite));
  set('ratings_standard', other.length ? 'unmet' : 'met', other.length
    ? `${other.length} ${other.length === 1 ? 'row has' : 'rows have'} a non-template rating, such as "${other[0].conformance_raw}".`
    : 'Every rating is a template term.',
  other.slice(0, 20).map(cite));

  const rated = rows.filter((r) => r.conformance !== 'Not Applicable' && r.level !== 'AAA');
  const blank = rated.filter((r) => r.remark_type === 'blank');
  const noRemarks = rated.length && blank.length === rated.length;
  set('remarks_present', noRemarks ? 'unmet' : 'met', noRemarks
    ? `All ${rated.length} rated rows have empty remarks.`
    : `${rated.length - blank.length} of ${rated.length} rated rows carry a remark.`);

  if (!text) set('text_layer', 'unknown', 'No text-layer record.');
  else set('text_layer', text.pages_with_text ? 'met' : 'unmet', text.pages_with_text
    ? `${text.pages_with_text} of ${text.pages} pages carry text.`
    : `None of the ${text.pages} pages has text. The document is scanned.`);

  // The pipeline's own record. A page range that returned too few rows shows up above, as
  // criteria the text holds and the extraction lacks; this catches a call that stopped early.
  const calls = (src.calls || []).filter((c) => c.step);
  const stopped = calls.filter((c) => c.stop_reason && c.stop_reason !== 'end_turn');
  if (!calls.length) set('calls_completed', 'unknown', 'The extraction carries no record of its calls.');
  else if (stopped.length) {
    set('calls_completed', 'unmet', `${list(stopped.map((c) => c.step))} stopped with ${list(stopped.map((c) => c.stop_reason))}.`);
  } else set('calls_completed', 'met', `All ${calls.length} calls finished.`);

  const items = EXPECTATIONS.map((e) => ({ ...e, ...out[e.id] }));
  const blocking = items.filter((e) => e.effect === 'blocks' && e.result === 'unmet');
  return { met: !blocking.length, blocking: blocking.map((e) => e.id), items, assumedWcag: assumed };
}

module.exports = { checkExpectations, EXPECTATIONS, WCAG, SECTION_508, wcagExpected };
