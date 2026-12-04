// =====================================================================================
// curate_2026_11_30_pro_goal8_tracking_status.cypher
// Date: 2026-11-30
//
// WHY
// Daniel Fontaine asked to update the status of the 2025-2026 tracking indicators
// (8.8, 8.9 and 8.10 in the procurement family) at csueb, sfsu and ssu, once the CSUBuy
// counts were on the trackers. All nine entries are Established today.
//
// RUN ORDER
// Run curate_2026_11_30_csubuy_ict_counts.cypher first. The 8.8 and 8.9 calls below
// rest on the Metrics that file fills.
//
// GRADING
// No companion bar exists for these three indicators, so they are graded against the
// generic Status Level rubric. Each indicator asks for a yearly count.
// - 8.8 and 8.9 hold Established. Each campus now has a 2025-2026 count from CSUBuy, taken
//   by a stated search over the fiscal year, and the reviews follow the SFBRN CSUBuy IT
//   Accessibility Review Procedure. Managed would need a recurring report and measures of
//   success. The September 2026 meeting notes say no monthly report of reviews exists.
// - 8.10 holds Established at sfsu and ssu. The TAAP trackers now count the signed TAAP
//   records in the graph (registry write refresh_taap_metrics): sfsu 2, ssu 6. Each record
//   carries its signers and a signed copy.
// - 8.10 goes to Defined at csueb. The graph holds no CSU East Bay TAAP for 2025-2026, so
//   the count is 0 and stays out of the report. A March 2026 note recorded 9 CSU East Bay
//   TAAPs for 2024-2025, so the TAAPs likely exist and are not yet entered.
//
// RUN ORDER (8.10)
// Run refresh_taap_metrics for 2025-2026 before this file:
//   python -m app.database.cypher_runner.run_query --query refresh_taap_metrics --param academic_year=2025-2026 --allow-write
//
// The maturity-status-reviewer skill never changes status on its own judgment. The
// changes here are Daniel Fontaine's instruction on this review. The Cypher mirrors
// assign_status_to_yse, which has no other side effect.
// =====================================================================================


// ---- 1. 8.10-pro-csueb to Defined ---------------------------------------------------------

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-8.10-pro-csueb"})-[s:status_is]->(:StatusLevel)
DELETE s;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-8.10-pro-csueb"})
MATCH (sl:StatusLevel {status_level: "Defined"})
MERGE (y)-[:status_is]->(sl);

MERGE (n:Note {name: "Status lowered to Defined (2025-2026-8.10-pro-csueb, 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false,
              n.content = "The status is Defined because the graph holds no CSU East Bay TAAP for 2025-2026, so the TAAP tracker counts 0. A March 2026 note recorded 9 CSU East Bay TAAPs for 2024-2025. Entering the 2025-2026 TAAPs as TAAP records and re-running refresh_taap_metrics would support Established.";

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-8.10-pro-csueb"})
MATCH (n:Note {name: "Status lowered to Defined (2025-2026-8.10-pro-csueb, 2026-11-30)"})
MERGE (y)-[:has_note]->(n);


// ---- 2. 8.8, 8.9, and 8.10 at sfsu and ssu hold Established -----------------------------------------------------

UNWIND [["8.8", "csueb", "CSUBuy shows 144 completed IT Request purchases for fiscal year 2025-2026."],
        ["8.8", "sfsu", "CSUBuy shows 69 completed IT Request purchases for fiscal year 2025-2026."],
        ["8.8", "ssu", "CSUBuy shows 205 completed IT Request purchases for fiscal year 2025-2026."],
        ["8.9", "csueb", "CSUBuy shows 249 requisitions approved by Margaret Price and Jonathan Hale for fiscal year 2025-2026."],
        ["8.9", "sfsu", "CSUBuy shows 70 requisitions approved by Mantasha Lakdawala for fiscal year 2025-2026, and BuyIT shows 1,617 IT Review requests."],
        ["8.9", "ssu", "CSUBuy shows 299 requisitions approved by Sara Marquez for fiscal year 2025-2026."],
        ["8.10", "sfsu", "The graph holds 2 signed SF State TAAPs for 2025-2026, each with its signers and a signed copy."],
        ["8.10", "ssu", "The graph holds 6 signed Sonoma State TAAPs for 2025-2026, each with its signers and a signed copy."]] AS row
MERGE (n:Note {name: "Status held at Established (2025-2026-" + row[0] + "-pro-" + row[1] + ", 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false,
              n.content = "The status holds at Established. " + row[2] + " The count is recorded on the campus tracker. Managed needs a recurring report and measures of success, and no monthly report exists yet.";

UNWIND [["8.8","csueb"],["8.8","sfsu"],["8.8","ssu"],["8.9","csueb"],["8.9","sfsu"],["8.9","ssu"],["8.10","sfsu"],["8.10","ssu"]] AS kc
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-" + kc[0] + "-pro-" + kc[1]})
MATCH (n:Note {name: "Status held at Established (2025-2026-" + kc[0] + "-pro-" + kc[1] + ", 2026-11-30)"})
MERGE (y)-[:has_note]->(n);


// ---- 3. Created_by on the nine Notes (1 lowered, 8 held) -----------------------------------------------------

MATCH (n:Note)
WHERE n.date_created = date("2026-11-30")
  AND (n.name STARTS WITH "Status lowered to Defined (2025-2026-8.10-pro-csueb"
       OR n.name STARTS WITH "Status held at Established (2025-2026-8.")
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);
