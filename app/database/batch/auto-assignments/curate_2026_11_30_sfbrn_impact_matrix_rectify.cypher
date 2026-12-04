// =====================================================================================
// curate_2026_11_30_sfbrn_impact_matrix_rectify.cypher
// Date: 2026-11-30
//
// WHY
// The Process "SFBRN Impact Matrix" (7dfd71d849bf438eb81eff120b216ac4) evidenced
// 1.4-pro at csueb, sfsu and ssu for 2025-2026 with no owner, no accountable community,
// no documentation and three unrated links. Its description still said no official
// version existed. The impact-matrix folder now holds matrix version 3: the rules in
// review-matrix.js, the review matrix tester served from the app, and the rubric document
// SFBRN-Accessible-Procurement-Rubric.docx. Daniel Fontaine named the tester and the
// rubric document as the official evidence for the matrix.
//
// WHAT THE RECON FOUND
// - search_implementations "matrix": one node, the Process above.
// - source_text_candidates_for_implementation: no documentation on the Process.
// - corpus_accountability_coverage (Process, sfsu): no owner, no community.
// - corpus_host_urls_in_graph "review-matrix": the tester URL is not in the graph.
// - The tester returned HTTP 200 on 2026-11-30 at
//   https://dprc-server.ad.sfsu.edu/ati/reports/public/review-matrix/
// - Precedent for control on shared SFBRN work: the CSUBuy procedure link is internal at
//   csueb and external at ssu. This file follows that precedent.
//
// SECTIONS
//   1. Owner and accountable community for the Process
//   2. Description rewritten from rubric-core.md (matrix version 3)
//   3. Strength, control and rationale on the three 2025-2026 1.4-pro links
//   4. Webpage for the review matrix tester, documenting the Process for 2025-2026
//   5. Document for the rubric docx on SharePoint, documenting the Process for 2025-2026
//   6. Plan "Create official SFBRN Impact Matrix" to In Progress, with a progress Note
//
// WHAT THIS RUN DOES NOT DO
// - No 2026-2027 links. Daniel Fontaine chose 2025-2026 only.
// - No satisfies handles on the evidence links. The rubric answers the Procedures element
//   of the 1.4-pro bar, but no record of evaluation determinations is attached to
//   requisitions, so the Output element stays unclaimed.
// - The retired Process "SF State Accessible Technology Procurement Process" still
//   evidences 2026-2027 sfsu YSEs and appears in yse_maturity_evidence for 1.4-pro.
//   That contradiction is reported, not fixed here.
// - The CSUEB VPAT Analysis Tool (impactform.php) gets no 1.4-pro link until someone
//   confirms CSU East Bay still used the tool in 2025-2026.
// - No raw_text. Source Text for the tester and the document goes through
//   /get-source-text so raw_text_captured is stamped.
//
// update_plan side effects: moving to In Progress sets plan_status and clears
// completed_date. Neither completed_in_year nor an Accomplishment applies.
// =====================================================================================


// ---- 1. Owner and accountable community ---------------------------------------------
// Signal 1: Daniel Fontaine is a member of the Procurement community and owns the other
// SFBRN procurement Processes. principle:shared-responsibility-requiring-coordination:
// the matrix coordinates the review across three campuses.

MATCH (i:Process {unique_id: "7dfd71d849bf438eb81eff120b216ac4"})
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (i)-[:owned_by]->(p);

MATCH (i:Process {unique_id: "7dfd71d849bf438eb81eff120b216ac4"})
MATCH (c:CommunityOfPractice {name: "Procurement"})
WHERE NOT (i)-[:accountable_community]->()
MERGE (i)-[:accountable_community]->(c);


// ---- 2. Description ------------------------------------------------------------------

MATCH (i:Process {unique_id: "7dfd71d849bf438eb81eff120b216ac4"})
SET i.description = "The SFBRN review matrix is the rubric the ATI reviewer applies to an ICT purchase or renewal at CSU East Bay, SF State and Sonoma State. The kind of technology selects the review standard: WCAG 2.1 AA for web and mobile products, and the Section 508 Standards for other software and hardware. The reviewer rates Exposure, audience size and product reliance, as low, medium or high from the user count and six optional answers. The reviewer rates Severity from S0 to S3 by a barrier's effect on an essential function of the product. Exposure and Severity map to a risk grade, which decides whether the purchase needs alternate access. Each review ends in one of three final decisions: Approve, Approve with TAAP or Deny. review-matrix.js holds the rules. The review matrix tester runs the rules in a browser, and the SFBRN Accessible Procurement Rubric document states the rules in prose.";


// ---- 3. Rate the 2025-2026 1.4-pro links ---------------------------------------------
// Strength 3: the indicator asks for "a process to determine the level/complexity of 508
// evaluation that will be required for new procurements and/or renewals", and the matrix
// is that process. Guarded on strength IS NULL so a rating someone already set stays.

MATCH (i:Process {unique_id: "7dfd71d849bf438eb81eff120b216ac4"})-[e:is_evidence_for]->(y:YearSuccessEvidence)
WHERE y.year_identifier IN ["2025-2026-1.4-pro-sfsu", "2025-2026-1.4-pro-csueb"]
  AND e.strength IS NULL
