// curate_2026_11_19_sfsu_goal1_ins_rectify.cypher
//
// Date: 2026-11-19
//
// Why: /implementation-rectify in YSE mode over SFSU 2025-2026 Goal 1 (Timely Adoption),
// Instruction working group: 1.1-ins, 1.2-ins, 1.5-ins, 1.6-ins. The four
// is_evidence_for links on these YSEs carried no strength, control or rationale, so the
// evidence report rendered each one as an unqualified claim.
//
// What the four searches found:
//   1. Cross-campus peer. CSUEB and SSU each wire a bookstore or adoption-tracking
//      Process to 1.1, 1.2 and 1.6 at strength 2-3, and SSU wires a faculty orientation
//      segment to 1.2. SFSU has no running counterpart in the graph for 2025-2026. The
//      only SFSU tracking node is "SFSU Textbook Adoption Metrics", which has no
//      documentation attached.
//   2. Sibling indicator. Goal 1 holds only these four indicators, and every one is
//      already wired to an SFSU implementation. No sibling evidence is unshared.
//   3. Subject match. Candidates were Affordable Instructional Materials Initiative,
//      Academic Senate Policies Referencing Instructional Materials Accessibility,
//      Campus Processes for reviewing Instructional Materials Accessibility for
//      Publishing, and the BAC "Recommendation for Strengthening..." policy node. All
//      were rejected as new links (reasons in the session report).
//   4. Orphans. "Recommendation for Strengthening the University Process for Timely
//      Instructional Material Adoption Reporting" (InternalPolicy cb62315c...) has no
//      edges at all. A Document with the same title and Source Text (717c66cc...) is
//      already attached to Timely Textbook Adoption and included for 2025-2026.
//
// Sections:
//   1. Rate Timely Textbook Adoption -> 1.1-ins and 1.2-ins.
//   2. Rate SFSU Textbook Adoption Metrics -> 1.6-ins.
//   3. Drop bar claims that the YSE notes contradict for 2025-2026.
//   4. Retire the orphan Recommendation InternalPolicy (user decision required).
//
// Deliberately not done:
//   - No new is_evidence_for links. No SFSU implementation passed the subject test and
//     the year test together. The 2019 Inaugural Report is a distribution of adoption
//     data to the deans, which is what 1.6 asks for, but it dates from 2019 and says
//     nothing about 2025-2026.
//   - The 1.5-ins link is not rated. SuccessIndicator 1.5-ins has removed = true, so a
//     rating on its evidence would not reach any report.
//   - No status_is change and no accountable_community change.
//   - No Source Text writes. Both policy documents already carry raw_text.
//   - All guards read `strength IS NULL`, so a rating someone sets before this runs
//     stays in place, and a second run changes nothing.

// ---------------------------------------------------------------------------
// 1. Timely Textbook Adoption (InternalPolicy) -> 1.1-ins and 1.2-ins
// ---------------------------------------------------------------------------

// 1.1-ins asks only that the process be formally documented. Academic Senate policy
// S08-249 sets adoption deadlines for each term and directs departments to submit
// materials for sections with no assigned instructor.
MATCH (i:InternalPolicy {unique_id: "1cbaf024-4788-447c-a456-fa9853b96e35"})
      -[e:is_evidence_for]->(:YearSuccessEvidence {year_identifier: "2025-2026-1.1-ins-sfsu"})
WHERE e.strength IS NULL
SET e.strength = 3, e.control = "internal",
    e.rationale = "Academic Senate policy S08-249 is the formally documented process 1.1-ins asks for. It sets textbook adoption deadlines for each term and directs departments to submit course materials when no instructor is assigned by the deadline.";

// 1.2-ins asks for a working process: practices, staff time, training and technology.
// The policy supplies the documented practice only. The YSE notes record that the
// reminder channel lapsed after COVID and that the AVP position named as responsible no
// longer exists.
MATCH (i:InternalPolicy {unique_id: "1cbaf024-4788-447c-a456-fa9853b96e35"})
      -[e:is_evidence_for]->(:YearSuccessEvidence {year_identifier: "2025-2026-1.2-ins-sfsu"})
