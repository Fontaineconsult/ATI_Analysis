// Ingest: SF State Instructional Materials end-of-year check-in, 2026-10-26
// Source: app/database/ontology/raw_transcripts/
//   "SFSU Instructional Materials end of year check-in transcript_2026-10-26.txt" (ASR, 22 min)
//   plus the screenshot Cristian Alvarado shared in chat (UDOIT "ATI points", fall 2026).
// Prep guide: InterviewGuide 68593884164d4775aedf66312c5b9fc6
//   (interviews/2026-10-26-sfsu-academic-technology-final-update.md).
// Approved manifest: 2026-10-26, Daniel Fontaine.
//
// Recon findings
// - No MeetingMinutes existed for this meeting. One is created under 2025-2026-sfsu-ins.
// - Reporting year is 2025-2026. Fall 2026 facts land as status Notes on 2025-2026 YSEs,
//   and the fall 2026 Metric is included in 2025-2026, following the Pope Tech precedent.
// - Canvas Studio Professional Captioning (Verbit) evidenced nothing. Its integration plan
//   was completed in 2024-2025, so the service ran in 2025-2026 and is wired to 5.11-ins.
// - 0 of 9 open SF State Queries settled. 62029013 (DPRC to AT notification) gets a status
//   note and stays open. f9d8aa83 (SFBRN hosting) is unchanged. AT's view is in a Note.
//
// Identity (ASR speaker labels)
// - Speaker 2 Daniel Fontaine, Speaker 5 Cristian Alvarado, Speaker 6 Andrew Roderick,
//   Speaker 4 Amanda McGowan (confirmed by Daniel). Others are ASR fragments.
// - ASR garbles: "Dfk" = DPRC, "Seattle" = CEETL, "by IT" = BuyIT.
// - Kevin Connor named, not present. No people created.
//
// Judgment calls
// - LTI intake through BuyIT is S1 from its operator and becomes a Process.
// - The PDF remediation tool is still in development, so it is a Plan, not an implementation.
// - Tracking evidences 6.8-ins (Output, strength 2) and 6.7-ins (automated half only, strength 1).
// - The BuyIT retirement gap is a Concern: nobody named a replacement.
// - Daniel's wish to standardize ATI points across campuses is a Note on the Tracking.
// - The 7.5-ins note claiming QLT faculty must verify accessibility is deprecated, on
//   Daniel's instruction, because Andrew said SF State left QLT peer review years ago.
// - No new Notes on 7.5-ins or 8.3-ins, which carry admin review flags.
// - Status levels are not changed. 6.4-ins is flagged for /maturity-status-reviewer.

