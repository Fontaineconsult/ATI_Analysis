// CSU East Bay 2025-2026 President's Summary Report: Web automated and manual testing text.
// Twin of save_presidents_summary_text (areas.web.testing -> testing_statement).
// Sources: Metric 2025-2026_popetech_csueb_homepage_2026-12-01, Metric 2025-2026_popetech_csueb_2026-10-12,
// Plan "CSUEB: Replace the public PDFs on CSU East Bay sites with the remediated versions",
// Plan "CSUEB: Write the manual accessibility evaluation procedure for CSU East Bay websites".
MATCH (:PresidentsSummaryReport {report_identifier: '2025-2026-csueb-psr'})-[:has_priority_area_summary]->(a:PriorityAreaSummary {summary_identifier: '2025-2026-csueb-psr-web'})
SET a.testing_statement = 'The homepage, csueastbay.edu, does not pass automated testing. Pope Tech (WAVE) found 17 errors on December 1, 2026: 13 very low contrast and 4 links to inaccessible PDFs.
We have no data for website templates or high-traffic pages.
Across all campus sites, 47,845 of 55,794 errors (October 12, 2026) are links to inaccessible PDFs.
No manual evaluation was done in 2025-26.
Remediated PDFs will replace the originals once the swap procedure is written. A manual evaluation procedure is a priority for next year (1.6-web).';
