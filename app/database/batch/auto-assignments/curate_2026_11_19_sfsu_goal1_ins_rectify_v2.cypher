// curate_2026_11_19_sfsu_goal1_ins_rectify_v2.cypher
//
// Date: 2026-11-19
//
// Why: /implementation-rectify in YSE mode over SFSU 2025-2026 Goal 1 (Timely Adoption):
// 1.1-ins, 1.2-ins, 1.6-ins. The is_evidence_for links on these YSEs carry no strength,
// control or rationale, so the evidence report renders each one as an unqualified claim.
// This file replaces curate_2026_11_19_sfsu_goal1_ins_rectify.cypher, which was never
// executed.
//
// Revision after review the same day. The user removed the depreciated flag from the
// S08-249 Webpage (98d2efc9...), which is included for 2025-2026, and reported that the
// campus does not enforce S08-249 and that PolicyStat shows no revision since 2008. The
// ratings below count S08-249 as documented and unenforced, and section 5 records that
// in a Note. The Bookstore Advisory Committee recommendation is carried by Timely
// Textbook Adoption, which already holds its Document. The orphan InternalPolicy that
// duplicates it is retired.
//
// Reads: yse_maturity_evidence and campus_bar_coverage for each YSE, then the four
// searches through peer_evidence_for_indicator, search_implementations (adoption,
// textbook, bookstore, Follett, course material, instructional material) and
// implementations_without_evidence. Ad-hoc reads: the raw_text of S08-249, RS11-285 and
// the recommendation Document, the year curation on Timely Textbook Adoption's
// is_documented_by edges, and the admin_review_description on 1.1 and 1.2. No registry
// query returns these.
//
// What the four searches found:
//   1. Cross-campus peer. SSU wires "Textbook Adoption Reporting via Bookstore (SSU)" to
//      1.1, 1.2 and 1.6 with control = external. SFSU has no node for Follett's
//      reporting. The nearest is the Tracking "SFSU Textbook Adoption Metrics", which has
//      no documentation. The July 30, 2026 Follett report to the deans sits on the 1.6
//      YSE as Message e0264bc9... and is attached to nothing else.
//   2. Sibling indicator. Nothing at SFSU evidences 1.6 except the Tracking, although
//      step 3 of the recommendation documents the reporting 1.6 asks for.
//   3. Subject match. Rejected: Affordable Instructional Materials Initiative (cost, not
//      timing), Academic Senate Policies Referencing Instructional Materials
//      Accessibility (accessibility of materials, wired to 4.1), Campus Processes for
//      reviewing Instructional Materials Accessibility for Publishing (7.3), Guidance on
//      Producing Accessible Instructional Materials, DesignPLUS Rollout. None sets or
//      reports adoption timing.
//   4. Orphans. InternalPolicy "Recommendation for Strengthening the University Process
//      for Timely Instructional Material Adoption Reporting" (cb62315c...) has no edges.
//      Document 717c66cc... holds the same recommendation with full Source Text on Timely
//      Textbook Adoption. Section 6 retires the orphan.
//
// Sections:
//   1. Rate Timely Textbook Adoption -> 1.1-ins and 1.2-ins.
//   2. Attach the Follett report Message to SFSU Textbook Adoption Metrics, then rate
//      the Tracking -> 1.6-ins.
//   3. New link: Timely Textbook Adoption -> 1.6-ins.
//   4. Drop bar claims the 2025-2026 record does not support.
//   5. Note: S08-249 is not enforced and has not been revised since 2008.
//   6. Retire the orphan Recommendation InternalPolicy.
//   7. Correct the 1.1 and 1.2 admin review descriptions.
//
// Deliberately not done:
//   - 1.5-ins is not rated. It is absent from list_success_indicators, so no rating on it
//     reaches a report.
//   - No status_is change. That is for /maturity-status-reviewer.
//   - No new SFSU node for Follett's reporting. The Tracking stands for the reports, and
//     section 2 gives it its source.
//   - No accountable_community or Source Text changes.
//   - Rating guards read `strength IS NULL`, so a rating set before this runs stays in
//     place, and a second run changes nothing.

// ---------------------------------------------------------------------------
// 1. Timely Textbook Adoption (InternalPolicy) -> 1.1-ins and 1.2-ins
// ---------------------------------------------------------------------------

// 1.1-ins asks for a formally documented policy, resolution or procedure. S08-249 is
// one, but it is unenforced and unrevised since 2008. Partial, not Full.
MATCH (i:InternalPolicy {unique_id: "1cbaf024-4788-447c-a456-fa9853b96e35"})
      -[e:is_evidence_for]->(:YearSuccessEvidence {year_identifier: "2025-2026-1.1-ins-sfsu"})
