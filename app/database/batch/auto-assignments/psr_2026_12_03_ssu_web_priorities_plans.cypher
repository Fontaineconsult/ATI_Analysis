// Sonoma State 2025-2026 President's Summary Report: web priorities and their plans.
// Approved by Daniel Fontaine on 2026-12-03.
//
// Twins of app functions, with their side effects reproduced:
//   remove_prioritized_indicator -> the edge only
//   add_plan                     -> unique_id, in_academic_year, furthers_yse; no
//                                   completed_date because none is Completed
//   ReportSuggestion delete      -> working notes, so a stale one is removed
//
// Why
//   - Four web indicators were marked priority (1.4, 1.6, 1.11, 1.14) and the report takes
//     three. The pick is 1.6-web, 1.4-web and 1.14-web. Manual evaluation of documents
//     (1.11-web) is folded into the 1.6-web procedure, so its plan furthers both entries.
//   - None of the three had a plan. A report priority needs a plan that names a next step.
//   - Daniel Fontaine confirmed that no manual evaluation takes place at Sonoma State, so
//     plan 1 says so.
//
// Sections
//   1. Remove the priority mark from 1.11-web.
//   2. Three plans, Not Started, flagged as campus plans.
//   3. Two report suggestions removed: the editor Canvas course (no implementation or
//      document behind it, only an account in the 2026-11-24 minutes) and the note that four
//      web indicators were marked (settled by section 1).
//
// What this run deliberately did not do
//   - It did not edit the evidence summaries on 1.6-web and 1.11-web, which say the
//     Accessibility Services Analyst evaluates by hand on referral and during redesigns.
//     Daniel Fontaine said that is not true. The summaries are reported for a decision.
//   - It did not name owners on the plans. None is named in the record.

// 1. Priority mark.
MATCH (w:WorkingGroupPlan {plan_identifier: "2025-2026-ssu-web"})-[r:prioritizes_success_indicator]->(:SuccessIndicator {composite_key: "1.11-web"})
DELETE r;

// 2. Plans.
UNWIND [
  {yses: ["2025-2026-1.6-web-ssu", "2025-2026-1.11-web-ssu"],
   name: "SSU: Write the manual accessibility evaluation procedure for Sonoma State websites and documents",
   description: "Write the procedure for manual accessibility evaluation of Sonoma State websites, applications and documents. It names the pages, templates and documents evaluated, how often they are evaluated, the methods and tools used, who conducts the evaluation, and where findings go for remediation. No manual evaluation took place at Sonoma State in 2025-2026. No owner is named yet. Done when the procedure is published and the first evaluation under the procedure is on record."},
  {yses: ["2025-2026-1.4-web-ssu", "2025-2026-1.2-web-ssu"],
   name: "SSU: Write the scan schedule and rebuild the scan scope for Sonoma State sites",
   description: "Write the schedule for Pope Tech scans of Sonoma State sites and rebuild the list of sites in scope. The list includes sites under the campus domain that the web team does not run, such as the Green Music Center site. Tracking of that scope broke down during the SFBRN launch and the move to Pope Tech. Add one list of the web applications and third-party tools the sites serve, public tools first, with an accessibility review in P2P for each tool. Daniel Fontaine owes the first move on the tool list. Done when the schedule is written, the scope list is rebuilt, and the tool list holds the public tools with a review on record for each."},
  {yses: ["2025-2026-1.14-web-ssu"],
   name: "SSU: Write who receives Pope Tech results and train content editors on Pope Tech",
   description: "Write the procedure that says who receives Pope Tech results for Sonoma State sites and what each content owner does with the results, and train content editors on Pope Tech. Pope Tech reports content issues to content owners directly. No process checks that editors act on the results, and editors at the Drupal drop-in sessions said they have not been trained on Pope Tech. No owner is named yet. Done when the procedure is published and every content editor has been offered the training."}
] AS row
MATCH (ay:AcademicYear {name: "2025-2026"})
MERGE (p:Plan {description: row.description})
ON CREATE SET p.unique_id = replace(randomUUID(), "-", ""),
              p.name = row.name,
              p.plan_status = "Not Started",
              p.is_campus_plan = true,
              p.is_key_plan = false,
              p.abandoned = false
MERGE (p)-[:in_academic_year]->(ay)
WITH p, row
UNWIND row.yses AS yid
MATCH (y:YearSuccessEvidence {year_identifier: yid})
MERGE (p)-[:furthers_yse]->(y);

// 3. Stale report suggestions.
MATCH (s:ReportSuggestion)
WHERE s.suggestion_identifier IN ["2025-2026-ssu-psr--web.milestones--editor-course-gate",
                                  "2025-2026-ssu-psr--web.priorities--four-marked-pick-three"]
DETACH DELETE s;
