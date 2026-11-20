// curate_2026_10_29_sfsu_goal8_ins_rectify.cypher
//
// Date: 2026-10-29
// Why: a maturity review of SF State's six goal 8 instruction entries (2025-2026: 8.1, 8.3,
// 8.11, 8.12, 8.13, 8.14-ins) found evidence thin or absent on several. Before filing the
// review, this implementation-rectify pass (YSE mode) read every 2025-2026 SFSU instruction
// entry for work, notes and messages that also answer a goal 8 indicator.
//
// Searches run:
//   1. Cross-campus peer: CSUEB and SSU goal 8 evidence. CSUEB lists its Verbit captioning
//      activation, UDOIT remediation and LTI gate on 8.13. SSU lists its Canvas remediation
//      manual and student worker training on 8.3 and 8.14.
//   2. Sibling indicator: the 30 live implementations on SFSU 2025-2026 instruction entries,
//      plus 100 notes and messages on the non-goal-8 entries.
//   3. Subject match: each indicator's verbs against those descriptions and notes.
//   4. Orphans: no live SFSU implementation lacks an evidence link.
//
// Sections:
//   1. 8.3-ins: six new links and one re-rating
//   2. 8.12-ins: one new link
//   3. 8.13-ins: three new links
//   4. 8.14-ins: three new links (external, SFBRN and systemwide training)
//   5. 8.1-ins: rate the one existing link that is communication
//
// Not done here, on purpose:
//   - No link was removed. Three 8.1 links (SF State Academic Continuity Plan, Administrative
//     Review Process, Inclusion Pilot Project) are off-subject. Removing an edge is a separate
//     decision for the user.
//   - No satisfies handles. No goal 8 indicator has requirement nodes.
//   - 8.11-ins gets nothing. The only lead is a 2023 New Faculty Foundation Canvas course named
//     in a 4.3 note, and that note describes library resources, not accessibility content.
//   - No status_is change.
//
// Idempotent: MERGE on the edge, ratings in ON CREATE SET. Re-ratings are guarded.

// ---------------------------------------------------------------------------
// 1. 8.3-ins: "Develop a process including various training materials, both in content and
//    modality, for creating, selecting, adopting, and remediating instructional materials."
// ---------------------------------------------------------------------------