WHERE e.strength IS NULL
SET e.strength = 2, e.control = "internal",
    e.rationale = "Academic Senate policy S08-249 documents a timely adoption process: the Office of the Provost sets deadlines each year with lead time for DPRC, faculty submit by them, and departments submit for courses with no instructor. PolicyStat shows no revision since 2008. The campus does not enforce it, and the deadline reminders faculty receive come from Follett. The Bookstore Advisory Committee recommendation proposes a replacement process and has not been adopted.";

// 1.2-ins asks for a working process: practices, staff time, training and technology.
MATCH (i:InternalPolicy {unique_id: "1cbaf024-4788-447c-a456-fa9853b96e35"})
      -[e:is_evidence_for]->(:YearSuccessEvidence {year_identifier: "2025-2026-1.2-ins-sfsu"})
WHERE e.strength IS NULL
SET e.strength = 1, e.control = "internal",
    e.rationale = "S08-249 documents a deadline practice the campus does not enforce. The Bookstore Advisory Committee recommendation assigns term steps and dates to the Provost, the deans and Follett, and has not been adopted. The parts of the process that ran in 2025-2026 were Follett's reminders and missing-section reports. The graph holds no allocated staff time and no faculty training.";

// ---------------------------------------------------------------------------
// 2. SFSU Textbook Adoption Metrics (Tracking): source, then rating on 1.6-ins
// ---------------------------------------------------------------------------

// Message e0264bc9... is Chris Farmer forwarding Follett's July 30, 2026 report to the
// deans, listing Fall 2026 sections with no course material selection.
MATCH (i:Tracking {unique_id: "e0124592137d46b2a2d7ec4a14655578"})
MATCH (m:Message {unique_id: "e0264bc99df341c399718e02bec6c346"})
MERGE (i)-[r:is_documented_by]->(m)
ON CREATE SET r.added_date = date("2026-11-19"), r.modified_date = date("2026-11-19"),
              r.included_in_years = ["2025-2026"], r.excluded_from_years = [];

MATCH (i:Tracking {unique_id: "e0124592137d46b2a2d7ec4a14655578"})
      -[e:is_evidence_for]->(:YearSuccessEvidence {year_identifier: "2025-2026-1.6-ins-sfsu"})
WHERE e.strength IS NULL
SET e.strength = 2, e.control = "external",
    e.rationale = "Follett sent the deans a report on July 30, 2026 listing Fall 2026 sections with no course material selection, by department. Follett produces the report and sets its content and recipients. Chris Farmer called it the first such report he had seen, so the graph shows one term, not a schedule. The report does not state whether selected materials can be made accessible before instruction.";

// ---------------------------------------------------------------------------
// 3. New link: Timely Textbook Adoption -> 1.6-ins
// ---------------------------------------------------------------------------

