// =====================================================================================
// curate_2026_11_30_pro_1_10_1_11_defined.cypher
// Date: 2026-11-30
//
// WHY
// Daniel Fontaine reviewed 1.10 and 1.11 while filling the CSU report and approved:
// - 2025-2026-1.10-pro-csueb Established -> Defined. The contact page shows contacts
//   exist. No written procedure says who answers the inquiries, and no position
//   description assigns the work. This matches SSU and SF State 1.10.
// - 2025-2026-1.11-pro-csueb and -ssu Established -> Defined. Authority rested on job
//   titles and meeting testimony. No position description or organization chart is on
//   file. Notes never raise a grade to Established.
// - 2025-2026-1.11-pro-sfsu holds at Established. The Accessible Procurement Analyst
//   Position Description (Box) assigns the review to Mantasha Lakdawala, and Daniel
//   Fontaine's position description covers procurement review.
//
// Every is_evidence_for link on these four entries now carries strength, control and a
// rationale saying how the work answers the indicator. 1.11 at all three campuses gains
// a link to the SFBRN CSUBuy IT Accessibility Review Procedure, which assigns the
// accessibility review step in each requisition to named reviewers. Mantasha Lakdawala
// gains holds_role procurement-team with in_position_description = true, from her
// position description.
//
// Status changes are guarded to the recorded level and carry a Note. The administrative
// review stays complete, since Daniel approved the changes.
// =====================================================================================

// ---- link ratings ------------------------------------------------------------------

MATCH (i {unique_id: "86d96d17d43d44cd84c0c637265abd23"})-[r:is_evidence_for]->(:YearSuccessEvidence {year_identifier: "2025-2026-1.10-pro-csueb"})
SET r.strength = 3, r.control = "internal",
    r.rationale = "The CSU East Bay ATI procurement page names vpat@csueastbay.edu for accessibility review and iso-review@csueastbay.edu for information security, for requesters and vendors alike, and gives a form for reporting a barrier in an ICT product. The page is how the campus tells vendors and campus members whom to contact. No written procedure says who answers the mailboxes or how.";

MATCH (i {unique_id: "4cf87109182242358b116283dd2fb1b7"})-[r:is_evidence_for]->(:YearSuccessEvidence {year_identifier: "2025-2026-1.10-pro-csueb"})
SET r.strength = 2, r.control = "external",
    r.rationale = "Campus members request accessibility help through the SFBRN service catalog, which routes the request to the shared review team. The catalog answers the campus member half of the indicator. Vendors do not use the catalog, and SFBRN runs the catalog, not the campus.";

MATCH (i {unique_id: "86d96d17d43d44cd84c0c637265abd23"})-[r:is_evidence_for]->(:YearSuccessEvidence {year_identifier: "2025-2026-1.11-pro-csueb"})
SET r.strength = 1, r.control = "internal",
    r.rationale = "The guidance tells requesters that the review team completes an analysis on each ICT request, which shows that a team holds the accessibility review. The captured page names no person or body with authority over the ICT procurement process.";

MATCH (i:Procedure {unique_id: "f8e96ec87cb24b4cad8667483f7a5564"})
UNWIND ["2025-2026-1.11-pro-csueb", "2025-2026-1.11-pro-sfsu", "2025-2026-1.11-pro-ssu"] AS yid
MATCH (y:YearSuccessEvidence {year_identifier: yid})
MERGE (i)-[r:is_evidence_for]->(y)
SET r.strength = 2, r.control = "external",
    r.rationale = "The IT Accessibility Review Procedure v1.0 (July 2026), owned by Amanda McGowan, assigns the accessibility review step in each CSUBuy requisition to the SFBRN reviewers, Jonathan Hale and Margaret Price for CSU East Bay, Mantasha Lakdawala for SF State and Sara Marquez for Sonoma State. The procedure assigns responsibility for the accessibility step. Authority over the ICT procurement process as a whole rests with Procurement, which the procedure does not document.";

