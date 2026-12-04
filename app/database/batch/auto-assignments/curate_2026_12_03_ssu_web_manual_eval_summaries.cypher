// Sonoma State 2025-2026 evidence summaries for 1.6-web and 1.11-web, rewritten.
// Date: 2026-12-03. Decision by Daniel Fontaine the same day.
//
// Why: both summaries said Sonoma State's Accessibility Services Analyst evaluates sites and
// documents by hand on request, on referral and during redesigns. The only source is a
// 2024-2025 note. Daniel Fontaine has no hard evidence that manual evaluation takes place,
// so the summaries no longer say it.
//
// Mirrors update_admin_reviewer_description: a plain SET of admin_review_description, no
// side effects.
//
// What this run deliberately did not do
//   - It did not change either status. Both stay Initiated. The Status Level rubric puts an
//     indicator at Initiated when the campus plan identifies it with a proposed
//     implementation plan, and the plan "SSU: Write the manual accessibility evaluation
//     procedure for Sonoma State websites and documents" (2fc262db0b464fc3a368e454d84a2772)
//     furthers both entries as of 2026-12-03.
//   - It did not depreciate the 2024-2025 note on 1.11-web that makes the claim.
UNWIND [
  {yse: "2025-2026-1.6-web-ssu",
   d: "No manual evaluation of a Sonoma State website or application is on record for 2025-2026. SFBRN's Pope Tech training videos teach editors to read automated results and do not cover manual evaluation. The campus plan marks the indicator a priority, and a plan opened in December 2026 to write the manual evaluation procedure. The status for 2025-2026 is Initiated because the campus plan holds a plan for the procedure, but no procedure exists and no evaluation is on record."},
  {yse: "2025-2026-1.11-web-ssu",
   d: "No manual evaluation of Sonoma State documents is on record for 2025-2026. A plan opened in December 2026 to write a manual evaluation procedure that covers documents as well as websites. The status for 2025-2026 is Initiated because the campus plan holds that plan, but no procedure exists and no evaluation is on record."}
] AS r
MATCH (y:YearSuccessEvidence {year_identifier: r.yse})
SET y.admin_review_description = r.d;
