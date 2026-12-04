// CSUBuy review counts reworded, and SFBRN procurement links set to internal control.
// Date: 2026-12-03. Decisions by Daniel Fontaine the same day, during the Sonoma State
// President's Summary Report work.
//
// Why
//   - The three "Total CSUBuy ICT Reviews" metrics and the CSU East Bay report text said
//     "CSUBuy does not record the approval step" (or "which of those approvals were
//     accessibility reviews"). Daniel Fontaine said that statement is not true. The counts
//     are completed accessibility reviews, on the assumption that an ICT review in CSUBuy is
//     an accessibility review. SFBRN is still working out how to pull the right data, so the
//     new wording states the assumption.
//   - SFBRN implementations are internal to the three campuses. The Impact Matrix links were
//     already internal (Sonoma State was changed in curate_2026_12_03_ssu_pro_rectify.cypher).
//     This file does the same for the other three shared implementations.
//
// Sections
//   1. Metric descriptions: SSU, CSUEB and SFSU Total CSUBuy ICT Reviews.
//   2. CSU East Bay report, Procurement milestones: the same sentence.
//   3. control external -> internal on the 2025-2026 procurement links of the Review
//      Procedure, the TAAP Authoring Process and the Service Catalog Routing (12 links).
//   4. Two Sonoma State report suggestions reworded to match.
//
// What this run deliberately did not do
//   - It did not change the counts (299, 249, 70). Only the wording around them.
//   - It did not touch the 24 links from the same three implementations to instructional
//     materials and web indicators, which are also external. The decision was made in a
//     procurement pass, and instructional materials is held by each campus.
//   - It did not rate the unrated SF State links. That happens when SF State is finalized.
//   - It did not rename the Plan "SFBRN: Draft the official VPAT Review Procedure". The
//     reports call the document the ACR Review Procedure.

// 1. Metric descriptions.
UNWIND [
  {id: "f91f9dc966b64b68b16b39b01f03dbef",
   text: "Sara Marquez completed 299 accessibility reviews of Sonoma State requisitions in CSUBuy in 2025-2026, 287 for the campus and 12 for auxiliary units. The count is the requisitions she approved in CSUBuy. It treats every ICT review as an accessibility review, because SFBRN cannot yet pull an exact figure from CSUBuy."},
  {id: "0eee723356fd4674816f09e74bf6dd5f",
   text: "Margaret Price and Jonathan Hale completed 249 accessibility reviews of CSU East Bay requisitions in CSUBuy in 2025-2026. The count is the requisitions they approved in CSUBuy. It treats every ICT review as an accessibility review, because SFBRN cannot yet pull an exact figure from CSUBuy."},
  {id: "0c5f7ffd2f9f441fbaac7f4ff35677a9",
   text: "Mantasha Lakdawala completed 70 accessibility reviews of SF State requisitions in CSUBuy in 2025-2026, 67 for the campus and 3 for the University Corporation. The count is the requisitions she approved in CSUBuy. It treats every ICT review as an accessibility review, because SFBRN cannot yet pull an exact figure from CSUBuy."}
] AS row
MATCH (m:Metric {unique_id: row.id})
SET m.description = row.text;

// 2. CSU East Bay report, Procurement milestones. Twin of save_presidents_summary_text
//    (queries/committees/update.py), which writes milestones_narrative and nothing else.
MATCH (s:PriorityAreaSummary {summary_identifier: "2025-2026-csueb-psr-pro"})
WHERE s.milestones_narrative CONTAINS "Margaret Price and Jonathan Hale approved 249 requisitions. CSUBuy does not record which of those approvals were accessibility reviews."
SET s.milestones_narrative = replace(s.milestones_narrative,
      "Margaret Price and Jonathan Hale approved 249 requisitions. CSUBuy does not record which of those approvals were accessibility reviews.",
      "Margaret Price and Jonathan Hale completed 249 accessibility reviews. The count treats every ICT review in CSUBuy as an accessibility review, because SFBRN cannot yet pull an exact figure.");

// 3. SFBRN procurement links: control external -> internal, all three campuses, 2025-2026.
MATCH (i)-[e:is_evidence_for]->(y:YearSuccessEvidence)
WHERE i.title IN ["SFBRN CSUBuy IT Accessibility Review Procedure",
                  "SFBRN TAAP Authoring Process",
                  "SFBRN Service Catalog Routing for Accessibility"]
  AND y.year_identifier STARTS WITH "2025-2026-"
  AND y.year_identifier CONTAINS "-pro-"
  AND e.control = "external"
SET e.control = "internal";

// 4. Sonoma State report suggestions. Twin of create_report_suggestion
//    (queries/committees/create.py). Same section and slug, so each lands on its node.
UNWIND [
  {section: "pro.milestones", slug: "csubuy-volume",
   idea: "205 IT Request purchases completed of 357 submitted. Sara Marquez completed 299 accessibility reviews.",
   basis: "The 299 counts the requisitions she approved in CSUBuy and treats every ICT review as an accessibility review. SFBRN cannot yet pull an exact figure.",
   sources: ["161708ac127547a89a71d5a801f94c5d", "f91f9dc966b64b68b16b39b01f03dbef"]},
  {section: "pro.priorities", slug: "1-11-pro-vpat-procedure",
   idea: "1.11-pro: publish the official ACR Review Procedure, with a path for urgent requests.",
   basis: "The plan behind it is titled \"SFBRN: Draft the official VPAT Review Procedure\". The reports call the document the ACR Review Procedure.",
   sources: ["bc58694847514ea2a18a751e201b3938", "d6a7075b-6a18-4e89-80ea-bb78e0c979e0"]}
] AS row
MATCH (r:PresidentsSummaryReport {report_identifier: "2025-2026-ssu-psr"})
MATCH (s:ReportSuggestion {suggestion_identifier: r.report_identifier + "--" + row.section + "--" + row.slug})
SET s.idea = row.idea,
    s.basis = row.basis,
    s.date_generated = date()
WITH s, row
OPTIONAL MATCH (s)-[stale:drawn_from]->(old)
WHERE NOT old.unique_id IN row.sources
DELETE stale
WITH DISTINCT s, row
MATCH (n:Plan|Accomplishment|YearSuccessEvidence|SuccessIndicator|Concern|Recommendation|Query|Metric|Tracking|MeetingMinutes|Note)
WHERE n.unique_id IN row.sources
MERGE (s)-[:drawn_from]->(n);
