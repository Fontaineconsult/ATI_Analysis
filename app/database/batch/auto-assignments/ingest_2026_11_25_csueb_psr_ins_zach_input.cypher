// ingest_2026_11_25_csueb_psr_ins_zach_input.cypher
//
// Source: Zach Oshri's reply to Daniel Fontaine's email to the CSUEB ATI team asking for
// President's Summary Report input. Zach gave the Instructional Materials (ins) area's
// milestones (successes) and top priorities below Established. No MeetingMinutes.
//
// Year: 2025-2026, the reporting year.
//
// Sections:
//   1 Message, filed on 2025-2026-9.2-ins-csueb only (the Steering Committee reviews,
//     revises and approves the Instructional Materials Plan). User decision 2026-11-25.
//   2 Report + ins area summary (Cypher twin of get_or_create_priority_area_summary)
//   3 Area narratives (twin of save_presidents_summary_text, areas.ins.milestones/priorities)
//
// Cypher twins:
//   add_message: name unique, type, date_created, content, depreciated false,
//     include_in_report, created_by. from_person is set as well because Zach wrote the
//     email and Daniel entered it.
//   get_or_create_presidents_summary: report_identifier "<year>-<campus>-psr", status
//     "draft" (the class default), CampusPlan -[:has_presidents_summary]-> report.
//   get_or_create_priority_area_summary: summary_identifier "<report>-ins",
//     report -[:has_priority_area_summary]-> summary -[:summarizes]-> WorkingGroupPlan.
//
// Prose: the narratives are Zach's words. Writing-style rule for pasted text: keep the
// content, claims, point of view, tense and person. Only the email framing is removed
// (greeting, "Here's my input", the Verbit question, sign-off).
//
// Deliberately not done (user decision 2026-11-25): no has_top_priority or highlights
// edges yet. Prose only. The Verbit question is Daniel's to answer to Zach.

