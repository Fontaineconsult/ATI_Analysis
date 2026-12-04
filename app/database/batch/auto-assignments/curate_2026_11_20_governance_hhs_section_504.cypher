// =====================================================================================
// Governance pass: the HHS Section 504 regulation (45 CFR Part 84) and its 2026 extension.
// Written 2026-11-20 by Daniel Fontaine.
// User decision 2026-11-20: HHS's 45 CFR 84 goes in the graph. This reverses the
// 2026-10-06 decision to add ED's 34 CFR 104 only.
//
// WHY THIS PASS RUNS
//   The review matrix (impact-matrix/review-matrix.js, rubric-core.md) now cites 45 CFR
//   84.84, 84.88 and 84.89 beside their Title II twins 28 CFR 35.200, 35.204 and 35.205.
//   Subpart I binds a campus that receives HHS financial assistance through any program,
//   and then reaches all of the campus's operations (84.10). None of the three SFBRN
//   campuses is known to receive HHS funds. The matrix stays legally generic so that a
//   campus that takes HHS funds is graded the same way, under both rules.
//
// SECTIONS
//   1. New Directive: HHS Section 504 Regulation (45 CFR Part 84), 2024 Revision.
//      Sources: eCFR part 84, Cornell LII subpart I, Federal Register 2024-09237.
//   2. New Directive: HHS Interim Final Rule extending the Subpart I compliance dates
//      (2026). Sources: Federal Register and govinfo copies of 2026-09266.
//   3. The 2026 rule supersedes the 2024 revision in part (the compliance dates only).
//   4. Eight derives_from groundings, each the HHS twin of an existing Title II or ED
//      Section 504 grounding on the same principle.
//
// VERIFIED IN THIS SESSION (2026-11-20)
//   - Regulation text, from Cornell LII (eCFR redirected to a bot check, not bypassed):
//     84.84(a) and (b), 84.86(a), 84.88, 84.89, 84.10 "Program or activity". Every quote
//     below is an exact fragment of that text. 84.84 reads "Beginning May 11, 2027, a
//     recipient with fifteen or more employees shall ensure" and carries "as amended at
//     91 FR 25507, May 11, 2026".
//   - 2024 rule, from govinfo (FR Doc 2024-09237): 89 FR 40066-40195, published
//     2024-05-09, RIN 0945-AA15, "This rule is effective July 8, 2024."
//   - 2026 rule, from govinfo (FR Doc 2026-09266): 91 FR 25496-25507, published
//     2026-05-11, RIN 0945-AA30, Docket HHS-OCR-2026-0133, "This IFR is effective May 7,
//     2026." The supersedes quote is the SUMMARY sentence, read verbatim.
//   Not verified: whether the 2026 rule says it changes nothing else. The fetch tool's
//   summary reported "The amendments do not alter any other provisions from the 2024
//   final rule", but that sentence was outside the verbatim text read, so the
//   supersedes note does not quote it.
//
// NOT DONE, AND WHY
//   - 45 CFR 84.83 (kiosks). No principle states the kiosk duty, and the matrix keeps the
//     Section 508 Standards as the kiosk review standard. The Directive description
//     names 84.83.
//   - program-accessibility-as-proactive-duty from 84.84(a). The "readily accessible to
//     and usable by" fragment of 84.84(a) was not read verbatim.
//   - Statute-to-regulation edge to the Section 504 Law (17825dbe). No relationship type
//     exists for it, as the 2026-10-06 pass recorded.
//
// SOURCE TEXT
//   raw_text never goes in a batch file. Executed 2026-11-20. Source text for all five
//   pages was written the same day through /get-source-text, from a direct download of
//   each page. eCFR is cut before Appendix A, as the Part 35 mirror is. The Federal
//   Register pages start at AGENCY. The Cornell Subpart I page is a table of contents,
//   so its text is built from the eight section pages it links to. A read-back found
//   every derives_from quote and the supersedes quote verbatim in the stored text.
//
// VALIDATE FIRST
//   python -m app.database.cypher_runner.run_file app/database/batch/auto-assignments/curate_2026_11_20_governance_hhs_section_504.cypher
//   python -m app.database.cypher_runner.run_file app/database/batch/auto-assignments/curate_2026_11_20_governance_hhs_section_504.cypher --execute
// =====================================================================================


// --- 1. HHS Section 504 regulation, 2024 revision --------------------------------------
MERGE (d:Directive {title: "HHS Section 504 Regulation (45 CFR Part 84), 2024 Revision"})
ON CREATE SET d.unique_id = replace(randomUUID(), "-", ""),
              d.source_institution = "U.S. Department of Health and Human Services",
              d.effective_date = date("2024-07-08"),
              d.description = "Department of Health and Human Services regulation implementing Section 504 for recipients of its federal financial assistance, as revised by the final rule FR Doc. 2024-09237 (89 FR 40066, RIN 0945-AA15). Subpart I requires web content and mobile apps a recipient provides, directly or through contractual, licensing, or other arrangements, to conform to WCAG 2.1 Level AA (84.84). It provides exceptions (84.85), conforming alternate versions (84.86), equivalent facilitation (84.87), a fundamental alteration and undue burden defense decided in writing by the head of the recipient or a designee (84.88), and a minimal-impact provision (84.89), each the twin of a Title II subpart H section. Section 84.83 bars excluding a person with a disability from services provided through kiosks in health and human service programs. HHS funding to any part of a university brings all of its operations under the regulation (84.10).";

