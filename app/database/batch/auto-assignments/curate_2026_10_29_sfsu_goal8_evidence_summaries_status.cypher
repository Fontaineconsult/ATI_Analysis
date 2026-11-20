// curate_2026_10_29_sfsu_goal8_evidence_summaries_status.cypher
//
// Date: 2026-10-29
// Why: closes the maturity review of SF State's goal 8 instruction entries (2025-2026), run
// after curate_2026_10_29_sfsu_goal8_ins_rectify.cypher added 13 evidence links and
// curate_2026_10_29_sfsu_goal8_maturity_review_notes.cypher filed the recommendations as notes.
//
// Sections:
//   1. Evidence Summaries (admin_review_description) for all six entries. These render on the
//      public report under "Evidence Summary".
//   2. Status change: 8.1-ins from Defined to Initiated, at Daniel Fontaine's explicit request.
//      This is the only change the review supports. 8.3, 8.11, 8.12 and 8.13 hold at Defined,
//      and 8.14 holds at Initiated.
//
// The maturity-status-reviewer skill does not move status_is on its own. Section 2 is here
// because the user asked for the status changes in this file. It reproduces
// assign_status_to_yse in queries/evidence/update.py, which removes every status_is edge and
// connects the new StatusLevel, with no other side effects.
//
// Not done here, on purpose:
//   - ready_for_admin_review, administrative_review_complete and the approve flow are untouched.
//   - No admin reviewer notes and no Recommendation nodes.
//
// Previous Evidence Summaries, kept for rollback (8.1, 8.13 and 8.14 had none):
//
// 8.3-ins: "Faculty training on accessible instructional materials is genuinely happening at SF
// State, anchored by CEETL's JEDI PIE certificate series and Academic Technology's self-serve
// Canvas guidance covering UDOIT scans, captioning, and UFIXIT repairs. The Canvas guidance is
// the strongest single piece of evidence, though it needs further development, while the JEDI
// offerings touch accessibility only lightly and are rated accordingly. The material is spread
// across CEETL and AT rather than consolidated, and no formal process yet ties together how
// instructional materials are created, selected, adopted, and remediated — which is what the
// indicator ultimately asks for. Academic Technology's documentation catalog covers both
// authoring and remediation with practical format guidance, and the intent is a gradual shift
// toward shared faculty responsibility, but the catalog's publication is still in progress.
// Training is also text-and-web only so far, with a video-modality resource recommended. The
// campus holds at Defined: real, common practice with named owners, still informal and
// fragmented, with three open recommendations marking the road to Established."
//
// 8.11-ins: "Accessibility is directly integrated into SF State's faculty orientation: every new
// faculty member goes through a Universal Design session at the New Faculty Foundation,
// delivered in 2026 by the Director of Disability Studies, with the digital accessibility
// portion presented by Academic Technology's instructional designers. The 2026 agenda is on
// file and carries DPRC, digital accessibility, and UDL items, making this the most direct
// evidence of any indicator in the faculty development family. Two things keep it from
// Established: only one year's agenda is documented — the prior two years, which A. Chaudhuri
// has committed to sending, would show a standard practice rather than a good year — and
// attendance records that would turn "every new faculty member" from an assertion into a fact.
// DPRC's role also needs defining, since its formal presentation lapsed in 2026 to a greeting
// and testing-center tour. The path to Established is recorded as an open recommendation, and
// the work is evidentiary rather than programmatic: the practice itself is running well. The
// campus holds at Defined."
//
// 8.12-ins: "Accessibility has a real footprint in SF State's faculty development: every new
// faculty member encounters a Universal Design for Learning session at orientation, with
// Academic Technology presenting, and CEETL's JEDI PIE certificate series, Teaching Squares,
// and course-design offerings all run on schedule. The professional development courses
// themselves are built through a rigorous process that meets WCAG 2.2 standards — alt text,
// contrast, reviewed captions, multi-SME review — and route faculty to the DPRC and the Longmore
// Institute. What remains thin is the digital accessibility content inside those instruments:
// the Teaching Square is the best vehicle for it, but there is little evidence of what is
// actually communicated, and JEDI PIE still lacks direct guidance. This year settled the
// division of labor — Academic Technology now handles course-shell accessibility exclusively
// while CEETL covers course design broadly — but the procedure that decision implies has not
// yet been written down. Participation records and funded capacity for this work are also still
// outstanding. The campus holds at Defined: broad, consistent practice with clear ownership,
// not yet formalized or verified enough to claim Established."

// ---------------------------------------------------------------------------
// 1. Evidence Summaries
// ---------------------------------------------------------------------------

