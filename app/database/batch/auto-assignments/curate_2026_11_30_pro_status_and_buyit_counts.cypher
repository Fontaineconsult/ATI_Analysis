// =====================================================================================
// curate_2026_11_30_pro_status_and_buyit_counts.cypher
// Date: 2026-11-30
//
// WHY
// Decisions Daniel Fontaine made on the 2025-2026 procurement status review:
// - 1.1-pro-sfsu: the ATI Procurement Plan will be published in the executive report and
//   held in this database. Lower to Defined until it is published.
// - 4.6-pro at csueb, sfsu and ssu: lower to Defined, as the companion bar and the
//   existing notes require.
// - SF State BuyIT IT Review counts for 2025-2026: 1,508 approved, 108 denied, 1 marked
//   Exception (row 1525, Black Opal for Education). Record them on the BuyIT tracker.
//
// STATUS CHANGES
// The maturity-status-reviewer skill never changes status on its own judgment. These
// four changes are Daniel Fontaine's explicit instruction. The Cypher mirrors
// assign_status_to_yse (disconnect the current StatusLevel, connect the new one), which
// has no other side effect. Each change carries a Note on the entry with the reason,
// created_by Daniel Fontaine, include_in_report = false.
//
// BUYIT TRACKER
// The tracker already exists: Tracking "SFSU BuyIT (Reviews)"
// (cba9ac934905461494e815c09447cde0), evidence for 2025-2026-8.9-pro-sfsu, with a
// placeholder Metric (549907704a3340608e903ee3d59259f1) holding no value. This file fills
// that Metric and corrects the tracker description: the counts cover every BuyIT IT
// Review request, not only the accessibility reviews (in calendar 2025 to 2025-11-03 the
// accessibility team reviewed 424 of 1,423 requests).
// The Exception row's requester is left out of the stored value, because the metric is
// included in the report.
//
// NOT DONE
// - The other 31 status changes the review recommended. Daniel Fontaine decided only
//   these two items in this step.
// - The BuyIT (Purchases) metric for 8.8 stays empty. Approved reviews are not purchases.
// =====================================================================================


// ---- 1. 1.1-pro-sfsu to Defined -----------------------------------------------------

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.1-pro-sfsu"})-[s:status_is]->(:StatusLevel)
DELETE s;

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.1-pro-sfsu"})
MATCH (sl:StatusLevel {status_level: "Defined"})
MERGE (y)-[:status_is]->(sl);

MERGE (n:Note {name: "Status lowered to Defined (2025-2026-1.1-pro-sfsu, 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false,
              n.content = "The ATI Procurement Plan will be published in the executive report and held in this database. No published plan is listed as evidence for this entry yet, so the status is Defined until the executive report publishes the plan.";

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.1-pro-sfsu"})
MATCH (n:Note {name: "Status lowered to Defined (2025-2026-1.1-pro-sfsu, 2026-11-30)"})
MERGE (y)-[:has_note]->(n);


// ---- 2. 4.6-pro at csueb, sfsu and ssu to Defined ------------------------------------

UNWIND ["csueb", "sfsu", "ssu"] AS c
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-4.6-pro-" + c})-[s:status_is]->(:StatusLevel)
DELETE s;

UNWIND ["csueb", "sfsu", "ssu"] AS c
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-4.6-pro-" + c})
MATCH (sl:StatusLevel {status_level: "Defined"})
MERGE (y)-[:status_is]->(sl);

UNWIND ["csueb", "sfsu", "ssu"] AS c
MERGE (n:Note {name: "Status lowered to Defined (2025-2026-4.6-pro-" + c + ", 2026-11-30)"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.date_created = date("2026-11-30"),
              n.depreciated = false,
              n.include_in_report = false,
              n.content = "The status is Defined because the SFBRN TAAP authoring workflow is not formally locked down. The SFBRN Procurement team writes TAAPs on the CSU template and files them in the Completed TAAPs Folder. No finished procedure yet requires a TAAP for every product approved with known barriers, and no log records each TAAP with an accessible copy. Established needs the TAAP Procedural Document finished and in use.";

UNWIND ["csueb", "sfsu", "ssu"] AS c
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-4.6-pro-" + c})
MATCH (n:Note {name: "Status lowered to Defined (2025-2026-4.6-pro-" + c + ", 2026-11-30)"})
MERGE (y)-[:has_note]->(n);


// ---- 3. Created_by on the four Notes --------------------------------------------------

MATCH (n:Note) WHERE n.name STARTS WITH "Status lowered to Defined (2025-2026-" AND n.date_created = date("2026-11-30")
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n)-[:created_by]->(p);


// ---- 4. BuyIT IT Review counts ---------------------------------------------------------

MATCH (t:Tracking {unique_id: "cba9ac934905461494e815c09447cde0"})
SET t.description = "The yearly count of IT Review requests SF State closed in BuyIT, SF State's purchase approval system, by status, one Metric per academic year. The count covers every IT Review request, not only the requests the accessibility team reviewed.";

MATCH (t:Tracking {unique_id: "cba9ac934905461494e815c09447cde0"})-[:has_metric]->(m:Metric {unique_id: "549907704a3340608e903ee3d59259f1"})
SET m.name = "BuyIT IT Reviews (sfsu)",
    m.description = "SF State closed 1,617 BuyIT IT Review requests in 2025-2026. Reviewers approved 1,508, denied 108 and marked 1 as an Exception.",
    m.single_value = "1617",
    m.value_schema = "buyit-it-review-status/1",
    m.value_dict = '{"schema": "buyit-it-review-status/1", "campus": "sfsu", "academic_year": "2025-2026", "as_of": "2026-11-30", "source": "BuyIT IT Review request export, supplied by Daniel Fontaine", "total": 1617, "by_status": {"approved": 1508, "denied": 108, "exception": 1}, "exceptions": [{"row": 1525, "product": "Black Opal for Education"}]}',
    m.measured_on = date("2026-11-30"),
    m.include_in_report = true;