SET e.strength = 3, e.control = "internal",
    e.rationale = "The SFBRN review matrix is the process this indicator asks for. Exposure and Severity set the level of Section 508 evaluation each new procurement receives, and the rubric treats a renewal as a new review of the product.";

MATCH (i:Process {unique_id: "7dfd71d849bf438eb81eff120b216ac4"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-1.4-pro-ssu"})
WHERE e.strength IS NULL
SET e.strength = 3, e.control = "external",
    e.rationale = "The SFBRN review matrix is the process this indicator asks for. Exposure and Severity set the level of Section 508 evaluation each new procurement receives, and the rubric treats a renewal as a new review of the product. Sonoma State relies on the shared SFBRN review for this process.";


// ---- 4. Review matrix tester ---------------------------------------------------------

MERGE (w:Webpage {url: "https://dprc-server.ad.sfsu.edu/ati/reports/public/review-matrix/"})
ON CREATE SET w.unique_id = replace(randomUUID(), "-", ""),
              w.name = "SFBRN Review Matrix Tester",
              w.description = "A web page that runs the SFBRN review matrix in the browser. The reviewer enters a requisition's answers and the page shows the Exposure level, the Severity level, the risk grade, the final decision and the email text each hold and final decision calls for.",
              w.include_in_report = true,
              w.depreciated = false,
              w.no_longer_exists = false;

MATCH (i:Process {unique_id: "7dfd71d849bf438eb81eff120b216ac4"})
MATCH (w:Webpage {url: "https://dprc-server.ad.sfsu.edu/ati/reports/public/review-matrix/"})
MERGE (i)-[r:is_documented_by]->(w)
ON CREATE SET r.added_date = date("2026-11-30"), r.modified_date = date("2026-11-30"),
              r.included_in_years = ["2025-2026"], r.excluded_from_years = [];


// ---- 5. Rubric document: posted to the SFSU ATI SharePoint site ----------------------------------
// Daniel Fontaine posted SFBRN-Accessible-Procurement-Rubric.docx to the SFSU ATI
// SharePoint site on 2026-11-30. 193 of 236 Documents keep the hosted link in uri_path
// (10 use file_path), so MERGE on uri_path and leave file_path unset.
MERGE (d:Document {uri_path: "https://mailsfsu.sharepoint.com/:w:/s/SFStateAccessibleTechnologyInitiative/IQBTFMm0Kx55QZ9EigAh-Uj6AeG3HW6Na3mSaJdM4Z0O5yw?e=DfkoWl"})
ON CREATE SET d.unique_id = replace(randomUUID(), "-", ""),
              d.name = "SFBRN Accessible Procurement Rubric",
              d.description = "The SFBRN review matrix, version 3, in prose. The document states the review standard, Exposure, Severity, the risk grade, the TAAP and the three final decisions, with the law and policy behind each final decision in endnotes.",
              d.include_in_report = true,
              d.depreciated = false,
              d.is_administrative_review_documentation = false,
              d.is_milestone_and_measures_documentation = false;

MATCH (i:Process {unique_id: "7dfd71d849bf438eb81eff120b216ac4"})
MATCH (d:Document {uri_path: "https://mailsfsu.sharepoint.com/:w:/s/SFStateAccessibleTechnologyInitiative/IQBTFMm0Kx55QZ9EigAh-Uj6AeG3HW6Na3mSaJdM4Z0O5yw?e=DfkoWl"})
MERGE (i)-[r:is_documented_by]->(d)
ON CREATE SET r.added_date = date("2026-11-30"), r.modified_date = date("2026-11-30"),
              r.included_in_years = ["2025-2026"], r.excluded_from_years = [];


// ---- 6. Plan to In Progress, with a progress Note ------------------------------------

MATCH (pl:Plan {unique_id: "6661e1d8bba7481b8b7ba361540fff59"})
SET pl.plan_status = "In Progress", pl.completed_date = null;

MERGE (n:Note {name: "SFBRN review matrix version 3 published (2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = true,
              n.content = "As of 2026-11-30 the SFBRN review matrix, version 3, exists in three forms. review-matrix.js holds the rules. The review matrix tester at https://dprc-server.ad.sfsu.edu/ati/reports/public/review-matrix/ runs those rules in a browser. The SFBRN Accessible Procurement Rubric document, built 2026-11-29 from review-matrix.js, states the rules in prose and cites the law and policy behind each final decision. The rubric document is posted on the SFSU ATI SharePoint site. The plan stays In Progress because ATI reviewers do not yet apply the matrix to requisitions in the SFBRN CSUBuy review.";

MATCH (pl:Plan {unique_id: "6661e1d8bba7481b8b7ba361540fff59"})
MATCH (n:Note {name: "SFBRN review matrix version 3 published (2026-11-30)"})
MERGE (pl)-[:progress_documented_by]->(n);

MATCH (n:Note {name: "SFBRN review matrix version 3 published (2026-11-30)"})
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);
