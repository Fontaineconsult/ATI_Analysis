// =====================================================================================
// curate_2026_11_30_csueb_8_8_pro_not_started.cypher
// Date: 2026-11-30
//
// WHY
// While filling the CSU report, Daniel Fontaine lowered 2025-2026-8.8-pro-csueb from
// Established to Not Started: CSU East Bay keeps no tracker or metric of its own for ICT
// purchases. The Tracking node and the 144 count in the graph come from one CSUBuy search
// run for this report on 2026-11-30, not from a campus practice.
//
// WHAT
// - Status Established -> Not Started, guarded, with a Note.
// - The evidence link is rated 1 with a rationale saying the count is a one-time search.
// - The 2025-2026 Metric stays as a baseline but leaves the report (include_in_report =
//   false), so the report does not present a count the campus does not keep.
// - New Evidence Summary. The administrative review stays complete.
// =====================================================================================

MATCH (i:Tracking {unique_id: "a5130b342c9d4984b1004414632fb303"})-[r:is_evidence_for]->(:YearSuccessEvidence {year_identifier: "2025-2026-8.8-pro-csueb"})
SET r.strength = 1, r.control = "external",
    r.rationale = "The tracking holds one CSUBuy search, run on 2026-11-30 for this report, that found 144 IT Request purchases completed from July 2025 to June 2026 out of 197 submitted. CSU East Bay keeps no tracker or metric of its own, and no process repeats the count.";

MATCH (m:Metric {unique_id: "7a412062a50d4aa4b24f1c2eff0fb664"})
SET m.include_in_report = false;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-8.8-pro-csueb"})-[s:status_is]->(:StatusLevel {status_level: "Established"})
MATCH (sl:StatusLevel {status_level: "Not Started"})
DELETE s
MERGE (y)-[:status_is]->(sl)
MERGE (n:Note {name: "Status changed to Not Started (2025-2026-8.8-pro-csueb, 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false,
              n.content = "Status changed from Established to Not Started (Daniel Fontaine, 2026-11-30). CSU East Bay keeps no tracker or metric of its own for ICT purchases. The 144 count in the graph comes from one CSUBuy search run for this report, not from a campus practice."
MERGE (y)-[:has_note]->(n)
WITH n
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-8.8-pro-csueb"})
SET y.admin_review_description = "CSU East Bay keeps no tracker or metric of its own for ICT purchases. A single search of CSUBuy, the CSU purchasing system, run in November 2026 for this report found 144 IT Request purchases completed from July 2025 to June 2026, out of 197 submitted. The status for 2025-2026 is Not Started because CSU East Bay has no process that counts its ICT purchases, but CSUBuy holds the records a count would draw on.";
