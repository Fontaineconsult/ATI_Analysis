// Sonoma State 2025-2026 President's Summary Report: Instructional Materials milestones.
// Approved by Daniel Fontaine on 2026-12-03.
// Twin of save_presidents_summary_text and get_or_create_priority_area_summary
// (queries/committees): the area summary is MERGEd on summary_identifier, linked to the
// report and to the working group plan, and only milestones_narrative is written.
// The priorities box is left empty until Sandra Ayala sends the committee's three picks.
//
// Sources
//   Milestone 1: Metric "Fall 2026 courses remediated (ssu)" on SSU CTET Course Remediation
//                Completions, from CTET's tracking document received 2026-11-19 (37 complete,
//                21 in progress, 58.4 to 99.0 percent). John Lynch said 40 on 2026-11-04; the
//                documented 37 is used. The position description date is in the evidence
//                summaries on 6.8-ins and 8.14-ins.
//   Milestone 2: Metric "Canvas UDOIT issue counts (ssu)" of 2026-11-16 (700 courses, series
//                began at 218 on 2026-08-23); Plan "SSU: Annual UDOIT accessibility snapshot
//                for ATI reporting" (Completed 2026-11-19); 6.7-ins status change.
//   Milestone 3: Plan "SSU: Reconstitute the recurring instructional materials committee
//                meetings" (Completed 2026-09-16); minutes of 2026-09-03.
//   Milestone 4: 8.12-ins status change and its evidence summary; Services "Enhanced
//                Development with Canvas (Levels 1-3)" and "CTET Accessibility Workshop
//                Series". The March 20 session rests on John Lynch's account of 2026-09-03.
MATCH (r:PresidentsSummaryReport {report_identifier: "2025-2026-ssu-psr"})
MATCH (w:WorkingGroupPlan {plan_identifier: "2025-2026-ssu-ins"})
MERGE (a:PriorityAreaSummary {summary_identifier: "2025-2026-ssu-psr-ins"})
ON CREATE SET a.unique_id = replace(randomUUID(), "-", "")
SET a.milestones_narrative = "1. Tim Hensel and the student remediation team at the Center for Teaching and Educational Technology (CTET) completed 37 Fall 2026 courses and had 21 more in progress. The completed courses rose from an average UDOIT score of 58.4 percent to 99.0 percent. Sonoma State added accessible instructional materials duties to Tim Hensel's position description on September 2, 2026.\n2. CTET now scans 700 Canvas courses with UDOIT, up from 218 in August 2026. Tim Hensel supplied the first annual snapshot of the results on November 16, 2026. 6.7-ins rose from Not Started to Defined.\n3. The Instructional Materials Subcommittee meets on a recurring schedule again. John Lynch handed its organization to Sandra Ayala and Tim Hensel in September 2026. Disability Services and the bookstore attend.\n4. 8.12-ins rose from Defined to Established. CTET pays faculty stipends of $300, $300 and $400 for the three levels of its Enhanced Development with Canvas series. John Lynch and Sandra Ayala led a paid one-day accessibility session on March 20, 2026."
MERGE (r)-[:has_priority_area_summary]->(a)
MERGE (a)-[:summarizes]->(w);