// Step 3 of the recommendation (Document 717c66cc..., already on this node) documents
// the semester report to the deans.
MATCH (i:InternalPolicy {unique_id: "1cbaf024-4788-447c-a456-fa9853b96e35"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.6-ins-sfsu"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
    e.rationale = "Step 3 of the Bookstore Advisory Committee recommendation has Follett send the deans a list of sections with missing materials after each deadline, and an update one month before term. It documents a semester reporting process. It has not been adopted and names no campus role for reading the reports.";

// ---------------------------------------------------------------------------
// 4. Bar claims the 2025-2026 record does not support
// ---------------------------------------------------------------------------

// 1.2-ins established:10 ("The process is used consistently across terms and is reviewed
// periodically..."). The reminder channel lapsed after COVID and is being rebuilt.
// established:6 is kept for now on the user's instruction.
MATCH (:InternalPolicy {unique_id: "1cbaf024-4788-447c-a456-fa9853b96e35"})
      -[e:is_evidence_for]->(:YearSuccessEvidence {year_identifier: "2025-2026-1.2-ins-sfsu"})
WHERE "evidence:1.2-ins:established:10" IN coalesce(e.satisfies, [])
SET e.satisfies = [h IN e.satisfies WHERE h <> "evidence:1.2-ins:established:10"];

// 1.6-ins established:1 ("Reports are generated on a predictable schedule..."). One
// report is on record. established:3 is kept.
MATCH (:Tracking {unique_id: "e0124592137d46b2a2d7ec4a14655578"})
      -[e:is_evidence_for]->(:YearSuccessEvidence {year_identifier: "2025-2026-1.6-ins-sfsu"})
WHERE "evidence:1.6-ins:established:1" IN coalesce(e.satisfies, [])
SET e.satisfies = [h IN e.satisfies WHERE h <> "evidence:1.6-ins:established:1"];

// ---------------------------------------------------------------------------
// 5. Note: S08-249 is not enforced
// ---------------------------------------------------------------------------

// Reported by the user on 2026-11-19. One Note, attached to the 1.1 and 1.2 YSEs
// (has_note) and to Timely Textbook Adoption (is_documented_by). MERGE on name keeps a
// re-run from creating a second Note.
MERGE (n:Note {name: "S08-249 is not enforced and has not been revised since 2008"})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""),
              n.content = "Academic Senate Policy S08-249, Timely Adoption of Textbooks for Students, is published in PolicyStat and has not been revised there since 2008. The campus does not enforce it. The policy has the Office of the Provost set adoption deadlines each year, and the deadline reminders faculty receive now come from Follett. The Faculty Affairs Committee is revising the policy.",
              n.date_created = "2026-11-19", n.include_in_report = true, n.depreciated = false;

MATCH (n:Note {name: "S08-249 is not enforced and has not been revised since 2008"})
MATCH (y:YearSuccessEvidence)
WHERE y.year_identifier IN ["2025-2026-1.1-ins-sfsu", "2025-2026-1.2-ins-sfsu"]
MERGE (y)-[:has_note]->(n);

MATCH (n:Note {name: "S08-249 is not enforced and has not been revised since 2008"})
MATCH (i:InternalPolicy {unique_id: "1cbaf024-4788-447c-a456-fa9853b96e35"})
MERGE (i)-[r:is_documented_by]->(n)
ON CREATE SET r.added_date = date("2026-11-19"), r.modified_date = date("2026-11-19"),
              r.included_in_years = ["2025-2026"], r.excluded_from_years = [];

// ---------------------------------------------------------------------------
// 6. Retire the orphan Recommendation InternalPolicy
// ---------------------------------------------------------------------------

// No edges. Its description is the first paragraph of the recommendation that Document
// 717c66cc... holds in full on Timely Textbook Adoption. Retired, not deleted.
MATCH (i:InternalPolicy {unique_id: "cb62315c6e0d4750b0e1136441c14d81"})
WHERE NOT (i)--() AND coalesce(i.retired, false) = false
SET i.retired = true, i.retired_date = date("2026-11-19"),
    i.retired_note = "Duplicate of Document 717c66ccb06a4623ae144e9bb051376c (same title, full Source Text), which documents Timely Textbook Adoption.";

// ---------------------------------------------------------------------------
// 7. Admin review descriptions on 1.1 and 1.2
// ---------------------------------------------------------------------------

// Chris Farmer's reply on the 1.6 YSE (Message eb45bfd6...): "Academic Affairs forwards
// the Chancellor's Office memo each term" in 1.1 and 1.2 "isn't actually confirmed as
// happening." 1.1 also gains the S08-249 enforcement facts from section 5. The guards
// match the current text, so a description edited since this file was written is left
// alone.

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.1-ins-sfsu"})
WHERE y.admin_review_description STARTS WITH "San Francisco State operates a timely adoption communication process each term without a current policy governing it."
SET y.admin_review_description = "San Francisco State operates a timely adoption communication process each term that its own policy does not drive. Academic Senate Policy S08-249, Timely Adoption of Textbooks for Students, has not been revised since 2008, and the campus does not enforce it. Follett, the company that operates the campus bookstore, sends adoption deadline messages to faculty and missing-adoption reports to the deans. The Bookstore Advisory Committee's subcommittee proposed that Academic Affairs forward the Chancellor's Office memo to the deans each term, and that step is not yet confirmed as happening. Fall 2026 adoptions reached 80 percent, up from 60 percent. The Spring 2027 cycle is running on the same schedule. The Faculty Affairs Senate Committee is revising S08-249.\n\nThe indicator sits at Defined because the process repeats each term. It has not reached Established because S08-249 is not enforced, the Academic Senate has not adopted a revision, and no position description assigns the coordination, which the University Corporation carries by agreement.";

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-1.2-ins-sfsu"})
WHERE y.admin_review_description CONTAINS "Academic Affairs forwards the Chancellor's Office memo each term, and Chris Farmer coordinates the campus side as University Corporation work."
SET y.admin_review_description = replace(y.admin_review_description,
    "Academic Affairs forwards the Chancellor's Office memo each term, and Chris Farmer coordinates the campus side as University Corporation work.",
    "Chris Farmer coordinates the campus side as University Corporation work. The Bookstore Advisory Committee's subcommittee proposed that Academic Affairs forward the Chancellor's Office memo to the deans each term, and that step is not yet confirmed as happening.");