// ---- position description at SF State ------------------------------------------------

MATCH (p:Person {unique_id: "a7c3290c-5abb-45f1-ba95-115345d23643"})
MATCH (role:Role {unique_id: "67c74a9c4e7a4511ab71892cb3680c4b"})
MERGE (p)-[h:holds_role]->(role)
ON CREATE SET h.added_date = date("2026-11-30")
SET h.in_position_description = true;

// ---- status changes ------------------------------------------------------------------

UNWIND [
  {y: "2025-2026-1.10-pro-csueb", why: "The CSU East Bay contact page shows that contacts exist, which is a documented common practice. No written procedure says who answers the inquiries or how, and no position description assigns the work. Sonoma State and SF State 1.10 are Defined on the same kind of evidence."},
  {y: "2025-2026-1.11-pro-csueb", why: "Authority rested on job titles and the November 12 minutes. The SFBRN review procedure assigns the accessibility step to named reviewers, but no position description or organization chart on file assigns authority for the ICT procurement process. Notes never raise a grade to Established."},
  {y: "2025-2026-1.11-pro-ssu", why: "Authority rested on job titles and one March 2026 note. The SFBRN review procedure assigns the accessibility step to Sara Marquez, but no position description or organization chart on file assigns authority for the ICT procurement process. Notes never raise a grade to Established."}
] AS c
MATCH (y:YearSuccessEvidence {year_identifier: c.y})-[s:status_is]->(:StatusLevel {status_level: "Established"})
MATCH (sl:StatusLevel {status_level: "Defined"})
DELETE s
MERGE (y)-[:status_is]->(sl)
MERGE (n:Note {name: "Status changed to Defined (" + c.y + ", 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false,
              n.content = "Status changed from Established to Defined (Daniel Fontaine, 2026-11-30). " + c.why
MERGE (y)-[:has_note]->(n)
WITH n
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);

// ---- summaries -----------------------------------------------------------------------

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.10-pro-csueb"})
SET y.admin_review_description = "CSU East Bay's ATI procurement page, last updated in December 2025, tells requesters and vendors to write to vpat@csueastbay.edu about accessibility review and to iso-review@csueastbay.edu about information security, and gives a form for reporting an accessibility barrier in an ICT product. Campus members can also request help through the service catalog of SFBRN, the shared procurement accessibility review group for CSU East Bay, SF State and Sonoma State. The status for 2025-2026 is Defined because CSU East Bay publishes contacts for vendors and requesters, but no written procedure says who answers those inquiries or how, and no position description assigns the work.";

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.11-pro-csueb"})
SET y.admin_review_description = "Jenifer Barnett, Senior Director of Procurement and Accounts Payable, holds authority over the procurement process for CSU East Bay. The IT Accessibility Review Procedure of SFBRN, the shared procurement accessibility review group for CSU East Bay, SF State and Sonoma State, assigns the accessibility review step in each CSUBuy requisition to Jonathan Hale and Margaret Price for CSU East Bay. Amanda McGowan stated in November 2026 that the ATI review team reports to her as Deputy CIO. The status for 2025-2026 is Defined because a written procedure assigns the accessibility review to named reviewers, but no position description or organization chart on file assigns authority for the ICT procurement process.";

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.11-pro-ssu"})
SET y.admin_review_description = "Jenifer Barnett, Senior Director of Procurement and Accounts Payable, holds authority over the procurement process for Sonoma State, and the campus Contract Manager assigns ICT requisitions to Procurement buyers. The IT Accessibility Review Procedure of SFBRN, the shared procurement accessibility review group for CSU East Bay, SF State and Sonoma State, assigns the accessibility review step in each CSUBuy requisition to Sara Marquez for Sonoma State. The status for 2025-2026 is Defined because a written procedure assigns the accessibility review to a named reviewer, but no position description or organization chart on file assigns authority for the ICT procurement process.";
