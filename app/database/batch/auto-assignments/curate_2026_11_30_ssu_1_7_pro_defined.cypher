// =====================================================================================
// curate_2026_11_30_ssu_1_7_pro_defined.cypher
// Date: 2026-11-30
//
// WHY
// Daniel Fontaine lowered 2025-2026-1.7-pro-ssu from Established to Defined while filling
// the CSU report. The prohibition on buying IT with a ProCard rests on a March 2026 note;
// the ProCard Handbook text is not on file to submit. P-card purchasing moved to SFBRN in
// October 2026 and the policies are due for review. Notes never raise a grade to
// Established. Approval kept.
// =====================================================================================

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.7-pro-ssu"})-[s:status_is]->(:StatusLevel {status_level: "Established"})
MATCH (sl:StatusLevel {status_level: "Defined"})
DELETE s
MERGE (y)-[:status_is]->(sl)
SET y.admin_review_description = "Sonoma State staff reported in March 2026 that the Procurement Card Handbook lists IT hardware and software as prohibited purchases and that all IT purchases go through Procurement, so the Technology Procurement Review applies. The Procurement forms, policies and procedures page links the handbook, but the handbook text is not on file. In October 2026 P-card purchasing moved to SFBRN, the shared procurement accessibility review group for CSU East Bay, SF State and Sonoma State, and the policies are due for review. The status for 2025-2026 is Defined because Sonoma State staff describe a common rule that routes technology purchases away from the purchase card, but no copy of the handbook is on file to evidence the rule."
MERGE (n:Note {name: "Status changed to Defined (2025-2026-1.7-pro-ssu, 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false
SET n.content = "Status changed from Established to Defined (Daniel Fontaine, 2026-11-30). The ProCard prohibition on IT purchases rests on a March 2026 note, and the handbook text is not on file to submit. P-card purchasing moved to SFBRN in October 2026 and the policies are due for review. Notes never raise a grade to Established."
MERGE (y)-[:has_note]->(n)
WITH n
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);
