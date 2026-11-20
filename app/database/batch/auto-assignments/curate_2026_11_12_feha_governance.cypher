// Curation 2026-11-12: add the California Fair Employment and Housing Act as a Law node,
// sourced from the primary text of its three disability-employment sections on the
// California Legislative Information site.
//
// FEHA had no node, although CSU EO 1111 commits the CSU to accommodation "in compliance
// with the California Fair Employment and Housing Act". The matrix grounding review lists
// FEHA duties for employee-only tools as unresearched.
//
// Pattern follows California Government Code Section 7405: Law -[:is_sourced_from]-> Webpage,
// one Webpage per code section, edge stamped with added_date. Source text is not captured
// here. leginfo returns 403 to automated fetches, so /get-source-text fills raw_text later,
// from FindLaw's copy if leginfo stays blocked.
//
// effective_date is left unset: the enactment date was not verified in this session.
// Idempotent: every node and edge is MERGEd.


// --- 1. The Act -------------------------------------------------------------------------
MERGE (l:Law {title: "California Fair Employment and Housing Act (Gov. Code 12900-12996)"})
ON CREATE SET l.unique_id = replace(randomUUID(), "-", ""),
              l.description = "California law prohibiting employment discrimination on the basis of disability and other protected characteristics. It covers any employer regularly employing five or more persons, including the state. An employer must make reasonable accommodation for the known physical or mental disability of an applicant or employee, absent undue hardship. Failing to engage in a timely, good faith interactive process is a separate unlawful practice. The Act defines disability by a limitation of a major life activity rather than a substantial limitation, and its protections are independent of the ADA.",
              l.legislative_authority = "California State Legislature",
              l.relevant_sections = "Gov. Code 12926(d) (employer), 12926(f) (essential functions), 12926(p) (reasonable accommodation); 12926.1 (relationship to the ADA, limitation standard); 12940(a) (discrimination), 12940(k) (prevention), 12940(m) (reasonable accommodation, retaliation for requesting it), 12940(n) (interactive process)";


// --- 2. Primary sources: one leginfo page per section -----------------------------------
UNWIND [
  {s: "12926",   name: "California Government Code Section 12926 — California Legislative Information"},
  {s: "12926.1", name: "California Government Code Section 12926.1 — California Legislative Information"},
  {s: "12940",   name: "California Government Code Section 12940 — California Legislative Information"}
] AS row
MERGE (w:Webpage {url: "https://leginfo.legislature.ca.gov/faces/codes_displaySection.xhtml?lawCode=GOV&sectionNum=" + row.s + "."})
ON CREATE SET w.unique_id = replace(randomUUID(), "-", ""), w.name = row.name,
              w.include_in_report = true, w.depreciated = false, w.no_longer_exists = false
WITH w
MATCH (l:Law {title: "California Fair Employment and Housing Act (Gov. Code 12900-12996)"})
MERGE (l)-[r:is_sourced_from]->(w)
ON CREATE SET r.added_date = date("2026-11-12");