// ---------------------------------------------------------------- 1 message
MATCH (daniel:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MATCH (zach:Person {unique_id: "00ce88c5d3a44fb5a59987f2e9022286"})
MERGE (m:Message {name: "RE: CSUEB ATI President's Summary Report input (Zach Oshri)"})
ON CREATE SET m.unique_id = replace(randomUUID(), "-", ""),
  m.type = "e-mail",
  m.date_created = date("2026-11-25"),
  m.depreciated = false,
  m.include_in_report = false,
  m.file_path = "",
  m.uri_path = "",
  m.content = "Hi Dan,\n\nThanks for pulling this together. Here's my input.\n\nPriorities for 2026-27\n1. 1.6-ins: The adoption monitoring dashboard already calculates the adoption rate, OER and library coverage, and projected savings. I'll start sending a report each term to the Provost's office and the Affordable Learning Committee. Since the instructor reminders started in Fall 2026, those reports will also show whether the on-time adoption rate improves, which should help 1.1.\n2. 5.16-ins: I'll publish the integration review procedure (every request goes through canvas@csueastbay.edu and P2P) and keep a denial log. I'm also using a tracker to move the 28 Canvas vendors without a CSUBuy review through P2P, which should build the review records 5.15 and 6.9 are missing and back up 8.13.\n3. 4.5-ins: This fall I built an automation that pulls each alt media student's course content directly from Canvas. I'd like to document that route, including when staff get access relative to the start of instruction, and write the procedure with Accessibility Services. Since it's in both my Alternative Media CoP and Pamela's Disability Services CoP, it should work well as a joint effort.\n\nSuccesses for the president's report\n1. 4.3-ins reached Established, the only Instructional Materials indicator at that level. It covers the Canvas accessibility program: the readiness timeline, the course materials checklist, the ScreenSteps guides, 21 workshop sessions across Fall 2025 and Spring 2026, and hands-on remediation support.\n2. Our remediation operation. Every department has a UDOIT scorecard that refreshes nightly, and a team of student assistants remediates faculty Word, PowerPoint and PDF files and produces alternate media, with faculty requests coming in through one form. In 2025-26 the team worked on 5,446 files across 184 courses.\n3. The LTI accessibility gate. Every Canvas integration faculty requested in 2025-26 got an accessibility review before it went in. We turned away at least 12, and paid tools like Respondus and Watermark were reviewed again at renewal.\n\nOne question: automatic Verbit captioning for every new course shell went live in summer 2026, and it now adds audio description as well. Can that go in this year's report, or should it wait for next year's?\n\nThanks,\nZach\n\nThank you,\n\nZach Oshri\nATI Coordinator, CSU East Bay\n510-885-3884\nCSU East Bay ATI website: https://www.csueastbay.edu/ati/"
MERGE (m)-[:created_by]->(daniel)
MERGE (m)-[:from_person]->(zach);

MATCH (m:Message {name: "RE: CSUEB ATI President's Summary Report input (Zach Oshri)"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-9.2-ins-csueb"})
MERGE (y)-[:has_message]->(m);

// ---------------------------------------------------------------- 2 report + ins area
MATCH (cp:CampusPlan {plan_identifier: "2025-2026-csueb"})
MERGE (r:PresidentsSummaryReport {report_identifier: "2025-2026-csueb-psr"})
ON CREATE SET r.unique_id = replace(randomUUID(), "-", ""), r.status = "draft"
MERGE (cp)-[:has_presidents_summary]->(r);

MATCH (r:PresidentsSummaryReport {report_identifier: "2025-2026-csueb-psr"})
MATCH (w:WorkingGroupPlan {plan_identifier: "2025-2026-csueb-ins"})
MERGE (s:PriorityAreaSummary {summary_identifier: "2025-2026-csueb-psr-ins"})
ON CREATE SET s.unique_id = replace(randomUUID(), "-", "")
MERGE (r)-[:has_priority_area_summary]->(s)
MERGE (s)-[:summarizes]->(w);

// ---------------------------------------------------------------- 3 narratives
MATCH (s:PriorityAreaSummary {summary_identifier: "2025-2026-csueb-psr-ins"})
SET s.milestones_narrative = "1. 4.3-ins reached Established, the only Instructional Materials indicator at that level. It covers the Canvas accessibility program: the readiness timeline, the course materials checklist, the ScreenSteps guides, 21 workshop sessions across Fall 2025 and Spring 2026, and hands-on remediation support.\n2. Our remediation operation. Every department has a UDOIT scorecard that refreshes nightly, and a team of student assistants remediates faculty Word, PowerPoint and PDF files and produces alternate media, with faculty requests coming in through one form. In 2025-26 the team worked on 5,446 files across 184 courses.\n3. The LTI accessibility gate. Every Canvas integration faculty requested in 2025-26 got an accessibility review before it went in. We turned away at least 12, and paid tools like Respondus and Watermark were reviewed again at renewal.",
    s.priorities_narrative = "1. 1.6-ins: The adoption monitoring dashboard already calculates the adoption rate, OER and library coverage, and projected savings. I'll start sending a report each term to the Provost's office and the Affordable Learning Committee. Since the instructor reminders started in Fall 2026, those reports will also show whether the on-time adoption rate improves, which should help 1.1.\n2. 5.16-ins: I'll publish the integration review procedure (every request goes through canvas@csueastbay.edu and P2P) and keep a denial log. I'm also using a tracker to move the 28 Canvas vendors without a CSUBuy review through P2P, which should build the review records 5.15 and 6.9 are missing and back up 8.13.\n3. 4.5-ins: This fall I built an automation that pulls each alt media student's course content directly from Canvas. I'd like to document that route, including when staff get access relative to the start of instruction, and write the procedure with Accessibility Services. Since it's in both my Alternative Media CoP and Pamela's Disability Services CoP, it should work well as a joint effort.";
