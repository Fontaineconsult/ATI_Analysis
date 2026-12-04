// =====================================================================================
// CSU East Bay 2025-2026 instruction: re-rate Automated Verbit Captioning Activation.
// Status review follow-on to curate_2026_11_24_csueb_ins_rectify.cypher, 2026-11-24.
//
// The panopto-verbit-canvas repository was created on 2026-07-01, and the ScreenSteps
// guide updated on June 25, 2026 still told faculty to set the Verbit folder default
// themselves. Zach Oshri said on 2026-08-07 that the automation replaced a manual,
// per-course process. The nightly service therefore started at the end of the year and
// did not run during the 2025-2026 terms. Three 2025-2026 links rated it 2. This file
// lowers each to 1 and gives each a rationale that states the start date. The 5.11 review
// had already found the service out of year but kept the rating.
//
// Not touched: the 2025-2026 2.6-web link (web working group, outside this review).
// The service has no 2026-2027 links yet. Rate it fresh there.
// =====================================================================================

UNWIND [
  {y: "2025-2026-4.3-ins-csueb",
   w: "A nightly Online Campus service turns on Verbit captioning for every new Canvas course shell. It started in summer 2026, at the end of the year. During 2025-2026 faculty set captioning themselves by following the ScreenSteps guide."},
  {y: "2025-2026-5.11-ins-csueb",
   w: "The Online Campus service turns on Verbit captioning for every new course shell, which covers creation. It started in July 2026, so captioning during the 2025-2026 terms still depended on faculty following the ScreenSteps guide. It does not remediate existing media or govern selection."},
  {y: "2025-2026-8.13-ins-csueb",
   w: "The service builds captioning into Canvas and Panopto provisioning, so faculty take no action. It started in summer 2026, after the 2025-2026 terms had run."}
] AS row
MATCH (i:Process {unique_id: "9329b070-13bd-4f42-97cf-71f1ccc04b6a"})-[r:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: row.y})
SET r.strength = 1, r.rationale = row.w, r.control = "internal";