// 1a. Remediating verb. SSU lists its Canvas remediation manual on 8.3.
MATCH (i:Process {unique_id: "fbbe88c1c4c74af6b6ae441ae351b513"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-8.3-ins-sfsu"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 2, e.control = "internal",
  e.rationale = "Academic Technology remediates published Canvas courses and emails each instructor first, with self-serve resources so faculty can do the work themselves. This covers the remediating verb and supplies training material at the point of need. It does not cover selecting or adopting.";

// 1b. Creating and remediating verbs, CPaGE courses only.
MATCH (i:Process {unique_id: "999b894fa9c34aafafa04edbe4736f13"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-8.3-ins-sfsu"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 2, e.control = "internal",
  e.rationale = "CPaGE keeps job aids on checking Canvas and quiz accessibility, remediating files and narrating PowerPoint with audio and video, alongside a New Courses Process. These are training materials for creating and remediating, but they cover CPaGE courses only.";

// 1c. Adopting verb.
MATCH (i:InternalPolicy {unique_id: "1cbaf024-4788-447c-a456-fa9853b96e35"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-8.3-ins-sfsu"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
  e.rationale = "Senate policy S08-249 sets when faculty adopt textbooks, and timely adoption gives DPRC the lead time to produce accessible versions. It addresses the adopting verb indirectly. The Faculty Affairs committee is revising the policy.";

// 1d. Selecting and adopting verbs, for tools.
MATCH (i:Process {unique_id: "60736d81f2ba4b1aadc8b500e34241ac"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-8.3-ins-sfsu"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
  e.rationale = "Academic Technology installs no Canvas LTI tool without a completed BuyIT review that includes accessibility. This gates selecting and adopting for instructional tools. It does not cover course materials, and publisher tools ordered through the bookstore bypass the gate.";

// 1e. Creating verb, workshop modality.
MATCH (i:Project {unique_id: "35047370-8694-40a6-8e99-f145e46dbd6b"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-8.3-ins-sfsu"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
  e.rationale = "Academic Technology onboards faculty to DesignPLUS in face-to-face workshops that include its accessibility checker, and pilot faculty recorded videos of redesigned courses. This adds a workshop and video modality for creating materials. Andrew Roderick describes accessibility in DesignPLUS as a future project.";

// 1f. Creating verb, syllabi. SSU lists its accessible syllabus template on 8.3.
MATCH (i:Service {unique_id: "5bbc94b5-87ff-4bc9-a620-974810b84679"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-8.3-ins-sfsu"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
  e.rationale = "The Syllabus tool publishes accessible syllabi in multiple formats. It helps faculty create one accessible document type. Academic Technology supports the tool but does not promote it.";

// 1g. Re-rate CEETL Courses 1 -> 2. The course text quoted in a 4.3 note tells faculty to choose
//     and create accessible content, run the Canvas Accessibility Checker and review publisher
//     materials. Renovate & Elevate carries the 4:18 video "Why Replace a PDF?".
MATCH (i:Guidance {unique_id: "88eb8ffba0224bf3a48e21d02dea2af9"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-8.3-ins-sfsu"})
WHERE e.strength = 1
SET e.strength = 2,
  e.rationale = "Designing for an Online Course tells faculty to choose and create accessible content, check text with the Canvas Accessibility Checker and review the accessibility of publisher materials. That guidance covers selecting and creating. Renovate & Elevate in Canvas includes the video Why Replace a PDF?, a video-modality resource. Links to Academic Technology's technical resources are still thin.";

// ---------------------------------------------------------------------------
// 2. 8.12-ins: "Developed a process that integrates accessibility information into faculty
//    development."
// ---------------------------------------------------------------------------

MATCH (i:Project {unique_id: "35047370-8694-40a6-8e99-f145e46dbd6b"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-8.12-ins-sfsu"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "internal",
  e.rationale = "Academic Technology ran a summer 2026 DesignPLUS pilot with 12 faculty, and its onboarding workshops include the accessibility checker. Accessibility is a secondary purpose of the rollout, and no written workshop material is on file.";

// ---------------------------------------------------------------------------
// 3. 8.13-ins: "Developed a process that integrates accessibility information into academic
//    technology activities."
// ---------------------------------------------------------------------------

// 3a. CSUEB lists no measure here, but this is Academic Technology's own tracking.
MATCH (i:Tracking {unique_id: "ee1bfeab13534189abc416257d6964bb"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-8.13-ins-sfsu"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 2, e.control = "internal",
  e.rationale = "Academic Technology measures Canvas course accessibility weekly in ATI points derived from UDOIT scores. As of 2026-10-23, 21.7% of points had been removed. Accessibility is a measured part of how AT runs Canvas.";

// 3b. CSUEB lists its automated Verbit captioning activation on 8.13.
MATCH (i:Service {unique_id: "0f258247dfae4dbaacee939188eaf943"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-8.13-ins-sfsu"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 2, e.control = "internal",
  e.rationale = "Academic Technology runs the Verbit integration in Canvas Studio so faculty can request professional captions at no charge, and Cristian Alvarado handles one-off requests for other Canvas video. There is no formal request form, and the service provides no audio description.";

// 3c. Academic Technology's own faculty-facing accessibility documentation.
MATCH (i:Guidance {unique_id: "5f4e7f0c4c2e479e94f6ebd21c57dcc0"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-8.13-ins-sfsu"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 2, e.control = "internal",
  e.rationale = "Academic Technology's Canvas support pages teach faculty to scan with UDOIT, fix issues with UFIXIT and caption in Canvas Studio. Accessibility information is part of AT's standard support content.";

// ---------------------------------------------------------------------------
// 4. 8.14-ins: "Developed a process to provide ongoing professional development for employees
//    with ATI accessible instructional materials responsibilities."
//    SSU lists its student worker accessibility training here. SF State's nearest match is
//    the SFBRN Equidox training that Academic Technology's student workers took (5.13 note,
//    2026-08-03). Every item below is run by SFBRN or the CSU, so control is external.
// ---------------------------------------------------------------------------

MATCH (i:Service {unique_id: "c0f4056d62b74625b3b2646507c5d2a6"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-8.14-ins-sfsu"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 2, e.control = "external",
  e.rationale = "SFBRN gives SF State staff who remediate PDFs Equidox accounts with training, onboarding and one-on-one consultation. Academic Technology's student remediation workers took the Equidox training in summer 2026. It covers PDF remediation only.";

MATCH (i:Guidance {unique_id: "58dfba30ee8f4e16a09867afcbe3eb4c"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-8.14-ins-sfsu"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "external",
  e.rationale = "The California Community Colleges Accessibility Center offers free, self-paced accessibility courses to all CSU staff, and SFBRN lists them. These are the free materials this entry's note refers to. No record shows SF State staff with instructional materials duties completing them.";

MATCH (i:Guidance {unique_id: "bce9989c1bb04d82b88f0b0ec631487b"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-8.14-ins-sfsu"})
MERGE (i)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 1, e.control = "external",
  e.rationale = "The CSU WebAIM accessible document training is open to SF State employees, and a campus memo announced it. No record shows who from SF State attended.";

// ---------------------------------------------------------------------------
// 5. 8.1-ins: rate the existing Canvas remediation link, which is currently unrated.
// ---------------------------------------------------------------------------

MATCH (i:Process {unique_id: "fbbe88c1c4c74af6b6ae441ae351b513"})-[e:is_evidence_for]->(y:YearSuccessEvidence {year_identifier: "2025-2026-8.1-ins-sfsu"})
WHERE e.strength IS NULL
SET e.strength = 1, e.control = "internal",
  e.rationale = "Academic Technology emails each instructor before it remediates their course, and its tracking spreadsheet feeds per-department reports to chairs and deans. These are recurring accessibility messages to defined audiences. They are not a campaign, and no executive sponsor appears.";