WHERE e.strength IS NULL
SET e.strength = 2, e.control = "internal",
    e.rationale = "S08-249 documents adoption deadlines and the department submission rule, which covers the documented-practice part of 1.2-ins. For 2025-2026 the graph holds no allocated staff time, no faculty training and no adoption tracking. The notes on this YSE record that deadline reminders stopped after COVID and that the AVP for Academic Affairs Operations position named as responsible no longer exists.";

// ---------------------------------------------------------------------------
// 2. SFSU Textbook Adoption Metrics (Tracking) -> 1.6-ins
// ---------------------------------------------------------------------------

// The Tracking has no documentation, no owner and a one-line description. The 1.6 note
// "No Process in place for timely adoption" says nobody is assigned to produce or
// distribute reports. Rated Indirect until a 2025-2026 report and its recipients are
// attached. control left unset: the graph does not say whether SFSU or Follett produces
// the metrics.
MATCH (i:Tracking {unique_id: "e0124592137d46b2a2d7ec4a14655578"})
      -[e:is_evidence_for]->(:YearSuccessEvidence {year_identifier: "2025-2026-1.6-ins-sfsu"})
WHERE e.strength IS NULL
SET e.strength = 1,
    e.rationale = "The node names adoption metric reports but has no report, schedule or recipient list attached. The note on this YSE states that no process exists and nobody is assigned to distribute adoption reports to campus administration.";

// ---------------------------------------------------------------------------
// 3. Bar claims the 2025-2026 notes contradict
// ---------------------------------------------------------------------------

// 1.2-ins established:6 ("Faculty are informed of adoption timelines...") and
// established:10 ("The process is used consistently across terms..."). The 2024-12-11
// note says nobody in Academic Affairs sends deadline reminders. The 2026-04-22
// subcommittee note says the subcommittee is restoring a broken process. Neither
// element held in 2025-2026.
MATCH (:InternalPolicy {unique_id: "1cbaf024-4788-447c-a456-fa9853b96e35"})
      -[e:is_evidence_for]->(:YearSuccessEvidence {year_identifier: "2025-2026-1.2-ins-sfsu"})
WHERE any(h IN coalesce(e.satisfies, []) WHERE h IN ["evidence:1.2-ins:established:6", "evidence:1.2-ins:established:10"])
SET e.satisfies = [h IN e.satisfies WHERE NOT h IN ["evidence:1.2-ins:established:6", "evidence:1.2-ins:established:10"]];

// 1.6-ins established:1 ("Reports are generated on a predictable schedule...") and
// established:3 ("Campus administration receives reports in time..."). No report is
// attached, and the 1.6 note states that no distribution process exists.
MATCH (:Tracking {unique_id: "e0124592137d46b2a2d7ec4a14655578"})
      -[e:is_evidence_for]->(:YearSuccessEvidence {year_identifier: "2025-2026-1.6-ins-sfsu"})
WHERE any(h IN coalesce(e.satisfies, []) WHERE h IN ["evidence:1.6-ins:established:1", "evidence:1.6-ins:established:3"])
SET e.satisfies = [h IN e.satisfies WHERE NOT h IN ["evidence:1.6-ins:established:1", "evidence:1.6-ins:established:3"]];

// ---------------------------------------------------------------------------
// 4. Orphan Recommendation InternalPolicy (USER DECISION REQUIRED)
// ---------------------------------------------------------------------------

// The node has no edges. Its description is the first paragraph of the BAC
// recommendation, which is already in the graph as Document 717c66cc... with full
// Source Text on Timely Textbook Adoption. A recommendation the Provost has not adopted
// is a proposal, not a campus policy, so this node does not evidence any Goal 1
// indicator. Retired, not deleted, with a note naming the Document.
MATCH (i:InternalPolicy {unique_id: "cb62315c6e0d4750b0e1136441c14d81"})
WHERE NOT (i)--() AND coalesce(i.retired, false) = false
SET i.retired = true, i.retired_date = date("2026-11-19"),
    i.retired_note = "Duplicate of Document 717c66ccb06a4623ae144e9bb051376c (same title, full Source Text), which documents Timely Textbook Adoption. The recommendation is a BAC proposal and not an adopted policy.";
