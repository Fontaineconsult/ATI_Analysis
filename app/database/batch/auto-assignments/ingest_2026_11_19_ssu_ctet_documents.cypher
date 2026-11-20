// ingest_2026_11_19_ssu_ctet_documents.cypher
//
// Source: five files Tim Hensel sent from CTET on or before 2026-11-19. No MeetingMinutes,
// so nothing is stamped ontology_ingested and no Note carries a minutes edge.
//   Report Data.csv                                         weekly UDOIT counts, 2026-08-23 to 2026-11-16
//   Screenshot 2026-11-17 102357.png                        UDOIT Advantage summary as of 2026-11-16
//   Copy of Fall 2026 Remediation Courses.docx              CTET's course tracking document (undated)
//   Copy of ServiceNow remediation workflow documentation.docx   the written 8-step workflow
//   the-ctet-manual-export.imscc                            Canvas export of The CTET Manual, last edited 2026-09-04
// Files are stored on the Windows file server. Documents point at the Google Drive share
// folder until Daniel Fontaine uploads them in the app.
// Ingested by: Daniel Fontaine. Manifest approved 2026-11-19, nothing struck.
//
// Year: 2025-2026, the reporting year. Fall 2026 data sits under 2025-2026, following the
// SFSU Canvas ATI Points (UDOIT) Tracking.
//
// Recon findings:
//   Plan 9376e4d4 "SSU: Annual UDOIT accessibility snapshot" asked for a November CSV. The CSV
//   is that deliverable, and the plan is completed here (user decision).
//   Query 86b430c4 asked for the Canvas Remediation Manual link or export. Tim Hensel sent the export.
//   No SSU UDOIT Tracking existed. Two Trackings are created, one per measure.
//
// Arithmetic checks: the CSV's 100,249 open issues plus the dashboard's 5,177 fixed issues
// equal the dashboard total of 105,426. The course list holds 38 completed entries and 37
// distinct tickets (BUS 370-003 twice under INC0307796). INC0307814 (COUN 501) sits in both
// sections. Counts go by ticket.
//
// Identity: the student remediators are named by first name only and get no node. "Jaime"
// on the course list is not Jaime Russell. No faculty name leaves the course list.
//
// Deliberately not done:
//   No node per course or ticket. A ticket is a transaction, not program state.
//   No Halo or Trello Tool. Halo waits on the new Query, and the manual marks Trello as the old workflow.
//   No owner or community for the Accessible Content Partnership Service. It has neither,
//   and the fix is naming an owner, which is the user's call (reported, not written).
//   The Tracking evidence skips 6.4 and 8.13, which the SFSU twin carries.
//
// Sections:
//   1 Documents          2 Tracking T1 + Metric   3 Tracking T2 + Metric
//   4 Plan completion + Accomplishment            5 Query settled
//   6 Query raised       7 Notes                  8 Tool                9 Manual description

// ---------------------------------------------------------------- 1 documents
UNWIND [
  {n: "SSU CTET Manual (Canvas export)", rep: true,
   d: "Canvas export of The CTET Manual, the course that trains CTET student assistants at Sonoma State. Three modules cover accessibility remediation, and the rest cover classroom audiovisual support and front desk work."},
  {n: "SSU CTET ServiceNow Remediation Workflow", rep: true,
   d: "CTET's written procedure for Canvas course remediation. It covers course selection, the ServiceNow ticket for each course, and the kickoff and completion emails to the instructor."},
  {n: "SSU CTET Fall 2026 Remediation Course List", rep: false,
   d: "CTET's tracking document for Fall 2026 course remediation. It lists each course with its remediator, ServiceNow incident number, and starting and ending UDOIT scores. It names instructors, so it stays out of the public report."},
  {n: "SSU UDOIT Weekly Report Data (Fall 2026)", rep: true,
   d: "Weekly UDOIT counts across Sonoma State Canvas courses from 2026-08-23 to 2026-11-16, with errors, suggestions, total issues and the number of courses scanned."},
  {n: "SSU UDOIT Advantage Summary (2026-11-16)", rep: true,
   d: "Screenshot of the UDOIT Advantage summary for Sonoma State as of 2026-11-16, with issues fixed or resolved, files reviewed, courses, files, errors and suggestions."}
] AS row
MERGE (doc:Document {name: row.n})
ON CREATE SET doc.unique_id = replace(randomUUID(), "-", ""),
  doc.description = row.d,
  doc.file_path = "https://drive.google.com/drive/u/3/folders/1_lTgfr9Z1NUYdA5KiSZUZSVeR6sVbflz",
  doc.uri_path = "",
  doc.depreciated = false,
  doc.include_in_report = row.rep,
  doc.is_administrative_review_documentation = false,
  doc.is_milestone_and_measures_documentation = false;

