// =====================================================================================
// curate_2026_11_30_csueb_8_8_8_9_pro_defined.cypher
// Date: 2026-11-30
//
// WHY
// Corrects curate_2026_11_30_csueb_8_8_pro_not_started.cypher and
// curate_2026_11_30_csueb_8_9_pro_not_started.cypher. Those files lowered 8.8 and 8.9 to
// Not Started on the premise that CSU East Bay had no tracker or metric. The premise was
// wrong: the CSUEB Total CSUBuy ICT Purchases and Reviews trackers hold the 2025-2026
// counts. Daniel Fontaine set both entries to Defined: the trackers hold the counts, but
// no CSUBuy report is on file to submit with the CSU report, so they cannot be
// Established.
//
// WHAT
// - Status Not Started -> Defined on both, guarded, with a Note.
// - Metrics back in the report (include_in_report = true).
// - Links re-rated with rationales that describe the trackers as trackers.
// - New summaries replacing the false "keeps no tracker" text.
// =====================================================================================

UNWIND [
  {y: "2025-2026-8.8-pro-csueb", t: "a5130b342c9d4984b1004414632fb303", m: "7a412062a50d4aa4b24f1c2eff0fb664", s: 3,
   r: "The CSUEB Total CSUBuy ICT Purchases tracker holds the 2025-2026 count as a Metric, 144 IT Request purchases completed from July 2025 to June 2026 out of 197 submitted, taken from CSUBuy. The count is the total the indicator asks for. No CSUBuy report is on file to evidence the count.",
   sum: "The CSUEB Total CSUBuy ICT Purchases tracker in the ATI database records 144 IT Request purchases that CSU East Bay completed in CSUBuy, the CSU purchasing system, from July 2025 to June 2026, out of 197 IT Requests submitted. The status for 2025-2026 is Defined because CSU East Bay's ICT purchases are counted in a tracker, but no CSUBuy report is on file to evidence the count."},
  {y: "2025-2026-8.9-pro-csueb", t: "a6e199d176fd46e2b6cb1df572cebd1a", m: "0eee723356fd4674816f09e74bf6dd5f", s: 2,
   r: "The CSUEB Total CSUBuy ICT Reviews tracker holds the 2025-2026 count as a Metric, 249 requisitions Margaret Price and Jonathan Hale approved in CSUBuy from July 2025 to June 2026. CSUBuy does not record which approval step a reviewer completed, so the count can include approvals other than accessibility reviews. No CSUBuy report is on file to evidence the count.",
   sum: "The CSUEB Total CSUBuy ICT Reviews tracker in the ATI database records 249 CSU East Bay requisitions that Margaret Price and Jonathan Hale approved in CSUBuy, the CSU purchasing system, from July 2025 to June 2026. CSUBuy does not record which approval step a reviewer completed, so the count can include approvals other than accessibility reviews. The status for 2025-2026 is Defined because CSU East Bay's ICT reviews are counted in a tracker, but no CSUBuy report is on file to evidence the count."}
] AS c
MATCH (i:Tracking {unique_id: c.t})-[r:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: c.y})
MATCH (m:Metric {unique_id: c.m})
SET r.strength = c.s, r.control = "external", r.rationale = c.r,
    m.include_in_report = true,
    y.admin_review_description = c.sum
WITH y, c
MATCH (y)-[s:status_is]->(:StatusLevel {status_level: "Not Started"})
MATCH (sl:StatusLevel {status_level: "Defined"})
DELETE s
MERGE (y)-[:status_is]->(sl)
MERGE (n:Note {name: "Status changed to Defined (" + c.y + ", 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false,
              n.content = "Status changed from Not Started to Defined (Daniel Fontaine, 2026-11-30). The earlier change to Not Started rested on the wrong premise that CSU East Bay had no tracker. The CSUBuy tracker holds the 2025-2026 count, but no CSUBuy report is on file to submit, so the entry is Defined, not Established."
MERGE (y)-[:has_note]->(n)
WITH n
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);

// Correct the two Not Started notes so they no longer state the false premise as fact.
MATCH (n:Note) WHERE n.name IN ["Status changed to Not Started (2025-2026-8.8-pro-csueb, 2026-11-30)",
                                "Status changed to Not Started (2025-2026-8.9-pro-csueb, 2026-11-30)"]
SET n.content = n.content + " Superseded the same day: the premise was wrong, since the CSUBuy tracker and metric exist. The entry was set to Defined.";
