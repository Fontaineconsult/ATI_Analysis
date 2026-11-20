// ingest_2026_11_16_ssu_ati_meeting_1104.cypher
//
// Source: MeetingMinutes "SSU ATI Meeting 11/4"
//         unique_id a7223200922946d1ba60f211c219ad09, meeting_date 2026-11-04,
//         minutes_under_plan -> 2025-2026-ssu-ins. Zoom AI summary with little detail.
// Ingested by: Daniel Fontaine. Manifest v2 approved 2026-11-16.
//
// Identity resolutions (existing): "Sandy" -> Sandra Ayala, "John" -> John Lynch,
// "Brent" -> Brent Boyer, "Steve" -> Steve Higginbotham, "Kyle" -> Kyle Falbo,
// "Noelia" -> Noelia Franzen, "Youngmin Chun, Kinesiology" -> Youngmin Chun,
// "Kim Hester Williams" -> Kim D. Hester Williams. Kelly Estrada and Laura Petacolas
// (ATLAS grant) are not in the graph and get no node.
//
// Judgment calls (user decisions applied):
//   Tim Hensel's participated_in edge removed: the summary says he was out sick.
//   Query 5c7d79d9 (Sonoma President Report) settled: Daniel Fontaine prepares the report.
//   Brent Boyer retires in December 2026. His answerable_by edges on Queries 19640e8e and
//   32de75a0 are left as they are.
//   User asked to down-route: only clearly stated facts become Notes. No concerns, plans,
//   queries, recommendations, implementations or tools. The online-course mandate gap is a
//   Note on 6.4-ins-ssu, not a Concern. Dropped: newsletter, poster and Synthesia video,
//   publisher-accessibility questions, faculty workload, MathPix and the math proposal,
//   AI-support document, astronomy lab case, STEM demo, AI luncheons, ATLAS grant,
//   cloud license, logistics.

// ---------------------------------------------------------------- attendance
MATCH (mm:MeetingMinutes {unique_id: "a7223200922946d1ba60f211c219ad09"})
MATCH (p:Person) WHERE p.unique_id IN [
  "a2489c1708664881b0f7a9912b2c7ca6", "9730d066fe4d4248bc6b49eae58b4374",
  "37141e1f605f45399af3ea591e4df7b6", "706045e5eb7348c789189c7b5490538a"]
MERGE (p)-[:participated_in]->(mm);

MATCH (tim:Person {unique_id: "dd4d0e0da2ce4334863611a95ffc4d93"})-[r:participated_in]->(mm:MeetingMinutes {unique_id: "a7223200922946d1ba60f211c219ad09"})
DELETE r;

// ---------------------------------------------------------------- settle query
MATCH (q:Query {unique_id: "5c7d79d99e814baab24845de51371252"})
MATCH (daniel:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
SET q.status = "settled", q.date_settled = date("2026-11-16"),
    q.answer = "No. Daniel Fontaine prepares the annual report for Sonoma State."
MERGE (q)-[:query_settled_by]->(daniel);

// ---------------------------------------------------------------- notes (YSE + minutes + implementation)
UNWIND [
  {name: "ctet-remediation-term-count-nov-2026-yse:2025-2026-6.8-ins-ssu-3b7e91c4", yse: "2025-2026-6.8-ins-ssu", impl: "5b1a33b0-1170-43d0-8f44-f9ac9dba3920",
   content: "John Lynch reported 40 courses remediated this term as of 2026-11-04, with 9 in progress and 7 in queue."},
  {name: "aparc-online-course-no-mandate-nov-2026-yse:2025-2026-6.4-ins-ssu-8d2a5f60", yse: "2025-2026-6.4-ins-ssu", impl: "882113e416694f5896f77a93f2bd57f6",
   content: "APARC recommended that online courses be accessible. No formal mandate or enforcement process exists."},
  {name: "verbit-human-captioning-followup-nov-2026-yse:2025-2026-5.11-ins-ssu-c41f07a9", yse: "2025-2026-5.11-ins-ssu", impl: "d7dd9e13-a049-44b3-a4b2-f0b48c7c47c9",
   content: "Brent Boyer is to meet Verbit again about its revised contracts for human captioning. Brent Boyer retires in December 2026."},
  {name: "digital-textbook-adoption-increase-nov-2026-yse:2025-2026-1.6-ins-ssu-5e9b2d38", yse: "2025-2026-1.6-ins-ssu", impl: "d3476faa88b44e588dd6b44004f05063",
   content: "Steve Higginbotham reported a 33 percent increase in faculty choosing digital textbook options through Canvas."}
] AS row
MATCH (y:YearSuccessEvidence {year_identifier: row.yse})
MATCH (mm:MeetingMinutes {unique_id: "a7223200922946d1ba60f211c219ad09"})
MATCH (daniel:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MATCH (i {unique_id: row.impl})
MERGE (n:Note {name: row.name})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""), n.content = row.content, n.date_created = date("2026-11-16"), n.include_in_report = false, n.depreciated = false
MERGE (y)-[:has_note]->(n)
MERGE (mm)-[:has_note]->(n)
MERGE (n)-[:created_by]->(daniel)
MERGE (i)-[d:is_documented_by]->(n)
ON CREATE SET d.added_date = date("2026-11-16"), d.modified_date = date("2026-11-16"),
              d.included_in_years = [], d.excluded_from_years = ["2025-2026"];

// ---------------------------------------------------------------- stamp
MATCH (mm:MeetingMinutes {unique_id: "a7223200922946d1ba60f211c219ad09"})
SET mm.ontology_ingested = true, mm.ontology_ingest_date = date("2026-11-16"),
  mm.ontology_ingest_note = "4 participants added (Youngmin Chun, Kim D. Hester Williams, Kyle Falbo, Noelia Franzen), Tim Hensel removed (out sick), 4 notes each on an implementation (CTET remediation count, APARC no mandate, Verbit human captioning, digital textbook adoption), 1 of 15 open SSU queries settled (President Report). Down-routed at the user's request: the summary carries little detail.";
