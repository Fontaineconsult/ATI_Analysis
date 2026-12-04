// Sonoma State 2025-2026 President's Summary Report: one suggestion settled.
// Daniel Fontaine confirmed on 2026-12-03 that Sonoma State has no manual evaluation, so
// the idea no longer asks whether the Tech For All evaluation reached the campus.
// Same section and slug, so the MERGE lands on the existing node. The source set is unchanged.
// Twin of create_report_suggestion (queries/committees/create.py).
UNWIND [
  {section: "web.testing", slug: "no-manual-evaluation",
   idea: "No manual evaluation of a Sonoma State site was done in 2025-26. A manual evaluation procedure is the next step (1.6-web).",
   basis: "Confirmed by Daniel Fontaine on December 3, 2026.",
   sources: ["99713ddf-ccd5-4019-8d63-61ed5baf7921"]}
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
MATCH (n:YearSuccessEvidence)
WHERE n.unique_id IN row.sources
MERGE (s)-[:drawn_from]->(n);
