// Ingest: SF State Academic Technology Advisory Committee (ATAC), 2026-09-08
// Source: MeetingMinutes 803f1d686dfd4bd5b174be58df4dd353
//   "Extracted Notes: Accessibility, ATI, and DesignPLUS" (ontology_ingested was false)
// Approved manifest: 2026-10-26, Daniel Fontaine.
//
// Recon findings
// - Minutes already anchored to 2025-2026-sfsu-ins, the Academic Technology community,
//   Andrew Roderick and Cristian Alvarado. Enriched, not re-created.
// - Spring and summer 2026 facts land on 2025-2026 YSEs. Fall 2026 work (files queue,
//   campus-wide DesignPLUS onboarding, evaluation study) is 2026-2027 practice: notes on
//   2025-2026 record it as status, and the one new implementation is wired to 2026-2027.
// - Prep guide 68593884164d4775aedf66312c5b9fc6 preps a later meeting; resulted_in not set.
//
// Identity
// - Jamie Lopez, Brandon York: created, sfsu, contributor, employed by Academic
//   Technology. Spelling from extracted notes: VERIFY.
// - Chris Bettinger, Angie (CPaGE), Kirill Chernomaz, Don Lucier, Rebecca Eisler: prose only.
//
// Judgment calls
// - Files/PDF queue routed to a Note on SFSU AT Canvas Remediation, not a new node.
// - Onboarding series wired to 2026-2027 6.5-ins and 8.13-ins only.
// - Title II deadline claim omitted (unverified legal claim).
// - AI platform plan moved to In Progress on Andrew's statement of joint evaluation.

// ---------------------------------------------------------------- people
MERGE (d:Department:OrgUnit {name: "Academic Technology"})
WITH d
MATCH (c:Campus {abbreviation: "sfsu"})
UNWIND ["Jamie Lopez", "Brandon York"] AS nm
MERGE (p:Person {name: nm})
ON CREATE SET p.unique_id = replace(randomUUID(), "-", ""), p.active = true, p.can_approve_yse = false,
  p.non_committee_member_active = false, p.ati_involvement = "contributor", p.title = "Instructional Designer",
  p.ati_role = "DesignPLUS instructional designer (name as heard, verify spelling)"
MERGE (p)-[:works_at_campus]->(c)
MERGE (d)-[:employs]->(p);

// ---------------------------------------------------------------- implementation
MERGE (g:Guidance {title: "DesignPLUS Faculty Onboarding Series (Academic Technology)"})
ON CREATE SET g.unique_id = replace(randomUUID(), "-", ""), g.retired = false,
  g.description = "Academic Technology's faculty onboarding for DesignPLUS at SF State: three cumulative one-hour live online sessions taken in sequence, offered either across several days or as a single-day intensive. The sessions cover adapting existing course content into DesignPLUS templates and using its built-in accessibility checker.";

MATCH (g:Guidance {title: "DesignPLUS Faculty Onboarding Series (Academic Technology)"})
MATCH (cop:CommunityOfPractice {name: "Academic Technology"})
MERGE (g)-[:accountable_community]->(cop);

MATCH (g:Guidance {title: "DesignPLUS Faculty Onboarding Series (Academic Technology)"})
UNWIND ["Jamie Lopez", "Brandon York"] AS nm
MATCH (p:Person {name: nm})
MERGE (p)-[w:worked_on {role_handle: "role:instructor-trainer"}]->(g)
ON CREATE SET w.added_date = date("2026-10-26"), w.note = "Presented and runs DesignPLUS onboarding (ATAC 2026-09-08)";

MATCH (pr:Project {title: "DesignPLUS Rollout (Academic Technology)"})
UNWIND ["Jamie Lopez", "Brandon York"] AS nm
MATCH (p:Person {name: nm})
MERGE (p)-[w:worked_on {role_handle: "role:designer"}]->(pr)
ON CREATE SET w.added_date = date("2026-10-26"), w.note = "Supports the DesignPLUS pilot faculty (ATAC 2026-09-08)";

MATCH (g:Guidance {title: "DesignPLUS Faculty Onboarding Series (Academic Technology)"})
UNWIND [
  {y: "2026-2027-6.5-ins-sfsu", r: "Training for faculty redesigning courses in DesignPLUS, with the accessibility checker taught inside the design flow."},
  {y: "2026-2027-8.13-ins-sfsu", r: "Academic Technology built accessibility checking into its own faculty onboarding for a campus-wide LMS tool."}
] AS row
MATCH (y:YearSuccessEvidence {year_identifier: row.y})
MERGE (g)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 2, e.control = "internal", e.rationale = row.r, e.satisfies = [];

// ---------------------------------------------------------------- plans
MATCH (p:Plan {name: "SFSU: Pursue CSUEB AI remediation platform via SFBRN"})
SET p.plan_status = "In Progress";

