// Sonoma State 2025-2026 President's Summary Report: Procurement milestones and priorities.
// Approved by Daniel Fontaine on 2026-12-03.
// Twin of save_presidents_summary_text and get_or_create_priority_area_summary
// (queries/committees): the area summary is MERGEd on summary_identifier, linked to the
// report and to the working group plan, and only the two text properties are written.
//
// Sources
//   Milestone 1: Metrics on SSU Total CSUBuy ICT Purchases (205 of 357) and SSU Total CSUBuy
//                ICT Reviews (299), both measured 2026-11-30.
//   Milestone 2: Procurement Working Group minutes of 2026-09-16, 10-01, 10-14, 10-28 and 11-12.
//                Each lists Sara Marquez as present.
//   Milestone 3: Plan "Create official SFBRN Impact Matrix" (In Progress); minutes of 10-28
//                (rubric walkthrough) and 11-12 (topic 7, test on a live requisition).
//   Milestone 4: minutes of 09-16 (agreed process) and 10-01 (30-day rule).
//   Priorities:  the three indicators the working group plan marks priority (4.6-pro, 1.11-pro,
//                5.9-pro) and their Plans: Finalize the updated TAAP authoring workflow, Draft
//                the official VPAT Review Procedure, Publish the accessible procurement
//                Guidance page. The EEAAP sentence rests on the source text of Sonoma State's
//                Accessible Procurement page, captured 2026-09-01.
MATCH (r:PresidentsSummaryReport {report_identifier: "2025-2026-ssu-psr"})
MATCH (w:WorkingGroupPlan {plan_identifier: "2025-2026-ssu-pro"})
MERGE (a:PriorityAreaSummary {summary_identifier: "2025-2026-ssu-psr-pro"})
ON CREATE SET a.unique_id = replace(randomUUID(), "-", "")
SET a.milestones_narrative = "1. Sonoma State ICT purchases go through CSUBuy under the SFBRN IT Accessibility Review Procedure. In 2025-26 the campus completed 205 IT Request purchases out of 357 submitted. Sara Marquez completed 299 accessibility reviews. The count treats every ICT review in CSUBuy as an accessibility review, because SFBRN cannot yet pull an exact figure.\n2. The SFBRN Procurement Working Group met five times between September 16 and November 12, 2026. Reviewers from Sonoma State, CSU East Bay and SF State attended, and Sara Marquez attended all five for Sonoma State.\n3. SFBRN drafted an Impact Matrix that sets the level of Section 508 review for each purchase and renewal. The working group walked through the draft on October 28, and Sara Marquez tested it on a live requisition on November 12.\n4. Reviewers at the three SFBRN campuses now share one review queue in CSUBuy. Any reviewer picks up an unassigned request that is more than 30 days old.",
    a.priorities_narrative = "1. 4.6-pro: SFBRN will finish the TAAP authoring workflow and write the TAAP procedure.\n2. 1.11-pro: SFBRN will publish the official ACR Review Procedure. It names who reviews and who approves, and it adds a path for urgent requests.\n3. 5.9-pro: SFBRN will publish one accessible procurement Guidance page on the SFBRN ATI website. It tells purchase requesters how the review works in CSUBuy and tells vendors what documentation the CSU asks for. The Sonoma State procurement page still describes the earlier EEAAP process and will link to the SFBRN page."
MERGE (r)-[:has_priority_area_summary]->(a)
MERGE (a)-[:summarizes]->(w);
