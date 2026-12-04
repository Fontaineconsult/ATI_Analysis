// Sonoma State 2025-2026 President's Summary Report: style pass on the saved boxes.
// Decision by Daniel Fontaine on 2026-12-03, after two rules were added to
// app/database/ontology/writing-style.md the same day:
//   "Say what a document does" (no reporting verbs such as "It names", "It tells")
//   "Use the noun, not the indirect question" ("how often ..." is the schedule)
// Twin of save_presidents_summary_text (queries/committees/update.py) for the box text,
// and a plain SET of Plan.description for the two plans, which the app's update_plan
// also writes with no side effect while the status is unchanged.
//
// Changed
//   web.priorities 1  wording Daniel Fontaine approved. Scope now reads campus websites,
//                     CMS templates, documents and third-party web applications.
//   web.priorities 3  "who receives ... and what each owner does with them" becomes a
//                     procedure that assigns results and sets response steps.
//   pro.priorities 2  "It names who reviews and who approves" becomes "assigns".
//   pro.priorities 3  "It tells ... how the review works ... what documentation the CSU
//                     asks for" becomes the steps and the required documentation.
//   ins.priorities 1  no longer ends on "it"; "owns the work" becomes "will produce the pair".
//   ins.priorities 2  "how students and faculty learn what ... software the campus provides"
//                     becomes the channels for announcing the software.
//   Two plan descriptions carry the same rewording.
// Unchanged: every fact, figure, indicator and name. Milestones, testing, Support
// Requested and the Executive Summary had neither pattern.

// 1. Web priorities.
MATCH (a:PriorityAreaSummary {summary_identifier: "2025-2026-ssu-psr-web"})
SET a.priorities_narrative = "1. 1.6-web: SFBRN will write the procedure for manual accessibility evaluation of campus websites, CMS templates, documents and third-party web applications. The procedure sets the evaluation schedule, the test methods and the reporting of results to content owners.\n2. 1.4-web: SFBRN will write the scan schedule and rebuild the list of sites in scope. The list will include sites under the campus domain that the web team does not run. SFBRN will also list the web applications and third-party tools the sites serve, starting with public tools, and review each in CSUBuy.\n3. 1.14-web: SFBRN will write the procedure for distributing Pope Tech results. The procedure assigns each site's results to a content owner and sets the owner's response steps. SFBRN will also train content editors on Pope Tech. Editors now receive results directly, but no process checks that an editor acts on the results.";

// 2. Procurement priorities.
MATCH (a:PriorityAreaSummary {summary_identifier: "2025-2026-ssu-psr-pro"})
SET a.priorities_narrative = "1. 4.6-pro: SFBRN will finish the TAAP authoring workflow and write the TAAP procedure.\n2. 1.11-pro: SFBRN will publish the official ACR Review Procedure. The procedure assigns the reviewer and the approver for each request and sets an expedited path for urgent requests.\n3. 5.9-pro: SFBRN will publish one accessible procurement Guidance page on the SFBRN ATI website. The page gives purchase requesters the steps of the accessibility review in CSUBuy and gives vendors the list of required documentation. The Sonoma State procurement page still describes the earlier EEAAP process and will link to the SFBRN page.";

// 3. Instructional Materials priorities.
MATCH (a:PriorityAreaSummary {summary_identifier: "2025-2026-ssu-psr-ins"})
SET a.priorities_narrative = "1. 7.3-ins: CTET will publish a before-and-after example of a remediated PDF on a page faculty can reach. Tim Hensel proposed the example and will produce the pair.\n2. 8.1-ins: The ATI committee will finish its written communication plan and assign each part to a named member. In January 2027 the committee will also agree the channels for announcing campus accessibility software to students and faculty.\n3. 9.2-ins: The Instructional Materials Subcommittee will document the review and approval of its annual plan. The spring 2026 plan was sent to the executive sponsor, but no approval is on record.";

// 4. The two web plans whose descriptions used the same constructions.
MATCH (p:Plan {unique_id: "2fc262db0b464fc3a368e454d84a2772"})
SET p.description = "Write the procedure for manual accessibility evaluation of Sonoma State websites, CMS templates, documents and third-party web applications. The procedure sets the evaluation schedule, the test methods, the evaluator and the reporting of results to content owners. No manual evaluation took place at Sonoma State in 2025-2026. No owner is named yet. Done when the procedure is published and the first evaluation under the procedure is on record.";

MATCH (p:Plan {unique_id: "8b770cfa49204238ad733727352203bb"})
SET p.name = "SSU: Write the procedure for distributing Pope Tech results and train content editors on Pope Tech",
    p.description = "Write the procedure for distributing Pope Tech results for Sonoma State sites, and train content editors on Pope Tech. The procedure assigns each site's results to a content owner and sets the owner's response steps. Pope Tech reports content issues to content owners directly. No process checks that editors act on the results, and editors at the Drupal drop-in sessions said they have not been trained on Pope Tech. No owner is named yet. Done when the procedure is published and every content editor has been offered the training.";