MERGE (w:Webpage {url: "https://www.ecfr.gov/current/title-45/part-84"})
ON CREATE SET w.unique_id = replace(randomUUID(), "-", ""),
              w.name = "45 CFR Part 84 - Nondiscrimination on the Basis of Disability in Programs or Activities Receiving Federal Financial Assistance",
              w.include_in_report = true, w.depreciated = false, w.no_longer_exists = false
WITH w
MATCH (d:Directive {title: "HHS Section 504 Regulation (45 CFR Part 84), 2024 Revision"})
MERGE (d)-[r:is_sourced_from]->(w)
ON CREATE SET r.added_date = date("2026-11-20");

MERGE (w:Webpage {url: "https://www.law.cornell.edu/cfr/text/45/part-84/subpart-I"})
ON CREATE SET w.unique_id = replace(randomUUID(), "-", ""),
              w.name = "45 CFR Part 84 Subpart I - Web, Mobile, and Kiosk Accessibility",
              w.include_in_report = true, w.depreciated = false, w.no_longer_exists = false
WITH w
MATCH (d:Directive {title: "HHS Section 504 Regulation (45 CFR Part 84), 2024 Revision"})
MERGE (d)-[r:is_sourced_from]->(w)
ON CREATE SET r.added_date = date("2026-11-20");

MERGE (w:Webpage {url: "https://www.federalregister.gov/documents/2024/05/09/2024-09237/nondiscrimination-on-the-basis-of-disability-in-programs-or-activities-receiving-federal-financial"})
ON CREATE SET w.unique_id = replace(randomUUID(), "-", ""),
              w.name = "Nondiscrimination on the Basis of Disability in Programs or Activities Receiving Federal Financial Assistance (FR Doc. 2024-09237)",
              w.include_in_report = true, w.depreciated = false, w.no_longer_exists = false
WITH w
MATCH (d:Directive {title: "HHS Section 504 Regulation (45 CFR Part 84), 2024 Revision"})
MERGE (d)-[r:is_sourced_from]->(w)
ON CREATE SET r.added_date = date("2026-11-20");


// --- 2. HHS interim final rule extending the compliance dates (2026) -------------------
MERGE (d:Directive {title: "HHS Interim Final Rule: Extension of Section 504 Web and Mobile Compliance Dates (2026)"})
ON CREATE SET d.unique_id = replace(randomUUID(), "-", ""),
              d.source_institution = "U.S. Department of Health and Human Services",
              d.effective_date = date("2026-05-07"),
              d.description = "Department of Health and Human Services interim final rule, FR Doc. 2026-09266 (91 FR 25496, RIN 0945-AA30), amending 45 CFR 84.84(b). It moves the compliance date for recipients with fifteen or more employees from May 11, 2026 to May 11, 2027, and for recipients with fewer than fifteen employees from May 10, 2027 to May 10, 2028. Every CSU campus has fifteen or more employees.";

MERGE (w:Webpage {url: "https://www.federalregister.gov/documents/2026/05/11/2026-09266/extension-of-compliance-dates-for-nondiscrimination-on-the-basis-of-disability-accessibility-of-web"})
ON CREATE SET w.unique_id = replace(randomUUID(), "-", ""),
              w.name = "Extension of Compliance Dates for Nondiscrimination on the Basis of Disability; Accessibility of Web Content and Mobile Applications of Recipients of Departmental Financial Assistance (FR Doc. 2026-09266)",
              w.include_in_report = true, w.depreciated = false, w.no_longer_exists = false
WITH w
MATCH (d:Directive {title: "HHS Interim Final Rule: Extension of Section 504 Web and Mobile Compliance Dates (2026)"})
MERGE (d)-[r:is_sourced_from]->(w)
ON CREATE SET r.added_date = date("2026-11-20");

MERGE (w:Webpage {url: "https://www.govinfo.gov/content/pkg/FR-2026-05-11/html/2026-09266.htm"})
ON CREATE SET w.unique_id = replace(randomUUID(), "-", ""),
              w.name = "Federal Register Volume 91, Number 90: FR Doc. 2026-09266 (govinfo text)",
              w.include_in_report = true, w.depreciated = false, w.no_longer_exists = false
WITH w
MATCH (d:Directive {title: "HHS Interim Final Rule: Extension of Section 504 Web and Mobile Compliance Dates (2026)"})
MERGE (d)-[r:is_sourced_from]->(w)
ON CREATE SET r.added_date = date("2026-11-20");