MATCH (tim:Person {unique_id: "dd4d0e0da2ce4334863611a95ffc4d93"})
MATCH (doc:Document) WHERE doc.name IN [
  "SSU CTET Manual (Canvas export)", "SSU CTET ServiceNow Remediation Workflow",
  "SSU CTET Fall 2026 Remediation Course List", "SSU UDOIT Weekly Report Data (Fall 2026)",
  "SSU UDOIT Advantage Summary (2026-11-16)"]
MERGE (doc)-[:maintained_by]->(tim);

UNWIND [
  {i: "7e6f7331-e420-4a48-9196-dae2cea14047", n: "SSU CTET Manual (Canvas export)"},
  {i: "5b1a33b0-1170-43d0-8f44-f9ac9dba3920", n: "SSU CTET ServiceNow Remediation Workflow"}
] AS row
MATCH (impl {unique_id: row.i})
MATCH (doc:Document {name: row.n})
MERGE (impl)-[r:is_documented_by]->(doc)
ON CREATE SET r.added_date = date("2026-11-19"), r.modified_date = date("2026-11-19"),
  r.included_in_years = ["2025-2026"], r.excluded_from_years = [];

// ---------------------------------------------------------------- 2 tracking T1 + metric
MERGE (t:Tracking {title: "SSU Canvas UDOIT Issue Counts"})
ON CREATE SET t.unique_id = replace(randomUUID(), "-", ""), t.retired = false,
  t.description = "A dated series of UDOIT Advantage counts across Sonoma State's Canvas courses. Each Metric holds the error and suggestion counts, the number of courses UDOIT scans, and the issues CTET has fixed or resolved. CTET exports the counts from UDOIT Advantage reports.";

MATCH (t:Tracking {title: "SSU Canvas UDOIT Issue Counts"})
MATCH (tim:Person {unique_id: "dd4d0e0da2ce4334863611a95ffc4d93"})
MATCH (cop:CommunityOfPractice {name: "Academic Technology"})
MERGE (t)-[:owned_by]->(tim)
MERGE (t)-[:accountable_community]->(cop);

MATCH (t:Tracking {title: "SSU Canvas UDOIT Issue Counts"})
UNWIND [
  {y: "2025-2026-6.7-ins-ssu", s: 2, r: "The record of UDOIT's automated evaluation of every Sonoma State Canvas course it scans, with weekly counts of the issues UDOIT finds. It does not cover manual testing or the evaluation schedule."},
  {y: "2025-2026-6.8-ins-ssu", s: 1, r: "The fixed-or-resolved count measures remediation progress across all courses UDOIT scans. The rest of the series measures the remaining issue backlog, not the remediation work."}
] AS row
MATCH (y:YearSuccessEvidence {year_identifier: row.y})
MERGE (t)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = row.s, e.control = "internal", e.rationale = row.r, e.satisfies = [];

