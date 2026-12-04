// Depreciate the note that says Sonoma State's Accessibility Services Analyst performs
// manual evaluations of digital content.
// Date: 2026-12-03. Decision by Daniel Fontaine the same day.
//
// Why: the note was the only source for that claim in the 1.6-web and 1.11-web evidence
// summaries, which were rewritten today in
// curate_2026_12_03_ssu_web_manual_eval_summaries.cypher. Daniel Fontaine has no hard
// evidence that manual evaluation takes place.
//
// Twin of update_note (queries/documentation/update.py): depreciated and depreciated_date.
// The note is not deleted. It hangs on the 1.11-web entries for 2024-2025, 2025-2026 and
// 2026-2027, and depreciating it removes it from all three.
MATCH (n:Note {unique_id: "ff6797c0d20c49c5ab7562d79c2e3979"})
WHERE n.name = "Note - 2024-2025-1.11-web-ssu - 2026-03-12 13:02:50"
SET n.depreciated = true,
    n.depreciated_date = date("2026-12-03");