// ---------------------------------------------------------------- minutes
MATCH (wgp:WorkingGroupPlan {plan_identifier: "2025-2026-sfsu-ins"})
MATCH (cop:CommunityOfPractice {name: "Academic Technology"})
MATCH (daniel:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (mm:MeetingMinutes {title: "SF State Instructional Materials Check-in 10/26"})
ON CREATE SET mm.unique_id = replace(randomUUID(), "-", ""),
  mm.meeting_date = date("2026-10-26"), mm.date_created = date("2026-10-26"),
  mm.content = "# SF State Instructional Materials Check-in, 2026-10-26\n**Present:** Daniel Fontaine, Cristian Alvarado, Andrew Roderick, Amanda McGowan\n\nEnd-of-year check-in on open Academic Technology evidence for 2025-2026.\n\n## Verbit\n- The contract expansion is in procurement. The plan is a split admin with DPRC on DPRC's existing account.\n- Cristian uses the DPRC instance for Canvas Studio and handles one-off caption requests for non-Studio video. Captions only, no audio description.\n- No formal request form. DPRC has referred two faculty.\n\n## DesignPLUS\n- A small pilot group is being onboarded face to face. Accessibility training is part of onboarding.\n- Self-service onboarding materials are due before spring 2026-2027.\n- Andrew: a long-term, roughly three-year capacity project. Next step is one or two departments sharing a template. The CSU may add DesignPLUS to the standard license package.\n\n## Canvas remediation\n- Fall 2026 courses are in progress, content first. Kevin Connor runs day-to-day remediation under his position description. Six student workers, three doing most of the work, at the main help desk.\n- A student-built tool sends UDOIT-flagged files to the Adobe PDF Services API, with a manual check before replacement in Canvas. Still in development. API access was in the existing Adobe contract and was switched on with ITS.\n- Cristian shared the ATI points sheet: 2,463 fall courses, 21.7% of points removed, average score 74.4% to 79.5%.\n- AT judged hosting the CSUEB AI remediation platform internally harder than setting it up at the SFBRN level.\n\n## Other items\n- DPRC to AT course notification is still by email.\n- Syllabus tool: supported, not promoted.\n- QLT/QM is not pushed. SF State left the formal peer review years ago. UDL 3.0 through CEETL is the stronger link.\n- Documentation catalog: ongoing, nothing public.\n- LTI tools go through BuyIT for security and accessibility review. Publisher tools reach faculty through the bookstore and bypass procurement. The BuyIT retirement removes this gate. Amanda: SSU and CSUEB review LTIs as $0 eRECs.\n\n## Next\n- Daniel sends follow-up questions by email and final admin review links. Andrew asked for them early so AT can target support documentation."
MERGE (mm)-[:minutes_under_plan]->(wgp)
MERGE (mm)-[:pertains_to]->(cop)
MERGE (mm)-[:minutes_recorded_by]->(daniel);

MATCH (mm:MeetingMinutes {title: "SF State Instructional Materials Check-in 10/26"})
UNWIND ["a1d223af-c7aa-466b-bf54-47f0a199696d", "222fd2f1-fca7-4cfd-a339-3650825338a5",
        "1dbfb5e2-7f09-40c4-a3c3-80608badc331", "538d0f04e2814aa8819bebad3f93325b"] AS uid
MATCH (p:Person {unique_id: uid})
MERGE (p)-[:participated_in]->(mm);

MATCH (g:InterviewGuide {unique_id: "68593884164d4775aedf66312c5b9fc6"})
MATCH (mm:MeetingMinutes {title: "SF State Instructional Materials Check-in 10/26"})
MERGE (g)-[:resulted_in]->(mm);

// ---------------------------------------------------------------- implementations
MERGE (p:Process {title: "Canvas LTI Accessibility Gate via BuyIT (Academic Technology)"})
ON CREATE SET p.unique_id = replace(randomUUID(), "-", ""), p.retired = false,
  p.description = "Academic Technology routes every request to add an LTI tool to Canvas at SF State through BuyIT, where it is checked for security and accessibility. AT installs no LTI tool without a completed BuyIT review.";

MATCH (p:Process {title: "Canvas LTI Accessibility Gate via BuyIT (Academic Technology)"})
MATCH (cristian:Person {unique_id: "222fd2f1-fca7-4cfd-a339-3650825338a5"})
MATCH (cop:CommunityOfPractice {name: "Academic Technology"})
MERGE (p)-[:owned_by]->(cristian)
MERGE (p)-[:accountable_community]->(cop);

MATCH (p:Process {title: "Canvas LTI Accessibility Gate via BuyIT (Academic Technology)"})
UNWIND [
  {y: "2025-2026-5.16-ins-sfsu", c: "external", r: "No LTI tool enters Canvas without a BuyIT security and accessibility review. The accessibility review itself is run outside Academic Technology."},
  {y: "2025-2026-8.13-ins-sfsu", c: "internal", r: "Academic Technology made an accessibility review a condition of its own LTI installation work."}
] AS row
MATCH (y:YearSuccessEvidence {year_identifier: row.y})
MERGE (p)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 2, e.control = row.c, e.rationale = row.r, e.satisfies = [];

MATCH (s:Service {unique_id: "0f258247dfae4dbaacee939188eaf943"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.11-ins-sfsu"})
MERGE (s)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 2, e.control = "internal", e.satisfies = [],
  e.rationale = "Professional captioning for Canvas Studio video ran in 2025-2026. It covers captions only, with no audio description and no formal request path.";

// ---------------------------------------------------------------- tracking + metric
MERGE (t:Tracking {title: "SFSU Canvas ATI Points (UDOIT)"})
ON CREATE SET t.unique_id = replace(randomUUID(), "-", ""), t.retired = false,
  t.description = "A dated series of SF State's Canvas course accessibility deficit, measured in ATI points from UDOIT scores. For each published course, ATI points are the number of enrolled students times 100 minus the course's UDOIT score. Academic Technology keeps the series weekly, one Metric per snapshot.";

MATCH (t:Tracking {title: "SFSU Canvas ATI Points (UDOIT)"})
MATCH (cristian:Person {unique_id: "222fd2f1-fca7-4cfd-a339-3650825338a5"})
MATCH (cop:CommunityOfPractice {name: "Academic Technology"})
MERGE (t)-[:owned_by]->(cristian)
MERGE (t)-[:accountable_community]->(cop);

MATCH (t:Tracking {title: "SFSU Canvas ATI Points (UDOIT)"})
UNWIND [
  {y: "2025-2026-6.8-ins-sfsu", s: 2, r: "The record the remediation work leaves behind: points removed per week across all published fall courses, weighted by enrollment."},
  {y: "2025-2026-6.7-ins-sfsu", s: 1, r: "The weekly series records automated UDOIT evaluation of every published course. It does not cover manual techniques."}
] AS row
MATCH (y:YearSuccessEvidence {year_identifier: row.y})
MERGE (t)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = row.s, e.control = "internal", e.rationale = row.r, e.satisfies = [];

MATCH (t:Tracking {title: "SFSU Canvas ATI Points (UDOIT)"})
MATCH (ay:AcademicYear {name: "2025-2026"})
MERGE (m:Metric {composite_key: "2025-2026_canvas_ati_points_sfsu_2026-10-23"})
ON CREATE SET m.unique_id = replace(randomUUID(), "-", ""),
  m.name = "Canvas ATI points remaining (sfsu)",
  m.metric_type = "tabular",
  m.measured_on = date("2026-10-23"),
  m.single_value = "1741003",
  m.include_in_report = true,
  m.description = "ATI points remaining across 2,463 fall 2026 SF State Canvas courses with enrollment, as of 2026-10-23. 482,419 of 2,217,494 starting points were removed (21.7%), and the average UDOIT score rose from 74.4% to 79.5%. The stored JSON holds the weekly series from 2026-08-28. The sheet labels its chart SU26 and its table FA26, and its first weekly row (2,223,422) differs from its starting total (2,217,494).",
  m.value_dict = '{"schema": "canvas-ati-points/1", "campus": "sfsu", "term": "FA26", "as_of": "2026-10-23", "source": "Academic Technology spreadsheet, screenshot shared 2026-10-26 by C. Alvarado", "formula": "ATI points = (# of students in class) * (100 - UDOIT score)", "courses": 2463, "starting_points": 2217494, "points_removed": 482419, "points_remaining": 1741003, "percent_completed": 21.7, "starting_avg_score": 74.4, "current_avg_score": 79.5, "weekly_points_remaining": [{"date": "2026-08-28", "points": 2223422}, {"date": "2026-09-04", "points": 2223422}, {"date": "2026-09-11", "points": 2223422}, {"date": "2026-09-18", "points": 2223422}, {"date": "2026-09-25", "points": 2223422}, {"date": "2026-10-02", "points": 2198874}, {"date": "2026-10-09", "points": 2009183}, {"date": "2026-10-16", "points": 1879468}, {"date": "2026-10-23", "points": 1741003}]}'
MERGE (m)-[:measured_in_year]->(ay)
MERGE (t)-[r:has_metric]->(m)
ON CREATE SET r.included_in_years = ["2025-2026"], r.excluded_from_years = [],
  r.added_date = date("2026-10-26"), r.modified_date = date("2026-10-26");

// ---------------------------------------------------------------- plans
MATCH (ay:AcademicYear {name: "2025-2026"})
UNWIND [
  {name: "SFSU: Execute the expanded Verbit captioning contract", y: "2025-2026-5.11-ins-sfsu",
   d: "Academic Technology and DPRC are to complete the expanded Verbit contract, now in procurement, and set up shared administration of DPRC's existing Verbit account. Done when the contract is signed and Academic Technology holds admin access under it."},
  {name: "SFSU: Publish DesignPLUS self-service onboarding materials", y: "2025-2026-6.5-ins-sfsu",
   d: "Academic Technology is to turn what the fall pilot faculty needed into self-service DesignPLUS onboarding materials, including its accessibility tools. Done when the materials are published for faculty before the start of the spring semester."},
  {name: "SFSU: Release the Acrobat API PDF remediation tool", y: "2025-2026-5.13-ins-sfsu",
   d: "Academic Technology is to finish testing the student-built tool that sends UDOIT-flagged course files to the Adobe PDF Services API, checks the result by hand, and replaces the file in Canvas. Done when the tool runs on courses beyond the test set."}
] AS row
MATCH (y:YearSuccessEvidence {year_identifier: row.y})
MERGE (p:Plan {description: row.d})
ON CREATE SET p.unique_id = replace(randomUUID(), "-", ""), p.name = row.name,
  p.plan_status = "In Progress", p.is_key_plan = false, p.is_campus_plan = true, p.abandoned = false
MERGE (p)-[:in_academic_year]->(ay)
MERGE (p)-[:furthers_yse]->(y);

// ---------------------------------------------------------------- queries
MERGE (q:Query {question: "Will Academic Technology share the PDF remediation tool's code once development is finished?"})
ON CREATE SET q.unique_id = replace(randomUUID(), "-", ""), q.status = "open",
  q.category = "artifact_request", q.date_raised = date("2026-10-26"),
  q.detail = "The tool is in development and has run only on test courses. Cristian Alvarado said it will be shared once it is ready.";

MERGE (q:Query {question: "Will Academic Technology provide written documentation of its Canvas remediation process, standards and student-worker training?"})
ON CREATE SET q.unique_id = replace(randomUUID(), "-", ""), q.status = "open",
  q.category = "artifact_request", q.date_raised = date("2026-10-26"),
  q.detail = "Written process documentation is the Procedures element that 6.8-ins and 6.7-ins need for Established. The remediation spreadsheet is the only internal artifact shared so far.";

MATCH (wgp:WorkingGroupPlan {plan_identifier: "2025-2026-sfsu-ins"})
MATCH (daniel:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MATCH (cristian:Person {unique_id: "222fd2f1-fca7-4cfd-a339-3650825338a5"})
UNWIND [
  {q: "Will Academic Technology share the PDF remediation tool's code once development is finished?", y: "2025-2026-5.13-ins-sfsu"},
  {q: "Will Academic Technology provide written documentation of its Canvas remediation process, standards and student-worker training?", y: "2025-2026-6.8-ins-sfsu"}
] AS row
MATCH (q:Query {question: row.q})
MATCH (y:YearSuccessEvidence {year_identifier: row.y})
MERGE (q)-[:raised_under_plan]->(wgp)
MERGE (q)-[:addresses_evidence]->(y)
MERGE (q)-[:query_raised_by]->(daniel)
MERGE (q)-[:answerable_by]->(cristian);

// ---------------------------------------------------------------- concern + recommendation
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.16-ins-sfsu"})
MATCH (andrew:Person {unique_id: "1dbfb5e2-7f09-40c4-a3c3-80608badc331"})
MERGE (y)-[:has_concern]->(c:Concern {concern: "When BuyIT is retired, SF State loses the step that sends LTI requests to accessibility review."})
ON CREATE SET c.unique_id = replace(randomUUID(), "-", ""), c.status = "open", c.date_raised = date("2026-10-26"),
  c.detail = "BuyIT is the only step that puts an LTI request in front of an accessibility review at SF State. LTI and publisher tools do not otherwise pass through procurement. No replacement step has been named for when BuyIT is retired. No unit owns the decision, and Sonoma State's $0 eREC route was judged not comparable."
MERGE (c)-[:raised_by]->(andrew);

MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-5.16-ins-sfsu"})
MATCH (daniel:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (y)-[:has_recommendation]->(r:Recommendation {recommendation: "Inventory the LTI tools installed in Canvas and review each for accessibility."})
ON CREATE SET r.unique_id = replace(randomUUID(), "-", ""), r.status = "open", r.date_created = date("2026-10-26"),
  r.detail = "A current list of the LTI tools installed in SF State's Canvas exists. Each tool on it has an accessibility review on record. The review can follow CSU East Bay's LTI workflow. Academic Technology holds the installed list and owes the first move."
MERGE (r)-[:created_by]->(daniel);

// ---------------------------------------------------------------- notes
UNWIND [
  {name: "sfsu-verbit-operation-oct-2026-yse:2025-2026-5.11-ins-sfsu-6a2d91f3", y: "2025-2026-5.11-ins-sfsu", impl: "0f258247dfae4dbaacee939188eaf943",
   content: "Verbit at SF State (2026-10-26, C. Alvarado): Academic Technology uses DPRC's Verbit account for Canvas Studio captions. Cristian also handles one-off caption requests for non-Studio video inside Canvas. Service is captions only, with no audio description. AT used Verbit to settle the YouTube smart player question. There is no formal request form. DPRC has referred two faculty whose needs it could not meet. DPRC also captions course video itself for remediation. AT expects other public video to come under the campus-wide license once the expanded contract is signed."},
  {name: "sfsu-remediation-staffing-oct-2026-yse:2025-2026-6.8-ins-sfsu-b47e0c25", y: "2025-2026-6.8-ins-sfsu", impl: "fbbe88c1c4c74af6b6ae441ae351b513",
   content: "Canvas remediation staffing and progress (2026-10-26, C. Alvarado): Kevin Connor runs day-to-day Canvas remediation, and the work is in his position description. Six student workers help, with three doing most of the work, at the main help desk between customers. Fall 2026 courses are in progress with a content first pass, as in spring. The ATI points sheet showed 21.7% of points removed as of 2026-10-23. PDF remediation has run only on test courses."},
  {name: "sfsu-pdf-api-tool-oct-2026-yse:2025-2026-5.13-ins-sfsu-0c93e8a7", y: "2025-2026-5.13-ins-sfsu", impl: "fbbe88c1c4c74af6b6ae441ae351b513",
   content: "PDF remediation tool (2026-10-26, C. Alvarado): a student in Academic Technology built a tool that collects the files UDOIT flags, sends them to the Adobe PDF Services API, and returns them for a manual check before one action replaces the file in Canvas. API access was already in SF State's Adobe contract but had been switched off, and AT worked with ITS to enable it. The tool is in development and has run on a handful of test courses."},
  {name: "sfsu-ai-platform-hosting-view-oct-2026-yse:2025-2026-6.8-ins-sfsu-e15a7d40", y: "2025-2026-6.8-ins-sfsu", impl: "04497112-595e-4ab6-8baa-7290e51cd4c8",
   content: "CSUEB AI document remediation platform (2026-10-26, C. Alvarado): after the demo with Zach Oshri, Academic Technology discussed hosting the tool internally. AT judged that harder than recommending the tool be set up at the SFBRN level. There was no follow-up with Zach after the demo."},
  {name: "sfsu-dprc-at-notification-oct-2026-yse:2025-2026-6.2-ins-sfsu-7f3b2c18", y: "2025-2026-6.2-ins-sfsu", impl: null,
   content: "DPRC to AT course notification (2026-10-26, C. Alvarado): there is still no formal route for DPRC to tell Academic Technology that a course needs to be made accessible. Requests arrive by email."},
  {name: "sfsu-designplus-long-term-oct-2026-yse:2025-2026-6.5-ins-sfsu-92c4d6b1", y: "2025-2026-6.5-ins-sfsu", impl: "35047370-8694-40a6-8e99-f145e46dbd6b",
   content: "DesignPLUS scope (2026-10-26, C. Alvarado and A. Roderick): Academic Technology treats accessibility in DesignPLUS as a future project. Current work onboards a small faculty group in face-to-face workshops, which include the DesignPLUS accessibility tools, and has no written documentation yet. Andrew described DesignPLUS as an emergent, roughly three-year capacity project rather than core practice. AT onboards faculty about a semester before a redesigned site goes live. The next step is one or two departments sharing a template across their courses. The CSU is considering DesignPLUS for its standard licensed tool package, and AT has presented it at systemwide forums."},
  {name: "sfsu-syllabus-tool-status-oct-2026-yse:2025-2026-6.5-ins-sfsu-3d8f1a62", y: "2025-2026-6.5-ins-sfsu", impl: "5bbc94b5-87ff-4bc9-a620-974810b84679",
   content: "Accessible Syllabus Tool status (2026-10-26, C. Alvarado): Academic Technology supports the tool and fixes it when it breaks. AT does not promote it."},
  {name: "sfsu-qlt-not-pushed-oct-2026-yse:2025-2026-6.4-ins-sfsu-c2e75b09", y: "2025-2026-6.4-ins-sfsu", impl: null,
   content: "QLT and QM at SF State (2026-10-26, A. Roderick): Academic Technology does not push QLT or Quality Matters. Their content is embedded in AT and CEETL training. SF State withdrew from the formal peer review in the Chancellor's Office-funded online course services program several years ago. Andrew sees UDL 3.0, which CEETL is taking on in its equity training, as a stronger pedagogical link than QLT."},
  {name: "sfsu-at-catalog-status-oct-2026-yse:2025-2026-4.3-ins-sfsu-58a0e4d7", y: "2025-2026-4.3-ins-sfsu", impl: "92ae431c87f747c4a0946ef396700ba9",
   content: "AT documentation catalog (2026-10-26, C. Alvarado): the accessibility training portal is an ongoing project. Nothing is public yet."},
  {name: "sfsu-publisher-tools-bypass-oct-2026-yse:2025-2026-5.15-ins-sfsu-a9d16f34", y: "2025-2026-5.15-ins-sfsu", impl: null,
   content: "Publisher tools (2026-10-26, A. Roderick): faculty request publisher tools through the bookstore, which bypasses procurement. Academic Technology moved LTI installs into BuyIT, which took years. Andrew said BuyIT's retirement removes that control."},
  {name: "ssu-lti-zero-dollar-erec-oct-2026-yse:2025-2026-5.16-ins-ssu-4e0b7c95", y: "2025-2026-5.16-ins-ssu", impl: null,
   content: "LTI review route (2026-10-26, A. McGowan): Sonoma State submits LTI tools in the P2P system as $0 eRECs. That routes them to accessibility and security review even though no purchase is involved."},
  {name: "csueb-lti-zero-dollar-erec-oct-2026-yse:2025-2026-5.16-ins-csueb-d61f2a83", y: "2025-2026-5.16-ins-csueb", impl: null,
   content: "LTI review route (2026-10-26, A. McGowan): CSU East Bay submits LTI tools in the P2P system as $0 eRECs. That routes them to accessibility and security review even though no purchase is involved."},
  {name: "sfsu-ati-points-standardize-oct-2026-yse:2025-2026-6.8-ins-sfsu-1b5c8e27", y: "2025-2026-6.8-ins-sfsu", impl: "TRACKING",
   content: "ATI points measure (2026-10-26): Daniel Fontaine wants the ATI points measure used at all three SFBRN campuses so each reports the same number against the same expectation. Daniel asked for a snapshot of fall courses and semester snapshots at year end to track change."}
] AS row
MATCH (y:YearSuccessEvidence {year_identifier: row.y})
MATCH (mm:MeetingMinutes {title: "SF State Instructional Materials Check-in 10/26"})
MATCH (daniel:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (n:Note {name: row.name})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""), n.content = row.content, n.date_created = date("2026-10-26"), n.include_in_report = true, n.depreciated = false
MERGE (y)-[:has_note]->(n)
MERGE (mm)-[:has_note]->(n)
MERGE (n)-[:created_by]->(daniel)
WITH n, row WHERE row.impl IS NOT NULL
OPTIONAL MATCH (i {unique_id: row.impl})
OPTIONAL MATCH (t:Tracking {title: "SFSU Canvas ATI Points (UDOIT)"}) WHERE row.impl = "TRACKING"
WITH n, coalesce(i, t) AS target WHERE target IS NOT NULL
MERGE (target)-[:is_documented_by]->(n);

MATCH (q:Query {unique_id: "62029013177f475b942492a928ff658b"})
MATCH (n:Note {name: "sfsu-dprc-at-notification-oct-2026-yse:2025-2026-6.2-ins-sfsu-7f3b2c18"})
MERGE (q)-[:has_note]->(n);

// ---------------------------------------------------------------- deprecate stale note
MATCH (n:Note {unique_id: "2045e6cd-3f74-4e0a-8e00-b173f9fac67c"})
SET n.depreciated = true, n.depreciated_date = date("2026-10-26");

// ---------------------------------------------------------------- stamp
MATCH (mm:MeetingMinutes {title: "SF State Instructional Materials Check-in 10/26"})
SET mm.ontology_ingested = true, mm.ontology_ingest_date = date("2026-10-26"),
  mm.ontology_ingest_note = "Minutes created. 13 notes (9 also on an implementation, plan, tracking or query). 1 Process created (Canvas LTI Accessibility Gate via BuyIT, on 5.16 and 8.13). Verbit service wired to 5.11. 1 Tracking + 1 Metric created (SFSU Canvas ATI Points, on 6.8 and 6.7). 3 plans, 2 artifact_request queries, 1 concern, 1 recommendation created. 1 stale 7.5 note deprecated. 0 of 9 open SFSU queries settled.";