UNWIND [
  {y: "2025-2026-8.1-ins-sfsu",
   d: "SF State communicates about accessibility through individual offices rather than through a campus campaign. Academic Technology emails each instructor before it remediates their Canvas course, and it sends chairs and deans department reports on where course remediation stands. The Disability Programs and Resource Center (DPRC) presents to departments and sits on campus committees. A campus memo announced the CSU's WebAIM training on accessible documents. CEETL frames accessibility for faculty as a matter of student equity, which it reports reaches faculty better than a compliance mandate.\n\nThe indicator sits at Initiated because these messages come from separate offices on separate schedules. No one owns accessibility messaging for the campus, and no executive has sponsored a campaign."},
  {y: "2025-2026-8.3-ins-sfsu",
   d: "SF State has training materials for each step of making instructional materials accessible, spread across three units. Courses from CEETL, the Center for Equity and Excellence in Teaching and Learning, tell faculty to choose and create accessible content and to check publisher materials before adopting them, and one includes a short video on replacing PDFs. Academic Technology's Canvas guides teach faculty to scan a course with UDOIT, a checker that scores a course's accessibility, and to repair what it finds. The College of Professional and Global Education keeps its own job aids for checking and remediating course files. Academic Technology reviews every Canvas tool for accessibility before installing it, and the Academic Senate's timely textbook adoption policy gives the Disability Programs and Resource Center lead time to produce accessible versions. Faculty learn through written guides, online courses and face-to-face workshops.\n\nThe indicator sits at Defined because the practice is common and consistent but is not yet one process. Each unit maintains its own material, and no single document takes a faculty member from selecting a material through remediating it."},
  {y: "2025-2026-8.11-ins-sfsu",
   d: "Accessibility is part of SF State's orientation for new faculty. Every new faculty member attends a Universal Design session at the New Faculty Foundation, which CEETL, the Center for Equity and Excellence in Teaching and Learning, runs each August. The Director of Disability Studies led the session in 2026. Academic Technology's instructional designers present the digital accessibility portion, and the Disability Programs and Resource Center welcomes attendees and shows them its testing center. The 2026 agenda lists disability services, digital accessibility and Universal Design items.\n\nThe indicator sits at Defined because only the 2026 agenda is on record and no attendance records confirm who attends."},
  {y: "2025-2026-8.12-ins-sfsu",
   d: "SF State builds accessibility into faculty development through CEETL, the Center for Equity and Excellence in Teaching and Learning, and through Academic Technology. CEETL's JEDI PIE certificate treats disability justice as a core part of equitable teaching, and its second course carries a Universal Design for Learning module that about 50 faculty have completed. The certificate ends in a Teaching Square, where a cohort of up to 20 faculty apply Universal Design to their own courses, with stipends paid by a CSU Stanislaus grant and by CEETL. Every new faculty member meets the same material at the New Faculty Foundation orientation. In summer 2026 Academic Technology trained 12 faculty to rebuild their courses in DesignPLUS, a Canvas design tool with a built-in accessibility checker. The two units have agreed that Academic Technology handles accessibility inside Canvas course sites while CEETL covers course design.\n\nThe indicator sits at Defined because the practice is broad and owned but not written down. No document records how the two units divide the work, and no participation records are on file."},
  {y: "2025-2026-8.13-ins-sfsu",
   d: "Academic Technology at SF State makes accessibility part of how it runs Canvas, the campus learning management system. It installs no Canvas tool until the tool passes an accessibility review in BuyIT, the campus technology purchase review. Since spring 2026 its staff and student workers have remediated published courses, emailing each instructor before they start. Academic Technology measures that work weekly with UDOIT, a checker that scores each course's accessibility, and by late October 2026 it had removed about a fifth of the measured accessibility deficit. Faculty can request professional captions for Canvas Studio video at no charge. Academic Technology's support pages teach faculty to scan and fix their own courses.\n\nThe indicator sits at Defined because Academic Technology has not written down how it runs this work. Its pages explain the tools to faculty, but no document describes its own review, remediation and captioning processes."},
  {y: "2025-2026-8.14-ins-sfsu",
   d: "SF State trains the staff who remediate instructional materials through courses other organizations provide. In summer 2026 Academic Technology's student remediation workers took training in Equidox, a PDF remediation tool that the San Francisco Bay Region Network supplies with onboarding and one-on-one support. Free self-paced courses from the California Community Colleges Accessibility Center and the CSU's WebAIM training on accessible documents are open to the same staff.\n\nThe indicator sits at Initiated because staff take training when a tool or course becomes available, not on a set route. No record lists which courses a new remediation worker takes or who has completed them, and no budget supports the training."}
] AS r
MATCH (y:YearSuccessEvidence {year_identifier: r.y})
SET y.admin_review_description = r.d;

// ---------------------------------------------------------------------------
// 2. Status change: 8.1-ins, Defined -> Initiated.
//    Guarded on the current status, so a re-run, or a run after someone else has moved the
//    status, changes nothing.
// ---------------------------------------------------------------------------

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-8.1-ins-sfsu"})-[old:status_is]->(:StatusLevel {status_level: "Defined"})
MATCH (new:StatusLevel {status_level: "Initiated"})
DELETE old
MERGE (y)-[:status_is]->(new);
