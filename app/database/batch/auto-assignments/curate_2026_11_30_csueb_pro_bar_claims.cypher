// =====================================================================================
// curate_2026_11_30_csueb_pro_bar_claims.cypher
// Date: 2026-11-30
//
// WHY
// Claim pass for the 2025-2026 procurement status review at csueb, sfsu and ssu. Four
// procurement indicators carry a companion bar (1.3, 1.4, 1.9, 4.6), and none of their
// twelve entries held a single claim. This file records the claims the live work plainly
// delivers.
//
// CLAIMS
//   1.3-pro-csueb  CSUEB VPAT Analysis Tool  evidence:1.3-pro:established:3 (Procedures)
//   1.4-pro-csueb  CSUEB VPAT Analysis Tool  evidence:1.4-pro:established:3 (Procedures)
// The tool is CSU East Bay's documented, operating impact rating. Reviewers complete it
// during each eREC review, and its 42 criteria in five dimensions set the impact level
// that decides how much review a request receives.
//
// WHAT THIS RUN DOES NOT CLAIM (Partial, so no claim)
// - SFBRN Impact Matrix on any bar element. The rubric document defines the criteria,
//   but ATI reviewers do not yet apply the matrix to requisitions in P2P (plan note,
//   2026-11-30).
// - SFBRN TAAP Authoring Process on 4.6 Procedures or Output. Templates and the Completed
//   TAAPs Folder exist, but Daniel Fontaine recorded in September 2026 that the workflow
//   is not formally locked down, and no record shows TAAPs are logged with accessible
//   copies.
// - Any Position or Budget element. Only Daniel Fontaine has a procurement role recorded
//   in a position description.
// - Nothing on 1.9 at any campus.
// =====================================================================================

MATCH (i:Service {unique_id: "aa78228de0774508979ded52101a14bb"})-[r:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-1.3-pro-csueb"})-[:tracks]->(si)
WITH r, si, ["evidence:1.3-pro:established:3"] AS hs
WHERE all(h IN hs WHERE EXISTS { (si)-[:has_evidence_requirement]->(:EvidenceRequirement {handle: h}) })
SET r.satisfies = hs;

MATCH (i:Service {unique_id: "aa78228de0774508979ded52101a14bb"})-[r:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-1.4-pro-csueb"})-[:tracks]->(si)
WITH r, si, ["evidence:1.4-pro:established:3"] AS hs
WHERE all(h IN hs WHERE EXISTS { (si)-[:has_evidence_requirement]->(:EvidenceRequirement {handle: h}) })
SET r.satisfies = hs;
