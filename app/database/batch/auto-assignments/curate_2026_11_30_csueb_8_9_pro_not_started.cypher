// =====================================================================================
// curate_2026_11_30_csueb_8_9_pro_not_started.cypher
// Date: 2026-11-30
//
// WHY
// Same decision as 8.8 (curate_2026_11_30_csueb_8_8_pro_not_started.cypher). Daniel
// Fontaine lowered 8.8 because CSU East Bay keeps no tracker or metric of its own. The
// 8.9 count of 249 approvals comes from the same one-time CSUBuy search run for this
// report on 2026-11-30, so 8.9 moves from Established to Not Started on the same ground.
// The 2025-2026 Metric stays as a baseline and leaves the report.
// =====================================================================================

MATCH (i:Tracking {unique_id: "a6e199d176fd46e2b6cb1df572cebd1a"})-[r:is_evidence_for]->(:YearSuccessEvidence {year_identifier: "2025-2026-8.9-pro-csueb"})
SET r.strength = 1, r.control = "external",
    r.rationale = "The tracking holds one CSUBuy search, run on 2026-11-30 for this report, that found 249 requisitions Margaret Price and Jonathan Hale approved from July 2025 to June 2026. CSUBuy does not record which approval step a reviewer completed. CSU East Bay keeps no tracker or metric of its own, and no process repeats the count.";

MATCH (m:Metric {unique_id: "0eee723356fd4674816f09e74bf6dd5f"})
SET m.include_in_report = false;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-8.9-pro-csueb"})-[s:status_is]->(:StatusLevel {status_level: "Established"})
MATCH (sl:StatusLevel {status_level: "Not Started"})
DELETE s
MERGE (y)-[:status_is]->(sl)
MERGE (n:Note {name: "Status changed to Not Started (2025-2026-8.9-pro-csueb, 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false,
              n.content = "Status changed from Established to Not Started (Daniel Fontaine, 2026-11-30, same decision as 8.8). CSU East Bay keeps no tracker or metric of its own for ICT reviews. The 249 count in the graph comes from one CSUBuy search run for this report, not from a campus practice."
MERGE (y)-[:has_note]->(n)
WITH n
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-8.9-pro-csueb"})
SET y.admin_review_description = "CSU East Bay keeps no tracker or metric of its own for ICT reviews. A single search of CSUBuy, the CSU purchasing system, run in November 2026 for this report found 249 requisitions that Margaret Price and Jonathan Hale approved from July 2025 to June 2026, and CSUBuy does not record which of those approvals were accessibility reviews. The status for 2025-2026 is Not Started because CSU East Bay has no process that counts its ICT reviews, but CSUBuy holds the records a count would draw on.";