MATCH (wgp:WorkingGroupPlan {plan_identifier: "2025-2026-sfsu-ins"})
MATCH (ay:AcademicYear {name: "2025-2026"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-6.5-ins-sfsu"})
MERGE (p:Plan {description: "Academic Technology, with faculty sponsor Chris Bettinger, is to finish the longitudinal evaluation comparing DesignPLUS courses with non-DesignPLUS versions of the same courses. Done when the post-spring results are written up and shared, including any accessibility measure, so the pre- and post-redesign Output the 6.5-ins bar asks for exists."})
ON CREATE SET p.unique_id = replace(randomUUID(), "-", ""), p.name = "SFSU: Complete the DesignPLUS effectiveness evaluation",
  p.plan_status = "In Progress", p.is_key_plan = false, p.is_campus_plan = false, p.abandoned = false
MERGE (wgp)-[:includes_plan]->(p)
MERGE (p)-[:in_academic_year]->(ay)
MERGE (p)-[:furthers_yse]->(y);

// ---------------------------------------------------------------- notes
UNWIND [
  {name: "sfsu-udoit-score-rise-sep-2026-yse:2025-2026-6.8-ins-sfsu-3c71a9e2", y: "2025-2026-6.8-ins-sfsu", impl: "SFSU AT Canvas Remediation",
   content: "Canvas remediation results reported to ATAC (2026-09-08, C. Alvarado): Academic Technology ran spring 2026 Canvas courses through UDOIT, which scans a course for accessibility issues, and UFIXIT, which repairs common issues in place. The average course accessibility score rose from about 71% in spring to the 80s by summer, measured as an average of course averages. Most courses landed in the high 80s to low 90s, and some outlier courses improved less. Common fixes were missing alt text, wrong heading levels, insufficient color contrast, and bold or sized text used in place of headings. The scan covers all course text, including announcements."},
  {name: "sfsu-udoit-scan-cycle-sep-2026-yse:2025-2026-6.7-ins-sfsu-8e24f0b5", y: "2025-2026-6.7-ins-sfsu", impl: null,
   content: "Automated evaluation (ATAC 2026-09-08): Academic Technology scanned published spring 2026 Canvas courses with UDOIT and reported the score change from about 71% to the 80s by summer. The July 2026 program status note describes batch UDOIT scans each term. No manual evaluation method was reported at ATAC, and no written scan schedule is on record."},
  {name: "sfsu-files-queue-sep-2026-yse:2025-2026-5.13-ins-sfsu-d5a3c817", y: "2025-2026-5.13-ins-sfsu", impl: "SFSU AT Canvas Remediation",
   content: "Files and PDF remediation status (ATAC 2026-09-08): files were out of scope in 2025-2026. In fall 2026 Academic Technology started a UDOIT-based scan that builds a files queue, bulk-downloads flagged files, remediates them with Adobe Acrobat's accessibility tools, and re-uploads them to the course. Most flagged files are PDFs accumulated in Canvas over many years. Acrobat works on documents with standard structure. Whiteboard-drawing images and mathematical formulas have no remediation path yet; AT says it has an approach in mind."},
  {name: "sfsu-designplus-pilot-sep-2026-yse:2025-2026-6.5-ins-sfsu-71b6c4d0", y: "2025-2026-6.5-ins-sfsu", impl: "DesignPLUS Rollout (Academic Technology)",
   content: "DesignPLUS pilot (ATAC 2026-09-08, A. Roderick, J. Lopez, B. York): DesignPLUS was piloted over summer 2026 with 12 faculty across disciplines, each of whom redesigned at least one fall course. Pilot faculty record showcase videos of redesigned courses, published on the DesignPLUS webpage. DesignPLUS includes an accessibility checker that flags issues such as heading problems inside the design flow, which AT presented as part of its Title II work. CPaGE is examining DesignPLUS for its fully online degree completion program. AT is running a longitudinal evaluation with faculty sponsor Chris Bettinger that compares DesignPLUS courses with non-DesignPLUS versions of the same courses."},
  {name: "sfsu-atac-ati-report-sep-2026-yse:2025-2026-8.13-ins-sfsu-2f9e6a14", y: "2025-2026-8.13-ins-sfsu", impl: null,
   content: "ATI progress at ATAC (2026-09-08): Academic Technology reported ATI progress to the Academic Technology Advisory Committee, covering Canvas remediation results, the new files queue, and the DesignPLUS accessibility checker. Whether ATI is a standing ATAC agenda item is not confirmed."},
  {name: "sfsu-at-faculty-materials-sep-2026-yse:2025-2026-8.3-ins-sfsu-a40d5e97", y: "2025-2026-8.3-ins-sfsu", impl: null,
   content: "Faculty training materials (ATAC 2026-09-08, C. Alvarado): Academic Technology plans to release online tutorials and videos later in fall 2026 so faculty can make their own course materials accessible, with face-to-face workshops possible for some topics. AT's stated reason is that it cannot remediate every course indefinitely, especially new materials. Nothing had shipped as of the meeting."}
] AS row
MATCH (y:YearSuccessEvidence {year_identifier: row.y})
MATCH (mm:MeetingMinutes {unique_id: "803f1d686dfd4bd5b174be58df4dd353"})
MATCH (daniel:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n:Note {name: row.name})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""), n.content = row.content, n.date_created = date("2026-10-26"), n.include_in_report = true, n.depreciated = false
MERGE (y)-[:has_note]->(n)
MERGE (mm)-[:has_note]->(n)
MERGE (n)-[:created_by]->(daniel)
WITH n, row WHERE row.impl IS NOT NULL
MATCH (i {title: row.impl})
MERGE (i)-[:is_documented_by]->(n);

// ---------------------------------------------------------------- stamp
MATCH (mm:MeetingMinutes {unique_id: "803f1d686dfd4bd5b174be58df4dd353"})
SET mm.ontology_ingested = true, mm.ontology_ingest_date = date("2026-10-26"),
  mm.ontology_ingest_note = "6 notes (3 also on implementations), 2 people created (Jamie Lopez, Brandon York, verify spelling), 1 Guidance created (DesignPLUS Faculty Onboarding Series, wired to 2026-2027 6.5 and 8.13), DesignPLUS Rollout enriched with 2 worked_on, 1 plan created (DesignPLUS effectiveness evaluation), 1 plan moved to In Progress (CSUEB AI platform via SFBRN). 0 of 9 open SFSU queries settled.";
