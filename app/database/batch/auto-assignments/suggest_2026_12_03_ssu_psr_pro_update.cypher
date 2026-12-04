// Sonoma State 2025-2026 President's Summary Report: procurement suggestions corrected.
// Daniel Fontaine said on 2026-12-03 that the statement "CSUBuy does not record which
// approvals were accessibility reviews" is not true, so the csubuy-volume idea drops it.
// A new idea records the procurement working group meetings, which he asked to see as a
// milestone. Twin of create_report_suggestion (queries/committees/create.py).
UNWIND [
  {section: "pro.milestones", slug: "csubuy-volume",
   idea: "205 IT Request purchases completed of 357 submitted. Sara Marquez approved 299 requisitions at the accessibility review step.",
   basis: "The Metric description on SSU Total CSUBuy ICT Reviews still says CSUBuy does not record the approval step. Daniel Fontaine said on December 3, 2026 that the statement is not true. The description needs correcting.",
   sources: ["161708ac127547a89a71d5a801f94c5d", "f91f9dc966b64b68b16b39b01f03dbef"]},
  {section: "pro.milestones", slug: "working-group-meetings",
   idea: "The SFBRN Procurement Working Group met five times from September 16 to November 12, 2026. Sara Marquez attended all five for Sonoma State.",
   basis: "Meetings on September 16, October 1, October 14, October 28 and November 12. Each set of minutes lists Sara Marquez as present.",
   sources: ["3ac59862c2314fd7b2770967ae0f56fa", "ca05e1aad7c74794a2f5f8bd2e7d6873", "b17d8f0c39ed407cbccbc1e601dd12d3", "9d339f53d3564b4eaf096194d8bf6ac5", "57f6acd02bbe45db9e1444a76051a3ac"]}
] AS row
MATCH (r:PresidentsSummaryReport {report_identifier: "2025-2026-ssu-psr"})
MERGE (s:ReportSuggestion {suggestion_identifier: r.report_identifier + "--" + row.section + "--" + row.slug})
ON CREATE SET s.unique_id = replace(randomUUID(), "-", ""),
              s.section = row.section
SET s.idea = row.idea,
    s.basis = row.basis,
    s.date_generated = date()
MERGE (r)-[:has_suggestion]->(s)
WITH s, row
OPTIONAL MATCH (s)-[stale:drawn_from]->(old)
WHERE NOT old.unique_id IN row.sources
DELETE stale
WITH DISTINCT s, row
MATCH (n:Plan|Accomplishment|YearSuccessEvidence|SuccessIndicator|Concern|Recommendation|Query|Metric|Tracking|MeetingMinutes|Note)
WHERE n.unique_id IN row.sources
MERGE (s)-[:drawn_from]->(n);
