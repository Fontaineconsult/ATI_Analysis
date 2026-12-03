// =====================================================================================
// curate_2026_11_30_csueb_pro_9_held_defined.cypher
// Date: 2026-11-30
//
// WHY
// While filling the CSU report, Daniel Fontaine decided that 2025-2026-9.1-pro-csueb and
// 9.2-pro-csueb stay at Defined, after a proposal to lower 9.1 to Initiated. Both were
// lowered from Established earlier today. This file records the reasoning as a Note on
// each entry. No status or summary changes.
// =====================================================================================

UNWIND [
  {y: "2025-2026-9.1-pro-csueb",
   why: "The status holds at Defined (Daniel Fontaine, 2026-11-30). Designated approvers review every procurement success indicator in the ATI database before the campus submits its report, a common practice with named roles. The review checks evidence, not an ATI Procurement Plan, and no steering committee approves a procurement plan, so the entry does not reach Established."},
  {y: "2025-2026-9.2-pro-csueb",
   why: "The status holds at Defined (Daniel Fontaine, 2026-11-30). The SFBRN Procurement Working Group met five times from September to November 2026 and adopted shared review rules, a common practice of coordination across the three campuses. No annual procurement plan exists for the group to revise, so the entry does not reach Established."}
] AS c
MATCH (y:YearSuccessEvidence {year_identifier: c.y})-[:status_is]->(:StatusLevel {status_level: "Defined"})
MERGE (n:Note {name: "Status held at Defined (" + c.y + ", 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false
SET n.content = c.why
MERGE (y)-[:has_note]->(n)
WITH n
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);
