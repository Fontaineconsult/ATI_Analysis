// =====================================================================================
// curate_2026_11_30_csueb_1_7_pro_initiated.cypher
// Date: 2026-11-30
//
// WHY
// Daniel Fontaine reviewed 2025-2026-1.7-pro-csueb while filling the CSU report. The
// Established status rested only on three March 2026 notes restating the P-card Policy.
// No copy of the policy is on file, the policy page no longer exists, and the CSUEB Pcard
// Purchase Process no longer exists. Notes never raise a grade to Established. Daniel
// regraded the entry to Initiated.
//
// WHAT
// - Retire "Pcard Purchase Process" (d3bb70ba8a8747cca138ed3f814e60f4) in the shape
//   retire_implementation writes, and remove its 2026-2027 evidence link.
// - Status Established -> Initiated, guarded to the recorded level, with a Note.
// - New Evidence Summary.
// The administrative review stays complete, since Daniel approved the change.
//
// NOT DONE
// - The "CSUEB P-card Policy" implementation is left as is. P-card purchasing moved to
//   SFBRN in October 2026 and the policy is due for review.
// =====================================================================================

MATCH (i:Process {unique_id: "d3bb70ba8a8747cca138ed3f814e60f4"})
SET i.retired = true,
    i.retired_date = date("2026-11-30"),
    i.retired_note = "Retired 2026-11-30. The CSU East Bay P-card purchase process no longer exists. P-card purchasing moved to SFBRN in October 2026.";

MATCH (i:Process {unique_id: "d3bb70ba8a8747cca138ed3f814e60f4"})-[r:is_evidence_for]->(y:YearSuccessEvidence)
WHERE y.year_identifier STARTS WITH "2026-2027-"
DELETE r;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.7-pro-csueb"})-[s:status_is]->(:StatusLevel {status_level: "Established"})
MATCH (sl:StatusLevel {status_level: "Initiated"})
DELETE s
MERGE (y)-[:status_is]->(sl)
MERGE (n:Note {name: "Status changed to Initiated (2025-2026-1.7-pro-csueb, 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false,
              n.content = "Status changed from Established to Initiated. The Established status rested only on notes restating the P-card Policy. No copy of the policy is on file, its page no longer exists, and the CSU East Bay P-card purchase process no longer exists. Notes never raise a grade to Established (Daniel Fontaine, 2026-11-30)."
MERGE (y)-[:has_note]->(n)
WITH n
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.7-pro-csueb"})
SET y.admin_review_description = "CSU East Bay staff reported in March 2026 that the campus P-card Policy prohibits buying computers, software or software subscriptions on a purchase card. No copy of the policy is on file, and the P-card purchase process the policy described no longer exists. In October 2026 P-card purchasing moved to SFBRN, the shared procurement accessibility review group for CSU East Bay, SF State and Sonoma State, and the policies are due for review. The status for 2025-2026 is Initiated because CSU East Bay staff report a rule that keeps technology off the purchase card, but no documented process routes purchase card purchases to a Section 508 evaluation.";
