// =====================================================================================
// curate_2026_11_30_pro_ready_and_approve.cypher
// Date: 2026-11-30
//
// WHY
// Daniel Fontaine approved the final 2025-2026 procurement statuses and Evidence
// Summaries for csueb, sfsu and ssu, and asked that all 75 entries be marked ready and
// approved.
//
// Step 1 mirrors set_ready_for_admin_review(ready=True).
// Step 2 mirrors assign_approver_to_yse with Daniel Fontaine as approver (can_approve_yse
// is true): it links administrative_review_completed_by, sets
// administrative_review_complete = true and stamps administrative_review_completed_date.
// An entry that is already approved is left alone, as the function does.
//
// Before this file, 9 of the 75 were marked ready and none was approved.
// Undo: withdraw_approval in the app, or remove the edge and clear the two properties.
// =====================================================================================

MATCH (y:YearSuccessEvidence)
WHERE y.year_identifier STARTS WITH "2025-2026-" AND y.year_identifier CONTAINS "-pro-"
  AND split(y.year_identifier, "-pro-")[1] IN ["csueb", "sfsu", "ssu"]
SET y.ready_for_admin_review = true;

MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
WHERE p.can_approve_yse = true
MATCH (y:YearSuccessEvidence)
WHERE y.year_identifier STARTS WITH "2025-2026-" AND y.year_identifier CONTAINS "-pro-"
  AND split(y.year_identifier, "-pro-")[1] IN ["csueb", "sfsu", "ssu"]
  AND coalesce(y.administrative_review_complete, false) = false
MERGE (y)-[:administrative_review_completed_by]->(p)
SET y.administrative_review_complete = true,
    y.administrative_review_completed_date = date("2026-11-30");
