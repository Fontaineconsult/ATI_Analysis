// curate_2026_11_25_web_1_2_reinstate_2025_2026.cypher
// Date: 2026-11-25
//
// WHY
// Success indicator 1.2-web (inventory of websites and applications) has no 2025-2026
// YSE at Sonoma State or CSU East Bay. The indicator was retired locally (removed = true),
// so the 2024-2025 and 2025-2026 rollovers skipped it at both campuses. SFSU kept its
// YSEs because the rollover copies a campus's existing YSEs forward. On 2026-07-28,
// create_new_success_indicators.py reactivated 1.2-web and set introduced_in_year to
// 2026-2027. That gate hides the indicator from every view before 2026-2027, including
// SFSU's own 2025-2026 YSE (status Initiated). Both campuses need to report on 1.2-web
// for 2025-2026.
//
// SECTIONS
//   1. Move the indicator's year gate from 2026-2027 to 2025-2026.
//   2. Create the 2025-2026 YSE stubs for ssu and csueb, built as
//      create_stub_yse_for_missing_campuses builds them: evidence_in_year,
//      tracks, status_is Not Started, evidence_at_campus, and the four workflow
//      booleans set to false as reset_year_workflow_fields sets them.
//
// NOT DONE, AND WHY
//   - The gate was not cleared to null. A null gate would also show 1.2-web in 2024-2025
//     and earlier, where SSU and CSUEB have no YSEs, and nobody has asked to report on
//     those years.
//   - SFSU's pre-2025 1.2-web YSEs stay hidden behind the gate, as they have been since
//     July. The gate is set to the earliest year that needs to show.
//   - No evidence links. The evidence review for the two new YSEs is a separate file
//     (curate_2026_11_25_web_1_2_evidence_review.cypher), so the structural change can
//     be approved on its own.
//   - The indicator text and companion evidence fields set in July are unchanged.

// 1. Year gate
MATCH (si:SuccessIndicator {composite_key: "1.2-web"})
WHERE si.introduced_in_year = "2026-2027"
SET si.introduced_in_year = "2025-2026";

// 2. Stub YSEs
UNWIND ["ssu", "csueb"] AS abbrev
MATCH (c:Campus {abbreviation: abbrev})
MATCH (ay:AcademicYear {name: "2025-2026"})
MATCH (si:SuccessIndicator {composite_key: "1.2-web"})
MATCH (s:StatusLevel {status_level: "Not Started"})
MERGE (y:YearSuccessEvidence {year_identifier: "2025-2026-1.2-web-" + abbrev})
ON CREATE SET y.unique_id = replace(randomUUID(), "-", ""),
              y.administrative_review_complete = false,
              y.ready_for_admin_review = false,
              y.will_work_on_next_year = false,
              y.worked_on_in_current_year = false
MERGE (y)-[:evidence_in_year]->(ay)
MERGE (y)-[:tracks]->(si)
MERGE (y)-[:evidence_at_campus]->(c)
WITH y, s
WHERE NOT (y)-[:status_is]->()
MERGE (y)-[:status_is]->(s);