// --- 3. The 2026 rule supersedes the compliance dates of the 2024 revision -------------
MATCH (ifr:Directive {title: "HHS Interim Final Rule: Extension of Section 504 Web and Mobile Compliance Dates (2026)"})
MATCH (rule:Directive {title: "HHS Section 504 Regulation (45 CFR Part 84), 2024 Revision"})
MERGE (ifr)-[s:supersedes]->(rule)
ON CREATE SET s.scope = "partial", s.added_date = date("2026-11-20"),
              s.quote = "The compliance date for recipients with fifteen (15) or more employees is extended from May 11, 2026, to May 11, 2027.",
              s.note = "Replaces the compliance dates in 45 CFR 84.84(b). The current Cornell LII text of 84.84 carries the new dates and the citation 91 FR 25507, May 11, 2026.";


// --- 4. Groundings: the HHS twin of each Title II or ED Section 504 grounding ----------
UNWIND [
  {h: "principle:conformance-to-an-external-technical-standard", kind: "mandate", provision: "45 CFR 84.84(b)",
   quote: "comply with Level A and Level AA success criteria and conformance requirements specified in WCAG 2.1",
   why: "Section 84.84(b) requires a recipient's web content and mobile apps to comply with the Level A and Level AA success criteria and conformance requirements of WCAG 2.1. HHS sets the same technical standard as Title II subpart H. Section 84.84(b)(3) incorporates WCAG 2.1 by reference."},
  {h: "principle:vendor-leverage-procurement-as-accessibility-lever", kind: "mandate", provision: "45 CFR 84.84(a)",
   quote: "directly or through contractual, licensing, or other arrangements",
   why: "Section 84.84(a) covers web content and mobile apps a recipient provides or makes available directly or through contractual, licensing, or other arrangements. Content a vendor provides to a recipient under contract is therefore within the recipient's duty."},
  {h: "principle:duty-runs-through-contracts", kind: "mandate", provision: "45 CFR 84.84(a)",
   quote: "directly or through contractual, licensing, or other arrangements",
   why: "The HHS web rule covers content provided through a vendor, as the Title II web rule does."},
  {h: "principle:federal-funding-reaches-every-operation", kind: "mandate", provision: "45 CFR 84.10",
   quote: "Program or activity means all of the operations of",
   why: "Section 84.10 defines program or activity as all of the operations of the listed entities, any part of which receives federal financial assistance. Paragraph (2)(i) names a college, university, or other postsecondary institution, or a public system of higher education. HHS funding to one program brings the whole university under Part 84."},
  {h: "principle:bounded-duty-burden-limits", kind: "mandate", provision: "45 CFR 84.88",
   quote: "must be made by the head of a recipient or their designee after considering all resources available",
   why: "Section 84.88 says compliance with subpart I does not require actions that would fundamentally alter a program or activity or impose undue financial and administrative burdens. The recipient carries the burden of proof. The head of the recipient or a designee makes the decision after considering all resources available, with a written statement of reasons. The recipient must still take other action that ensures people with disabilities receive its benefits or services to the maximum extent possible."},
  {h: "principle:program-viewed-in-its-entirety", kind: "mandate", provision: "45 CFR 84.86(a)",
   quote: "only where it is not possible to make web content directly accessible due to technical or legal limitations",
   why: "Section 84.86(a) allows a recipient to use conforming alternate versions of web content only where direct accessibility is not possible because of technical or legal limitations. The section is the twin of 28 CFR 35.202(a)."},
  {h: "principle:time-bound-alternative-when-not-conformant", kind: "interpretation", provision: "45 CFR 84.86; 45 CFR 84.88",
   quote: "only where it is not possible to make web content directly accessible due to technical or legal limitations",
   why: "Section 84.86(a) permits conforming alternate versions only where direct accessibility is not possible because of technical or legal limitations. It provides no general interim alternative while content is remediated. The other-action duty in 84.88 applies only after a documented fundamental alteration or undue burden determination."},
  {h: "principle:proportionate-remedy", kind: "interpretation", provision: "45 CFR 84.85; 45 CFR 84.89",
   quote: "in a manner that provides substantially equivalent timeliness, privacy, independence, and ease of use",
   why: "Section 84.89 treats a recipient as meeting 84.84 where it can demonstrate that its noncompliance has so minimal an impact that people with disabilities can still obtain the same information, interactions, transactions, and benefits with substantially equivalent timeliness, privacy, independence, and ease of use. Section 84.85 excepts archived web content, certain preexisting conventional electronic documents, third-party content, individualized secured documents, and preexisting social media posts. Both sections are the twins of 28 CFR 35.201 and 35.205."}
] AS g
MATCH (p:Principle {handle: g.h})
MATCH (d:Directive {title: "HHS Section 504 Regulation (45 CFR Part 84), 2024 Revision"})
MERGE (p)-[r:derives_from]->(d)
ON CREATE SET r.grounding_kind = g.kind, r.provision = g.provision, r.quote = g.quote,
              r.rationale = g.why, r.assessed_date = date("2026-11-20");
