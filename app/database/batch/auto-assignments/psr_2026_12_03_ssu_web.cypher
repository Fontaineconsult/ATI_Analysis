// Sonoma State 2025-2026 President's Summary Report: Web milestones, testing and priorities.
// Approved by Daniel Fontaine on 2026-12-03.
// Twin of save_presidents_summary_text and get_or_create_priority_area_summary
// (queries/committees): the area summary is MERGEd on summary_identifier, linked to the
// report and to the working group plan, and only the three text properties are written.
//
// Sources
//   Milestone 1: evidence summary on 2025-2026-1.4-web-ssu (Siteimprove replaced by Pope
//                Tech, Jaime Russell's office set up the scans); Metric
//                2025-2026_popetech_ssu_2026-10-12 (177 of 179 sites, 18,623 pages).
//   Milestone 2: Plan "Adding SFBRN Accessibility Ticket Types" (Completed) and its
//                Accomplishment; minutes of 2026-06-26.
//   Milestone 3: Process "Pre-Release Pope Tech Scan (SFBRN Web, Sonoma State)", owned by
//                Ian Carlson; minutes of 2026-11-24, Goal 2. The source is his account, with
//                no written procedure.
//   Testing:     Metric 2025-2026_popetech_ssu_homepage_2026-12-01 (0 errors);
//                Metric 2025-2026_popetech_ssu_2026-10-12 (19,924 errors, 7,212 very low
//                contrast, 3,885 links to untagged PDFs). Daniel Fontaine confirmed on
//                2026-12-03 that no manual evaluation was done.
//   Priorities:  the three indicators the working group plan marks priority (1.6-web,
//                1.4-web, 1.14-web) and the three plans created in
//                psr_2026_12_03_ssu_web_priorities_plans.cypher.
// Left out on purpose: the content editor Canvas course. Nothing in the graph documents it.
MATCH (r:PresidentsSummaryReport {report_identifier: "2025-2026-ssu-psr"})
MATCH (w:WorkingGroupPlan {plan_identifier: "2025-2026-ssu-web"})
MERGE (a:PriorityAreaSummary {summary_identifier: "2025-2026-ssu-psr-web"})
ON CREATE SET a.unique_id = replace(randomUUID(), "-", "")
SET a.milestones_narrative = "1. Sonoma State replaced Siteimprove with Pope Tech in 2025-26. Jaime Russell's office set up the scans. The October 12, 2026 scan covered 177 of 179 sites and 18,623 pages.\n2. SFBRN added three digital accessibility ticket types and a Digital Accessibility routing category to the service catalog, and tested the routing.\n3. Ian Carlson's SFBRN web team scans each new feature and each change to a Sonoma State site with Pope Tech in a test environment before release.",
    a.testing_statement = "The homepage, sonoma.edu, passes automated testing. Pope Tech (WAVE) found 0 errors on December 1, 2026.\nNo data exists for website templates or high-traffic pages.\nAcross all campus sites, Pope Tech found 19,924 errors on October 12, 2026. 7,212 are very low contrast and 3,885 are links to untagged PDFs.\nNo manual evaluation was done in 2025-26.\nA manual evaluation procedure is a priority for next year (1.6-web).",
    a.priorities_narrative = "1. 1.6-web: SFBRN will write the procedure for manual evaluation of campus sites and documents. It names the pages, templates and documents evaluated, how often they are evaluated, the methods used, and who does the work.\n2. 1.4-web: SFBRN will write the scan schedule and rebuild the list of sites in scope. The list will include sites under the campus domain that the web team does not run. SFBRN will also list the web applications and third-party tools the sites serve, starting with public tools, and review each in CSUBuy.\n3. 1.14-web: SFBRN will write who receives Pope Tech results and what each owner does with them, and will train content editors on Pope Tech. Editors now receive results directly, and no process checks that anyone acts on the results."
MERGE (r)-[:has_priority_area_summary]->(a)
MERGE (a)-[:summarizes]->(w);
