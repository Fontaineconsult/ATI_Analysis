// =====================================================================
// curate_2026_11_19_ssu_9_2_committee_correction.cypher
// Date: 2026-11-19
//
// WHY: the maturity review earlier today lowered 2025-2026-9.2-ins-ssu to
// Initiated on the open Concern that SSU has no executive committee to approve
// the annual instructional materials plan. Daniel Fontaine corrected the record
// on 2026-11-19. The SSU Instructional Materials Working Group is the committee
// that reviews, revises and approves the plan. The working group drafted the
// spring 2026 plan and has met several times a semester since September 2026.
//
// SECTIONS
//  1. Status of 9.2 from Initiated back to Defined, guarded on the current level.
//     Defined, not Established, because no approval of a plan is on file.
//  2. Dismiss Concern 169635bcdef0407aa2295223f7c826fd with the correction as
//     its resolution. update_concern stamps date_resolved, reproduced here.
//  3. Link the Instructional Materials Subcommittee (66fad208) to 9.2 as
//     partial internal evidence, rated with a rationale.
//  4. A note on 9.2 recording the correction (in the report), and an admin
//     review note giving the reason for the status change (kept out of it).
//
// The Evidence Summary for 9.2 is rewritten in the separate summaries batch.
// =====================================================================

// ---- 1. Status ----
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-9.2-ins-ssu"})-[old:status_is]->(:StatusLevel {status_level: "Initiated"})
MATCH (new:StatusLevel {status_level: "Defined"})
DELETE old
MERGE (y)-[:status_is]->(new);

// ---- 2. Dismiss the Concern ----
MATCH (c:Concern {unique_id: "169635bcdef0407aa2295223f7c826fd", status: "open"})
SET c.status = "dismissed",
    c.date_resolved = date("2026-11-19"),
    c.resolution = "The premise was wrong. Daniel Fontaine confirmed on 2026-11-19 that the SSU Instructional Materials Working Group serves as the executive committee that reviews, revises and approves the annual instructional materials plan.";

// ---- 3. Evidence link ----
MATCH (i {unique_id: "66fad208a0684554b5d8c8f6d4ad2dc5"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-9.2-ins-ssu"})
MERGE (i)-[r:is_evidence_for]->(y)
ON CREATE SET r.strength = 2, r.control = "internal",
              r.rationale = "The Instructional Materials Working Group is the committee that reviews, revises and approves SSU's annual instructional materials plan. The working group drafted the spring 2026 plan and meets several times a semester. No approved plan or approval record is on file.";

// ---- 4. Notes ----
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-9.2-ins-ssu"})
MATCH (p:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n:Note {name: "ssu-im-working-group-is-approving-committee-nov-2026"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.content = "The SSU Instructional Materials Working Group is the executive committee for instructional materials. The working group reviews, revises and approves the annual instructional materials plan. Daniel Fontaine confirmed the arrangement on 2026-11-19.",
              n.date_created = date("2026-11-19"), n.depreciated = false, n.include_in_report = true
MERGE (y)-[:has_note]->(n)
MERGE (n)-[:created_by]->(p)
MERGE (a:Note {name: "Admin Review Note - 2025-2026-9.2-ins-ssu - 2026-11-19 committee correction"})
ON CREATE SET a.unique_id = replace(randomUUID(), "-", ""),
              a.content = "Committee correction, 2026-11-19, D. Fontaine. Raised from Initiated back to Defined, superseding this morning's lowering. The lowering rested on the Concern that SSU has no executive committee. The Instructional Materials Working Group is that committee, so the Concern is dismissed. The working group drafted the spring 2026 plan and sent the plan to the executive sponsor, and the working group meets several times a semester. Established needs a documented review and approval, and no approved plan or approval record is on file.",
              a.date_created = date("2026-11-19"), a.depreciated = false, a.include_in_report = false
MERGE (y)-[:admin_review_note]->(a)
MERGE (a)-[:created_by]->(p);
