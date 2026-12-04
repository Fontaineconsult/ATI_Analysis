// Sonoma State 2025-2026 President's Summary Report: two suggestions corrected after the
// homepage scan was recorded as Metric 2025-2026_popetech_ssu_homepage_2026-12-01.
// Both said no homepage result was on record. Same section and slug, so each MERGE lands
// on the existing node. Twin of create_report_suggestion (queries/committees/create.py).
UNWIND [
  {section: "web.testing", slug: "no-homepage-result",
   idea: "The homepage, sonoma.edu, passes automated testing. Pope Tech (WAVE) found 0 errors on December 1, 2026, and 14 alerts that need human review. No result for templates or high-traffic pages is recorded.",
   basis: "The same scan covered 68 pages of www.sonoma.edu and found 6 errors on other pages: 3 links to untagged PDFs and 3 very low contrast.",
   sources: ["781c50f09011425bafe14066d09e37a5", "69ecb8c385bd49a5a2cac6a4fea5573e"]},
  {section: "executive_summary", slug: "concern-web-title-ii",
   idea: "Concern: the Title II deadline is April 26, 2027, and Sonoma State has no manual evaluation on record. The homepage passes automated testing, but the campus sites hold 19,924 errors. 26 of 38 web indicators are at Initiated.",
   basis: "The deadline is in the report template. The homepage result is from December 1, 2026 and the campus-wide count from October 12, 2026.",
   sources: ["99713ddf-ccd5-4019-8d63-61ed5baf7921", "7c58f2264ed946639515929edb567306", "781c50f09011425bafe14066d09e37a5"]}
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