MATCH (t:Tracking {title: "SSU Canvas UDOIT Issue Counts"})
MATCH (doc:Document) WHERE doc.name IN ["SSU UDOIT Weekly Report Data (Fall 2026)", "SSU UDOIT Advantage Summary (2026-11-16)"]
MERGE (t)-[r:is_documented_by]->(doc)
ON CREATE SET r.added_date = date("2026-11-19"), r.modified_date = date("2026-11-19"),
  r.included_in_years = ["2025-2026"], r.excluded_from_years = [];

MATCH (t:Tracking {title: "SSU Canvas UDOIT Issue Counts"})
MATCH (ay:AcademicYear {name: "2025-2026"})
MATCH (daniel:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (m:Metric {composite_key: "2025-2026_canvas_udoit_issues_ssu_2026-11-16"})
ON CREATE SET m.unique_id = replace(randomUUID(), "-", ""),
  m.name = "Canvas UDOIT issue counts (ssu)",
  m.metric_type = "tabular",
  m.measured_on = date("2026-11-16"),
  m.single_value = "37274",
  m.include_in_report = true,
  m.file_path = "https://drive.google.com/drive/u/3/folders/1_lTgfr9Z1NUYdA5KiSZUZSVeR6sVbflz",
  m.description = "UDOIT scans 700 Sonoma State Canvas courses, which held 37,274 errors and 62,975 suggestions on 2026-11-16. CTET had fixed or resolved 5,177 of the 105,426 issues UDOIT found, and reviewed 835 of 53,712 files. The weekly series starts on 2026-08-23 at 218 courses and jumps to 574 courses on 2026-08-30 and to 700 on 2026-10-25. Error counts rise with each jump, so weekly totals compare only while the course set holds steady.",
  m.value_dict = '{"schema": "canvas-udoit-issues/1", "campus": "ssu", "term": "FA26", "as_of": "2026-11-16", "source": "UDOIT Advantage report CSV and summary screenshot, sent by Tim Hensel (CTET) 2026-11-19", "courses": 700, "total_files": 53712, "files_reviewed": 835, "errors": 37274, "suggestions": 62975, "issues_total": 105426, "issues_fixed_or_resolved": 5177, "issues_open": 100249, "weekly": [{"date": "2026-08-23", "errors": 11806, "suggestions": 18501, "total": 30307, "courses": 218}, {"date": "2026-08-30", "errors": 30382, "suggestions": 47762, "total": 78144, "courses": 574}, {"date": "2026-09-06", "errors": 30731, "suggestions": 48240, "total": 78971, "courses": 574}, {"date": "2026-09-13", "errors": 29865, "suggestions": 48113, "total": 77978, "courses": 574}, {"date": "2026-09-20", "errors": 32500, "suggestions": 48417, "total": 80917, "courses": 574}, {"date": "2026-09-27", "errors": 32535, "suggestions": 48118, "total": 80653, "courses": 574}, {"date": "2026-10-04", "errors": 32636, "suggestions": 48200, "total": 80836, "courses": 574}, {"date": "2026-10-11", "errors": 32681, "suggestions": 48523, "total": 81204, "courses": 574}, {"date": "2026-10-18", "errors": 32369, "suggestions": 48803, "total": 81172, "courses": 574}, {"date": "2026-10-25", "errors": 35682, "suggestions": 61711, "total": 97393, "courses": 700}, {"date": "2026-11-01", "errors": 35899, "suggestions": 62162, "total": 98061, "courses": 700}, {"date": "2026-11-08", "errors": 36304, "suggestions": 62535, "total": 98839, "courses": 700}, {"date": "2026-11-15", "errors": 37245, "suggestions": 62934, "total": 100179, "courses": 700}, {"date": "2026-11-16", "errors": 37274, "suggestions": 62975, "total": 100249, "courses": 700}]}'
MERGE (m)-[:measured_in_year]->(ay)
MERGE (m)-[:created_by]->(daniel)
MERGE (t)-[r:has_metric]->(m)
ON CREATE SET r.included_in_years = ["2025-2026"], r.excluded_from_years = [],
  r.added_date = date("2026-11-19"), r.modified_date = date("2026-11-19");

// ---------------------------------------------------------------- 3 tracking T2 + metric
MERGE (t:Tracking {title: "SSU CTET Course Remediation Completions"})
ON CREATE SET t.unique_id = replace(randomUUID(), "-", ""), t.retired = false,
  t.description = "A dated record of the Canvas courses CTET's student remediation team completes each term at Sonoma State. Each Metric counts completed and in-progress courses from the team's tracking document, with the UDOIT score each course started and ended at. Each course has one ServiceNow ticket.";

MATCH (t:Tracking {title: "SSU CTET Course Remediation Completions"})
MATCH (tim:Person {unique_id: "dd4d0e0da2ce4334863611a95ffc4d93"})
MATCH (cop:CommunityOfPractice {name: "Academic Technology"})
MERGE (t)-[:owned_by]->(tim)
MERGE (t)-[:accountable_community]->(cop);

MATCH (t:Tracking {title: "SSU CTET Course Remediation Completions"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-6.8-ins-ssu"})
MERGE (t)-[e:is_evidence_for]->(y)
ON CREATE SET e.strength = 2, e.control = "internal", e.satisfies = [],
  e.rationale = "The course-level record of remediation progress, with each course's starting and ending UDOIT score and its ServiceNow ticket. It does not show how CTET prioritizes courses or the time CTET commits to each course.";

MATCH (t:Tracking {title: "SSU CTET Course Remediation Completions"})
MATCH (doc:Document {name: "SSU CTET Fall 2026 Remediation Course List"})
MERGE (t)-[r:is_documented_by]->(doc)
ON CREATE SET r.added_date = date("2026-11-19"), r.modified_date = date("2026-11-19"),
  r.included_in_years = ["2025-2026"], r.excluded_from_years = [];

MATCH (t:Tracking {title: "SSU CTET Course Remediation Completions"})
MATCH (ay:AcademicYear {name: "2025-2026"})
MATCH (daniel:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (m:Metric {composite_key: "2025-2026_ctet_courses_remediated_ssu_2026-11-19"})
ON CREATE SET m.unique_id = replace(randomUUID(), "-", ""),
  m.name = "Fall 2026 courses remediated (ssu)",
  m.metric_type = "tabular",
  m.measured_on = date("2026-11-19"),
  m.single_value = "37",
  m.include_in_report = true,
  m.file_path = "https://drive.google.com/drive/u/3/folders/1_lTgfr9Z1NUYdA5KiSZUZSVeR6sVbflz",
  m.description = "CTET's Fall 2026 tracking document lists 37 courses complete and 21 in progress, each under its own ServiceNow ticket. Completed courses started at an average UDOIT score of 58.4 percent and ended at 99.0 percent. 26 of the 37 reached 100 percent, and two closed below 96 percent. The document lists one course twice under one ticket, and counts here go by ticket. One ticket closed at 90 percent also sits in the in-progress section, and the document does not say why. John Lynch reported 40 courses remediated on 2026-11-04. The document carries no date, so the measured date is 2026-11-19, the day SFBRN received it.",
  m.value_dict = '{"schema": "ctet-course-remediation/1", "campus": "ssu", "term": "FA26", "as_of": "2026-11-19", "source": "CTET Fall 2026 remediation course list, sent by Tim Hensel 2026-11-19", "completed_courses": 37, "completed_entries": 38, "in_progress_courses": 21, "in_both_sections": 1, "completed_start_avg": 58.4, "completed_start_min": 35, "completed_start_max": 78, "completed_end_avg": 99.0, "completed_end_min": 87, "completed_at_100": 26, "completed_at_or_above_96": 35, "in_progress_start_avg": 56.8, "reported_count_2026_11_04": 40}'
MERGE (m)-[:measured_in_year]->(ay)
MERGE (m)-[:created_by]->(daniel)
MERGE (t)-[r:has_metric]->(m)
ON CREATE SET r.included_in_years = ["2025-2026"], r.excluded_from_years = [],
  r.added_date = date("2026-11-19"), r.modified_date = date("2026-11-19");

// ---------------------------------------------------------------- 4 plan completion
// Cypher twin of update_plan(plan_status="Completed", completed_year_name="2025-2026"):
// stamps completed_date, links completed_in_year, and mirrors an Accomplishment the way
// create_single_accomplishment_from_plan does (name = plan name, description = completion
// notes + " (<plan uid>)", achieved_through, advances_yse per furthered YSE, in_academic_year).
// The plan has no furthered goals, so no advanced-goal edges.
MATCH (p:Plan {unique_id: "9376e4d4-f2cc-4191-bb2f-9231bda24e57"})
MATCH (ay:AcademicYear {name: "2025-2026"})
SET p.plan_status = "Completed",
    p.completed_date = coalesce(p.completed_date, date("2026-11-19")),
    p.completion_notes = "Tim Hensel sent the UDOIT weekly report data as a CSV and the UDOIT Advantage summary as of 2026-11-16. The data is recorded on the SSU Canvas UDOIT Issue Counts Tracking."
MERGE (p)-[:completed_in_year]->(ay);

MATCH (p:Plan {unique_id: "9376e4d4-f2cc-4191-bb2f-9231bda24e57"})
MATCH (ay:AcademicYear {name: "2025-2026"})
WHERE NOT (p)<-[:achieved_through]-(:Accomplishment)
CREATE (a:Accomplishment {
  unique_id: replace(randomUUID(), "-", ""),
  name: p.name,
  description: p.completion_notes + " (" + p.unique_id + ")"})
CREATE (a)-[:achieved_through]->(p)
CREATE (a)-[:in_academic_year]->(ay)
WITH a, p
MATCH (p)-[:furthers_yse]->(y:YearSuccessEvidence)
MERGE (a)-[:advances_yse]->(y);

// ---------------------------------------------------------------- 5 query settled
MATCH (q:Query {unique_id: "86b430c41236485c8a1d11638dcffe4a"})
MATCH (tim:Person {unique_id: "dd4d0e0da2ce4334863611a95ffc4d93"})
SET q.status = "settled", q.date_settled = date("2026-11-19"),
    q.answer = "Tim Hensel sent an export of the Canvas course, titled The CTET Manual, in November 2026. The manual is still reachable only inside Canvas. SFBRN stores the export as the SSU CTET Manual (Canvas export) Document."
MERGE (q)-[:query_settled_by]->(tim);

// ---------------------------------------------------------------- 6 query raised
MATCH (wgp:WorkingGroupPlan {plan_identifier: "2025-2026-ssu-ins"})
MATCH (y:YearSuccessEvidence {year_identifier: "2025-2026-6.8-ins-ssu"})
MATCH (tim:Person {unique_id: "dd4d0e0da2ce4334863611a95ffc4d93"})
MATCH (daniel:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
MERGE (q:Query {question: "Which system does CTET track course remediation in now, ServiceNow or Halo?"})
ON CREATE SET q.unique_id = replace(randomUUID(), "-", ""),
  q.category = "technical_clarification",
  q.status = "open",
  q.date_raised = date("2026-11-19"),
  q.detail = "Three CTET documents describe the remediation ticket workflow differently. The written Fall 2026 workflow opens one ServiceNow ticket per course. The CTET Manual page Remediation Start to Finish - NEW has students self-assign and send canned emails in Halo. An older manual page tracks courses on a Trello board."
MERGE (q)-[:raised_under_plan]->(wgp)
MERGE (q)-[:addresses_evidence]->(y)
MERGE (q)-[:answerable_by]->(tim)
MERGE (q)-[:query_raised_by]->(daniel);

// ---------------------------------------------------------------- 7 notes
MATCH (daniel:Person {unique_id: "a1d223af-c7aa-466b-bf54-47f0a199696d"})
UNWIND [
  {name: "ctet-manual-export-contents-nov-2026-yse:2025-2026-8.3-ins-ssu-e3a7c251",
   y: "2025-2026-8.3-ins-ssu", i: "7e6f7331-e420-4a48-9196-dae2cea14047",
   c: "The Canvas Remediation Manual is a Canvas course titled The CTET Manual that trains every CTET student assistant. Most of its modules cover classroom audiovisual support, the front desk and ServiceNow tickets. Three modules cover accessibility. What is Accessibility? teaches document tagging, reading order, headings, tables, alt text, link text and caption correction. Remediation Systems and Software covers UDOIT, Equidox, Adobe Acrobat, Panopto and OCR. It also covers a custom GPT that drafts alt text for charts, and a student must check the GPT's output against the original visual before using it. Remediation Drafts holds a Section 508 page and rules for choosing between Equidox and Acrobat by PDF type. Four of its pages have no text yet."},
  {name: "ctet-written-servicenow-workflow-nov-2026-yse:2025-2026-6.8-ins-ssu-5b90d4f8",
   y: "2025-2026-6.8-ins-ssu", i: "5b1a33b0-1170-43d0-8f44-f9ac9dba3920",
   c: "CTET wrote its Fall 2026 course remediation workflow as an eight-step ServiceNow procedure. A lead student selects courses in Cidi Labs and logs each one in a shared Google Doc with its starting UDOIT score, remediator and incident number. Each course gets one ticket titled CTET Remediation followed by term, year and course name. The assigned student emails the instructor from a template, then sends a completion email through ServiceNow that reports the final UDOIT score and any exceptions. The written kickoff email offers the instructor no opt-out. Tim Hensel described an opt-out in the kickoff email on 2026-07-24."}
] AS row
MATCH (y:YearSuccessEvidence {year_identifier: row.y})
MATCH (impl {unique_id: row.i})
MERGE (n:Note {name: row.name})
ON CREATE SET n.unique_id = replace(randomUUID(), "-", ""), n.content = row.c,
  n.date_created = date("2026-11-19"), n.include_in_report = true, n.depreciated = false
MERGE (y)-[:has_note]->(n)
MERGE (n)-[:created_by]->(daniel)
MERGE (impl)-[d:is_documented_by]->(n)
ON CREATE SET d.added_date = date("2026-11-19"), d.modified_date = date("2026-11-19"),
  d.included_in_years = [], d.excluded_from_years = ["2025-2026"];

// ---------------------------------------------------------------- 8 tool
MERGE (tool:Tool {tool_identifier: "ctet-accessibility-assistant"})
ON CREATE SET tool.unique_id = replace(randomUUID(), "-", ""),
  tool.title = "CTET Accessibility Assistant",
  tool.description = "A custom ChatGPT assistant CTET built to draft alt text and long descriptions for charts, graphs, diagrams and tables. The CTET Manual requires a student to check the assistant's output against the original visual before use.";

MATCH (tool:Tool {tool_identifier: "ctet-accessibility-assistant"})
MATCH (impl:Process {unique_id: "5b1a33b0-1170-43d0-8f44-f9ac9dba3920"})
MERGE (impl)-[:uses_tool]->(tool);

// ---------------------------------------------------------------- 9 manual description
MATCH (g:Guidance {unique_id: "7e6f7331-e420-4a48-9196-dae2cea14047"})
SET g.description = "A Canvas course titled The CTET Manual that trains CTET student assistants at Sonoma State. Its accessibility modules teach document tagging, alt text, caption correction and the remediation tools the student team uses, among them UDOIT, Equidox, Adobe Acrobat and Panopto. The rest of the course covers classroom audiovisual support and front desk work.";
